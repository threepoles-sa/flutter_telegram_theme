import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class M3ToolbarAction {
  const M3ToolbarAction({
    required this.child,
    required this.tooltip,
    this.title,
    this.constraints,
    this.onTap,
    this.hide = false,
    this.padding = const EdgeInsets.all(8),
  });

  final Widget child;
  final String tooltip;
  final String? title;
  final BoxConstraints? constraints;
  final VoidCallback? onTap;

  /// If true, action will not be rendered in the toolbar
  final bool hide;
  final EdgeInsetsGeometry padding;
}

enum M3ToolbarAnimationDirection { bottom, top, left, right }

class M3FloatingToolbar extends StatefulWidget {
  const M3FloatingToolbar({
    required this.actions,
    super.key,
    this.primaryAction,
    this.overflowItems = const <PopupMenuEntry<Object>>[],
    this.onOverflowSelected,
    this.visible = true,
    this.vibrant = true,
    this.maxWidth = 560,
    this.horizontalPadding = 16,
    this.bottomPadding = 12,
    this.alignment = MainAxisAlignment.center,
    this.animationDirection = M3ToolbarAnimationDirection.bottom,
    this.slideDuration = const Duration(milliseconds: 300),
    this.staggerActions = true,
    this.staggerDelay = const Duration(milliseconds: 40),
    this.enableScale = true,
    this.pinPrimaryAction = true,
  });

  final List<M3ToolbarAction> actions;
  final Widget? primaryAction;
  final List<PopupMenuEntry<Object>> overflowItems;
  final ValueChanged<Object>? onOverflowSelected;
  final bool visible;
  final bool vibrant;
  final double maxWidth;
  final double horizontalPadding;
  final double bottomPadding;
  final MainAxisAlignment alignment;
  final M3ToolbarAnimationDirection animationDirection;
  final Duration slideDuration;
  final bool staggerActions;
  final Duration staggerDelay;
  final bool enableScale;

  /// Keep primary action (FAB) always visible and pinned
  final bool pinPrimaryAction;

  @override
  State<M3FloatingToolbar> createState() => _M3FloatingToolbarState();
}

class _M3FloatingToolbarState extends State<M3FloatingToolbar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();

    // Start animation if visible
    if (widget.visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.forward();
      });
    }
  }

  void _initializeAnimations() {
    _controller = AnimationController(
      duration: widget.slideDuration,
      vsync: this,
    );

    _slideAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void didUpdateWidget(M3FloatingToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.visible != oldWidget.visible) {
      if (widget.visible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Offset _getSlideOffset() {
    switch (widget.animationDirection) {
      case M3ToolbarAnimationDirection.bottom:
        return const Offset(0, 0.3);
      case M3ToolbarAnimationDirection.top:
        return const Offset(0, -0.3);
      case M3ToolbarAnimationDirection.left:
        return const Offset(-0.3, 0);
      case M3ToolbarAnimationDirection.right:
        return const Offset(0.3, 0);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
      minimum: EdgeInsets.fromLTRB(
        widget.horizontalPadding,
        0,
        widget.horizontalPadding,
        widget.bottomPadding,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.maxWidth),
          child: Row(
            spacing: 12,
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: widget.alignment,
            children: <Widget>[
              // Pinned FAB - always visible, no animation
              if (widget.primaryAction != null && widget.pinPrimaryAction)
                RepaintBoundary(child: widget.primaryAction!),

              // Animated pill container
              _AnimatedPillContainer(
                controller: _controller,
                slideAnimation: _slideAnimation,
                fadeAnimation: _fadeAnimation,
                scaleAnimation: _scaleAnimation,
                slideOffset: _getSlideOffset(),
                enableScale: widget.enableScale,
                actions: widget.actions,
                vibrant: widget.vibrant,
                staggerActions: widget.staggerActions,
                staggerDelay: widget.staggerDelay,
                overflowItems: widget.overflowItems,
                onOverflowSelected: widget.onOverflowSelected,
              ),

              // Non-pinned FAB - animates with pill
              if (widget.primaryAction != null && !widget.pinPrimaryAction)
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) => SlideTransition(
                    position: Tween<Offset>(
                      begin: _getSlideOffset(),
                      end: Offset.zero,
                    ).animate(_slideAnimation),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: child,
                    ),
                  ),
                  child: RepaintBoundary(child: widget.primaryAction!),
                ),
            ],
          ),
        ),
      ),
    );
}

