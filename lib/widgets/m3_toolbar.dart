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
  final bool hide;
  final EdgeInsetsGeometry padding;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is M3ToolbarAction &&
          runtimeType == other.runtimeType &&
          tooltip == other.tooltip &&
          hide == other.hide;

  @override
  int get hashCode => tooltip.hashCode ^ hide.hashCode;
}

enum M3ToolbarAnimationDirection { bottom, top, left, right }

enum M3ActionSlideDirection { fromLeft, fromRight, fromTop, fromBottom }

class M3FloatingToolbar extends StatefulWidget {
  const M3FloatingToolbar({
    required this.actions,
    super.key,
    this.primaryAction,
    this.primaryVisible = true,
    this.overflowItems = const <PopupMenuEntry<Object>>[],
    this.onOverflowSelected,
    this.visible = true,
    this.animateOnMount = true,
    this.vibrant = true,
    this.maxWidth = 560,
    this.horizontalPadding = 16,
    this.bottomPadding = 12,
    this.alignment = MainAxisAlignment.center,
    this.animationDirection = M3ToolbarAnimationDirection.bottom,
    this.actionSlideDirection = M3ActionSlideDirection.fromTop,
    this.slideDuration = const Duration(milliseconds: 400),
    this.actionSlideDuration = const Duration(milliseconds: 400),
    this.staggerActions = true,
    this.staggerDelay = const Duration(milliseconds: 40),
    this.enableScale = true,
    this.pinPrimaryAction = true,
  });

  final List<M3ToolbarAction> actions;
  final Widget? primaryAction;
  final bool primaryVisible;
  final List<PopupMenuEntry<Object>> overflowItems;
  final ValueChanged<Object>? onOverflowSelected;
  final bool visible;
  final bool animateOnMount;
  final bool vibrant;
  final double maxWidth;
  final double horizontalPadding;
  final double bottomPadding;
  final MainAxisAlignment alignment;
  final M3ToolbarAnimationDirection animationDirection;
  final M3ActionSlideDirection actionSlideDirection;
  final Duration slideDuration;
  final Duration actionSlideDuration;
  final bool staggerActions;
  final Duration staggerDelay;
  final bool enableScale;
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
  // Key to measure pill container width for FAB position animation
  final GlobalKey _pillKey = GlobalKey();
  double _pillWidth = 0.0;

  late bool _mountedVisible;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();

