import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
  double _pillWidth = 0.0;
  double _primaryWidth = 0.0;
  double _primaryHeight = 0.0;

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

  double _calcFabLeft({
    required bool showPill,
    required double maxWidth,
    required double fabWidth,
    required bool placeRight,
  }) {
    const double gap = 8.0;
    final double clampedFabWidth = fabWidth > 0 ? fabWidth : 56.0;

    // When pill is hidden, align FAB to the left safe padding so it stays visible
    if (!showPill) {
      return widget.horizontalPadding.clamp(
        0.0,
        (maxWidth - clampedFabWidth).clamp(0.0, maxWidth),
      );
    }

    final double center = maxWidth / 2;
    final double left = placeRight
        ? center + (_pillWidth / 2) + gap
        : center - (_pillWidth / 2) - gap - clampedFabWidth;
    return left.clamp(0.0, (maxWidth - clampedFabWidth).clamp(0.0, maxWidth));
  }

  @override
  Widget build(BuildContext context) {
    final bool showPillContainer = _hasVisibleActions();
    final bool showPrimaryAction = widget.primaryVisible;
    final double fabScale = showPillContainer ? 1.0 : 1.25;
    // Keep the toolbar visible if the FAB should be visible, even when
    // widget.visible is false. This prevents the FAB from disappearing
    // when the pill container hides.
    final bool outerVisible = _mountedVisible || showPrimaryAction;

    return SafeArea(
      minimum: EdgeInsets.fromLTRB(
        widget.horizontalPadding,
        0,
        widget.horizontalPadding,
        widget.bottomPadding,
      ),
      child: AnimatedSlide(
        offset: outerVisible ? Offset.zero : _getToolbarSlideOffset(),
        duration: widget.slideDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: outerVisible ? 1.0 : 0.0,
          duration: widget.slideDuration,
          curve: Curves.easeInOut,
          child: IgnorePointer(
            ignoring: !outerVisible,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: widget.maxWidth),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double maxWidth = constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : MediaQuery.of(context).size.width;
                  final double minStackHeight =
                      (_primaryHeight > 0 ? _primaryHeight : 56.0) * fabScale;

                  return SizedBox(
                    width: maxWidth,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: <Widget>[
                        SizedBox(height: minStackHeight),
                        // Pill container stays centered
                        Align(
                          alignment: Alignment.center,
                          child: AnimatedSize(
                            duration: widget.slideDuration,
                            curve: Curves.easeInOutCubic,
                            alignment: Alignment.centerLeft,
                            child: AnimatedSwitcher(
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
                                  ? _MeasureSize(
                                      onChange: (Size size) {
                                        if (!mounted) return;
                                        if ((size.width - _pillWidth).abs() >
                                            0.5) {
                                          setState(
                                            () => _pillWidth = size.width,
                                          );
                                        }
                                      },
                                      child: _AnimatedPillContainer(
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
                                        actionSlideDirection:
                                            widget.actionSlideDirection,
                                        actionSlideDuration:
                                            widget.actionSlideDuration,
                                        overflowItems: widget.overflowItems,
                                        onOverflowSelected:
                                            widget.onOverflowSelected,
                                      ),
                                    )
                                  : const SizedBox.shrink(
                                      key: ValueKey('pill_container_hidden'),
                                    ),
                            ),
                          ),
                        ),

                        // Pinned FAB
                        if (widget.primaryAction != null &&
                            widget.pinPrimaryAction)
                          AnimatedPositioned(
                            duration: widget.slideDuration,
                            curve: Curves.easeOutCubic,
                            left: _calcFabLeft(
                              showPill: showPillContainer,
                              maxWidth: maxWidth,
                              fabWidth: _primaryWidth,
                              placeRight: false,
                            ),
                            child: SizedBox(
                              height: minStackHeight,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: IgnorePointer(
                                  ignoring: !showPrimaryAction,
                                  child: AnimatedOpacity(
                                    opacity: showPrimaryAction ? 1.0 : 0.0,
                                    duration: widget.slideDuration,
                                    curve: Curves.easeOutCubic,
                                    child: _MeasureSize(
                                      onChange: (Size size) {
                                        if (!mounted) return;
                                        final bool widthChanged =
                                            (size.width - _primaryWidth).abs() >
                                            0.5;
                                        final bool heightChanged =
                                            (size.height - _primaryHeight)
                                                .abs() >
                                            0.5;
                                        if (widthChanged || heightChanged) {
                                          setState(() {
                                            _primaryWidth = size.width;
                                            _primaryHeight = size.height;
                                          });
                                        }
                                      },
                                      child: AnimatedScale(
                                        scale: fabScale,
                                        duration: widget.slideDuration,
                                        curve: Curves.easeOutCubic,
                                        child: RepaintBoundary(
                                          child: widget.primaryAction!,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Non-pinned FAB
                        if (widget.primaryAction != null &&
                            !widget.pinPrimaryAction)
                          AnimatedPositioned(
                            duration: widget.slideDuration,
                            curve: Curves.easeOutCubic,
                            left: _calcFabLeft(
                              showPill: showPillContainer,
                              maxWidth: maxWidth,
                              fabWidth: _primaryWidth,
                              placeRight: true,
                            ),
                            top: ((minStackHeight - _primaryHeight) / 2).clamp(
                              0.0,
                              minStackHeight,
                            ),
                            child: AnimatedBuilder(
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
                              child: IgnorePointer(
                                ignoring: !showPrimaryAction,
                                child: AnimatedOpacity(
                                  opacity: showPrimaryAction ? 1.0 : 0.0,
                                  duration: widget.slideDuration,
                                  curve: Curves.easeOutCubic,
                                  child: AnimatedScale(
                                    scale: fabScale,
                                    duration: widget.slideDuration,
                                    curve: Curves.easeOutCubic,
                                    child: _MeasureSize(
                                      onChange: (Size size) {
                                        if (!mounted) return;
                                        final bool widthChanged =
                                            (size.width - _primaryWidth).abs() >
                                            0.5;
                                        final bool heightChanged =
                                            (size.height - _primaryHeight)
                                                .abs() >
                                            0.5;
                                        if (widthChanged || heightChanged) {
                                          setState(() {
                                            _primaryWidth = size.width;
                                            _primaryHeight = size.height;
                                          });
                                        }
                                      },
                                      child: RepaintBoundary(
                                        child: widget.primaryAction!,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, required super.child});

  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderMeasureSize).onChange = onChange;
  }
}

class _RenderMeasureSize extends RenderProxyBox {
  _RenderMeasureSize(this.onChange);

  ValueChanged<Size> onChange;
  Size? _oldSize;

  @override
  void performLayout() {
    super.performLayout();
    final Size newSize = child?.size ?? Size.zero;
    if (_oldSize == newSize) return;
    _oldSize = newSize;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(newSize));
  }
}

/// Animated pill container wrapper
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