/// Separate widget for the pill container to prevent rebuilds
class _AnimatedPillContainer extends StatelessWidget {
  const _AnimatedPillContainer({
    required this.controller,
    required this.slideAnimation,
    required this.fadeAnimation,
    required this.scaleAnimation,
    required this.slideOffset,
    required this.enableScale,
    required this.actions,
    required this.vibrant,
    required this.staggerActions,
    required this.staggerDelay,
    required this.overflowItems,
    this.onOverflowSelected,
  });

  final AnimationController controller;
  final Animation<double> slideAnimation;
  final Animation<double> fadeAnimation;
  final Animation<double> scaleAnimation;
  final Offset slideOffset;
  final bool enableScale;
  final List<M3ToolbarAction> actions;
  final bool vibrant;
  final bool staggerActions;
  final Duration staggerDelay;
  final List<PopupMenuEntry<Object>> overflowItems;
  final ValueChanged<Object>? onOverflowSelected;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) => SlideTransition(
          position: Tween<Offset>(
            begin: slideOffset,
            end: Offset.zero,
          ).animate(slideAnimation),
          child: FadeTransition(
            opacity: fadeAnimation,
            child: enableScale
                ? ScaleTransition(scale: scaleAnimation, child: child)
                : child,
          ),
        ),
      child: RepaintBoundary(
        child: _PillContainer(
          actions: actions,
          vibrant: vibrant,
          staggerActions: staggerActions,
          staggerDelay: staggerDelay,
          controller: controller,
          overflowItems: overflowItems,
          onOverflowSelected: onOverflowSelected,
        ),
      ),
    );
  }
}

/// Static pill container with optimized rebuilds
class _PillContainer extends StatelessWidget {
  const _PillContainer({
    required this.actions,
    required this.vibrant,
    required this.staggerActions,
    required this.staggerDelay,
    required this.controller,
    required this.overflowItems,
    this.onOverflowSelected,
  });

  final List<M3ToolbarAction> actions;
  final bool vibrant;
  final bool staggerActions;
  final Duration staggerDelay;
  final AnimationController controller;
  final List<PopupMenuEntry<Object>> overflowItems;
  final ValueChanged<Object>? onOverflowSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme cs = theme.colorScheme;

    final Color bg = vibrant ? cs.primaryContainer : cs.surfaceContainerHigh;
    final Color fg = vibrant ? cs.onPrimaryContainer : cs.onSurfaceVariant;