    // Start mounted visible according to animateOnMount preference
    _mountedVisible = widget.animateOnMount ? false : widget.visible;
    if (widget.animateOnMount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _mountedVisible = widget.visible);
        if (widget.visible) _controller.forward();
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.visible) _controller.forward();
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
      curve: Curves.linear,
      reverseCurve: Curves.linear,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.linear,
        reverseCurve: Curves.linear,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.linear,
        reverseCurve: Curves.linear,
      ),
    );
  }

  @override
  void didUpdateWidget(M3FloatingToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) {
      // Update visible state (used for mount animation) and trigger inner animations
      setState(() => _mountedVisible = widget.visible);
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

  Offset _getToolbarSlideOffset() {
    switch (widget.animationDirection) {
      case M3ToolbarAnimationDirection.bottom:
        return const Offset(0, 1.0);
      case M3ToolbarAnimationDirection.top:
        return const Offset(0, -1.0);
      case M3ToolbarAnimationDirection.left:
        return const Offset(-1.0, 0);
      case M3ToolbarAnimationDirection.right:
        return const Offset(1.0, 0);
    }
  }

  bool _hasVisibleActions() => widget.actions.any((action) => !action.hide);

  @override
  Widget build(BuildContext context) {
    final bool showPillContainer = _hasVisibleActions();

    return SafeArea(
      minimum: EdgeInsets.fromLTRB(
        widget.horizontalPadding,
        0,
        widget.horizontalPadding,
        widget.bottomPadding,
      ),
      child: AnimatedSlide(
        offset: _mountedVisible ? Offset.zero : _getToolbarSlideOffset(),
        duration: widget.slideDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: _mountedVisible ? 1.0 : 0.0,
          duration: widget.slideDuration,
          curve: Curves.easeInOut,
          child: IgnorePointer(
            ignoring: !_mountedVisible,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: widget.maxWidth),
                child: Row(
                  spacing: 12,
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: widget.alignment,
                  children: <Widget>[
                    // Pinned FAB - visible when primaryAction exists and is enabled
                    if (widget.primaryAction != null && widget.pinPrimaryAction)
                      AnimatedSwitcher(
                        duration: widget.slideDuration,
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) =>
                                SlideTransition(
                                  position: Tween<Offset>(
                                    begin: _getToolbarSlideOffset(),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: widget.enableScale
                                      ? ScaleTransition(
                                          scale: Tween<double>(
                                            begin: 0.92,
                                            end: 1.0,
                                          ).animate(animation),
                                          child: child,
                                        )
                                      : child,
                                ),
                        child: widget.primaryVisible
                            ? LayoutBuilder(
                                key: const ValueKey<String>(
                                  'pinned_primary_visible',
                                ),
                                builder: (context, constraints) {
                                  // compute translation: aim for a small consistent gap between FAB and pill
                                  final bool hasPill = _hasVisibleActions();
                                  const double desiredGap = 8.0;
                                  const double rowSpacing = 12.0;
                                  double shift = (desiredGap - rowSpacing)
                                      .clamp(-24.0, 24.0);

                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    final RenderBox? box =
                                        _pillKey.currentContext
                                                ?.findRenderObject()
                                            as RenderBox?;
                                    final double measured =
                                        (box?.size.width ?? 0.0);
                                    if ((measured - _pillWidth).abs() > 0.5) {
                                      if (mounted) {
                                        setState(() => _pillWidth = measured);
                                      }
                                    }
                                  });

                                  return IgnorePointer(
                                    ignoring: !widget.primaryVisible,
                                    child: AnimatedContainer(
                                      duration: widget.slideDuration,
                                      curve: Curves.linear,
                                      transform: Matrix4.translationValues(
                                        hasPill ? -shift : 0.0,
                                        0.0,
                                        0.0,
                                      ),
                                      child: RepaintBoundary(
                                        child: widget.primaryAction!,
                                      ),
                                    ),
                                  );
                                },
                              )
                            : const SizedBox.shrink(
                                key: ValueKey<String>('pinned_primary_hidden'),
                              ),
                      ),

                    // Animated pill container - hides when no visible actions
                    AnimatedSwitcher(
                      duration: widget.slideDuration,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder:
                          (Widget child, Animation<double> animation) =>
                              SlideTransition(
                                position: Tween<Offset>(
                                  begin: _getToolbarSlideOffset(),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: widget.enableScale
                                    ? ScaleTransition(
                                        scale: Tween<double>(
                                          begin: 0.92,
                                          end: 1.0,
                                        ).animate(animation),
                                        child: child,
                                      )
                                    : child,
                              ),
                      child: showPillContainer
                          ? _AnimatedPillContainer(
                              key: _pillKey,
                              controller: _controller,
                              slideAnimation: _slideAnimation,
                              fadeAnimation: _fadeAnimation,
                              scaleAnimation: _scaleAnimation,
                              slideOffset: _getToolbarSlideOffset(),
                              enableScale: widget.enableScale,
                              actions: widget.actions,
                              vibrant: widget.vibrant,
                              staggerActions: widget.staggerActions,
                              staggerDelay: widget.staggerDelay,
                              actionSlideDirection: widget.actionSlideDirection,
                              actionSlideDuration: widget.actionSlideDuration,
                              overflowItems: widget.overflowItems,
                              onOverflowSelected: widget.onOverflowSelected,
                            )
                          : const SizedBox.shrink(
                              key: ValueKey('pill_container_hidden'),
                            ),
                    ),

                    // Non-pinned FAB - animates with pill
                    if (widget.primaryAction != null &&
                        !widget.pinPrimaryAction)
                      AnimatedSwitcher(
                        duration: widget.slideDuration,
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) =>
                                SlideTransition(
                                  position: Tween<Offset>(
                                    begin: _getToolbarSlideOffset(),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                ),
                        child: widget.primaryVisible
                            ? AnimatedBuilder(
                                key: const ValueKey<String>(
                                  'unpinned_primary_visible',
                                ),
                                animation: _controller,
                                builder: (context, child) => SlideTransition(
                                  position: Tween<Offset>(
                                    begin: _getToolbarSlideOffset(),
                                    end: Offset.zero,
                                  ).animate(_slideAnimation),
                                  child: FadeTransition(
                                    opacity: _fadeAnimation,
                                    child: child,
                                  ),
                                ),
                                child: RepaintBoundary(
                                  child: widget.primaryAction!,
                                ),
                              )
                            : const SizedBox.shrink(
                                key: ValueKey<String>(
                                  'unpinned_primary_hidden',
                                ),
                              ),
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

/// Animated pill container wrapper
class _AnimatedPillContainer extends StatelessWidget {
  const _AnimatedPillContainer({
    super.key,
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
    required this.actionSlideDirection,
    required this.actionSlideDuration,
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
  final M3ActionSlideDirection actionSlideDirection;
  final Duration actionSlideDuration;
  final List<PopupMenuEntry<Object>> overflowItems;
  final ValueChanged<Object>? onOverflowSelected;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: _PillContainer(
      actions: actions,
      vibrant: vibrant,
      staggerActions: staggerActions,
      staggerDelay: staggerDelay,
      actionSlideDirection: actionSlideDirection,
      actionSlideDuration: actionSlideDuration,
      controller: controller,
      overflowItems: overflowItems,
      onOverflowSelected: onOverflowSelected,
    ),
  );
}

/// Pill container with dynamic action visibility
class _PillContainer extends StatelessWidget {
  const _PillContainer({
    required this.actions,
    required this.vibrant,
    required this.staggerActions,
    required this.staggerDelay,
    required this.actionSlideDirection,
    required this.actionSlideDuration,
    required this.controller,
    required this.overflowItems,
    this.onOverflowSelected,
  });

  final List<M3ToolbarAction> actions;
  final bool vibrant;
  final bool staggerActions;
  final Duration staggerDelay;
  final M3ActionSlideDirection actionSlideDirection;
  final Duration actionSlideDuration;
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
      child: AnimatedSize(
        duration: actionSlideDuration,
        curve: Curves.easeInOutCubic,
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Render all actions with individual animations
              for (int index = 0; index < actions.length; index++)
                _AnimatedActionItem(
                  key: ValueKey('action_item_${actions[index].tooltip}_$index'),
                  action: actions[index],
                  index: index,
                  foregroundColor: fg,
                  theme: theme,
                  staggerActions: staggerActions,
                  staggerDelay: staggerDelay,
                  slideDirection: actionSlideDirection,
                  slideDuration: actionSlideDuration,
                  controller: controller,
                ),

              // Overflow menu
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
      ),
    );
  }
}

/// Individual action with slide-in/slide-out animation
class _AnimatedActionItem extends StatelessWidget {
  const _AnimatedActionItem({
    super.key,
    required this.action,
    required this.index,
    required this.foregroundColor,
    required this.theme,
    required this.staggerActions,
    required this.staggerDelay,
    required this.slideDirection,
    required this.slideDuration,
    required this.controller,
  });

  final M3ToolbarAction action;
  final int index;
  final Color foregroundColor;
  final ThemeData theme;
  final bool staggerActions;
  final Duration staggerDelay;
  final M3ActionSlideDirection slideDirection;
  final Duration slideDuration;
  final AnimationController controller;

  Offset _getActionSlideOffset() {
    switch (slideDirection) {
      case M3ActionSlideDirection.fromLeft:
        return const Offset(-0.5, 0);
      case M3ActionSlideDirection.fromRight:
        return const Offset(0.5, 0);
      case M3ActionSlideDirection.fromTop:
        return const Offset(0, -0.5);
      case M3ActionSlideDirection.fromBottom:
        return const Offset(0, 0.5);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedSlide(
    offset: action.hide ? _getActionSlideOffset() : Offset.zero,
    duration: slideDuration,
    curve: Curves.linear,
    child: AnimatedOpacity(
      opacity: action.hide ? 0.0 : 1.0,
      duration: slideDuration,
      curve: Curves.linear,
      child: AnimatedScale(
        scale: action.hide ? 0.8 : 1.0,
        duration: slideDuration,
        curve: Curves.linear,
        child: AnimatedSize(
          duration: slideDuration,
          curve: Curves.easeInOutCubic,
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: action.hide ? 0 : null,
            child: staggerActions
                ? _StaggeredAction(
                    action: action,
                    foregroundColor: foregroundColor,
                    theme: theme,
                    delay: staggerDelay * index,
                    controller: controller,
                  )
                : _InteractiveAction(
                    action: action,
                    foregroundColor: foregroundColor,
                    theme: theme,
                  ),
          ),
        ),
      ),
    ),
  );
}

/// Interactive action with hover effects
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

    setState(() {});
    if (hovering) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  void _onTapDown(TapDownDetails details) => _hoverController.reverse();
  void _onTapUp(TapUpDetails details) {
    if (_isHovered) _hoverController.forward();
  }

  void _onTapCancel() => _hoverController.reverse();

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
                      if (label.isNotEmpty)
                        Text(
                          label,
                          style: widget.theme.textTheme.labelSmall?.copyWith(
                            color: widget.foregroundColor,
                          ),
                        ),
                      IconTheme.merge(
                        data: IconThemeData(color: widget.foregroundColor),
                        child: widget.action.child,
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

/// Staggered action with entrance animation
class _StaggeredAction extends StatefulWidget {
  const _StaggeredAction({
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

    setState(() {});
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
      child: MouseRegion(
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
    );
  }
}