    return PhysicalModel(
      color: bg,
      elevation: 6,
      shadowColor: kBlackColor.withValues(alpha: 0.50),
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (staggerActions)
              ...List.generate(
                actions.length,
                (index) => _StaggeredAction(
                  key: ValueKey('action_$index'),
                  action: actions[index],
                  foregroundColor: fg,
                  theme: theme,
                  delay: staggerDelay * index,
                  controller: controller,
                ),
              )
            else
              ...actions.asMap().entries.map(
                (entry) => _InteractiveAction(
                  key: ValueKey('action_${entry.key}'),
                  action: entry.value,
                  foregroundColor: fg,
                  theme: theme,
                ),
              ),
            if (overflowItems.isNotEmpty) ...<Widget>[
              const SizedBox(width: 4),
              _InteractiveAction(
                key: const ValueKey('overflow_menu'),
                action: M3ToolbarAction(
                  child: Icon(Icons.more_vert, color: fg),
                  tooltip: 'More',
                  onTap: null,
                ),
                foregroundColor: fg,
                theme: theme,
                isPopupMenu: true,
                overflowItems: overflowItems,
                onOverflowSelected: onOverflowSelected,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Action with hover and tap micro-interactions
class _InteractiveAction extends StatefulWidget {
  const _InteractiveAction({
    super.key,
    required this.action,
    required this.foregroundColor,
    required this.theme,
    this.isPopupMenu = false,
    this.overflowItems = const [],
    this.onOverflowSelected,
  });

  final M3ToolbarAction action;
  final Color foregroundColor;
  final ThemeData theme;
  final bool isPopupMenu;
  final List<PopupMenuEntry<Object>> overflowItems;
  final ValueChanged<Object>? onOverflowSelected;

  @override
  State<_InteractiveAction> createState() => _InteractiveActionState();
}

class _InteractiveActionState extends State<_InteractiveAction>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _hoverController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _onHoverChange(bool hovering) {
    if (widget.action.onTap == null && !widget.isPopupMenu) return;

    setState(() => _isHovered = hovering);
    if (hovering) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  void _onTapDown(TapDownDetails details) {
    _hoverController.reverse();
  }

  void _onTapUp(TapUpDetails details) {
    if (_isHovered) {
      _hoverController.forward();
    }
  }

  void _onTapCancel() {
    _hoverController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isPopupMenu) {
      return ScaleTransition(
        scale: _scaleAnimation,
        child: MouseRegion(
          onEnter: (_) => _onHoverChange(true),
          onExit: (_) => _onHoverChange(false),
          cursor: SystemMouseCursors.click,
          child: PopupMenuButton<Object>(
            tooltip: widget.action.tooltip,
            onSelected: widget.onOverflowSelected,
            itemBuilder: (_) => widget.overflowItems,
            icon: widget.action.child,
          ),
        ),
      );
    }

    final String label = (widget.action.title?.isNotEmpty ?? false)
        ? widget.action.title!
        : widget.action.tooltip;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: MouseRegion(
        onEnter: (_) => _onHoverChange(true),
        onExit: (_) => _onHoverChange(false),
        cursor: widget.action.onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          onTapDown: _onTapDown,
          onTapUp: _onTapUp,
          onTapCancel: _onTapCancel,
          child: Tooltip(
            message: widget.action.tooltip,
            child: InkWell(
              onTap: widget.action.onTap,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: widget.action.padding,
                child: ConstrainedBox(
                  constraints:
                      widget.action.constraints ?? const BoxConstraints(),
                  child: Row(
                    spacing: 4,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconTheme.merge(
                        data: IconThemeData(color: widget.foregroundColor),
                        child: widget.action.child,
                      ),
                      if (label.isNotEmpty)
                        Text(
                          label,
                          style: widget.theme.textTheme.labelSmall?.copyWith(
                            color: widget.foregroundColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Staggered action with animations
class _StaggeredAction extends StatefulWidget {
  const _StaggeredAction({
    super.key,
    required this.action,
    required this.foregroundColor,
    required this.theme,
    required this.delay,
    required this.controller,
  });

  final M3ToolbarAction action;
  final Color foregroundColor;
  final ThemeData theme;
  final Duration delay;
  final AnimationController controller;

  @override
  State<_StaggeredAction> createState() => _StaggeredActionState();
}

class _StaggeredActionState extends State<_StaggeredAction>
    with SingleTickerProviderStateMixin {
  late AnimationController _hoverController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _staggerAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    // Hover animation
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _hoverController, curve: Curves.easeOut));

    // Stagger animation
    final double delayValue =
        widget.delay.inMilliseconds /
        widget.controller.duration!.inMilliseconds;
    final double endValue = (delayValue + 0.4).clamp(0.0, 1.0);

    _staggerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: widget.controller,
        curve: Interval(delayValue, endValue, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    super.dispose();
  }

  void _onHoverChange(bool hovering) {
    if (widget.action.onTap == null) return;

    setState(() => _isHovered = hovering);
    if (hovering) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final String label = (widget.action.title?.isNotEmpty ?? false)
        ? widget.action.title!
        : widget.action.tooltip;

    return AnimatedBuilder(
      animation: Listenable.merge([_staggerAnimation, _scaleAnimation]),
      builder: (context, child) => Opacity(
          opacity: _staggerAnimation.value,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - _staggerAnimation.value)),
            child: Transform.scale(scale: _scaleAnimation.value, child: child),
          ),
        ),
      child: widget.action.hide
          ? const SizedBox.shrink(key: ValueKey('hidden_action'))
          : MouseRegion(
              onEnter: (_) => _onHoverChange(true),
              onExit: (_) => _onHoverChange(false),
              cursor: widget.action.onTap != null
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: Tooltip(
                message: widget.action.tooltip,
                child: InkWell(
                  onTap: widget.action.onTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: widget.action.padding,
                    child: ConstrainedBox(
                      constraints:
                          widget.action.constraints ?? const BoxConstraints(),
                      child: Row(
                        spacing: 4,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconTheme.merge(
                            data: IconThemeData(color: widget.foregroundColor),
                            child: widget.action.child,
                          ),
                          if (label.isNotEmpty)
                            Text(
                              label,
                              style: widget.theme.textTheme.labelSmall
                                  ?.copyWith(color: widget.foregroundColor),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
