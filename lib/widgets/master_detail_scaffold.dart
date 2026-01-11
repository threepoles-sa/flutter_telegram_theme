import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/models/pane_display_mode.dart';
import 'package:salon_template/widgets/pane_control_bar.dart';

// ============================================================================
// CONFIGURABLE ANIMATION SETTINGS
// ============================================================================

/// Duration for the detail content fade animation (in/out)
const Duration kDetailFadeDuration = Duration(milliseconds: 300);

/// Minimum opacity during selection change crossfade (0.0 - 1.0)
const double kCrossfadeMinOpacity = 0.0;

/// Luxury curve: Fast at beginning (70%), smooth and slow at the end (30%)
/// Creates a premium, polished feeling
const Curve kSlideAnimationCurve = Curves.fastOutSlowIn;

// ============================================================================

/// Callback type for building the list widget with optional selection support.
typedef ListWidgetBuilder = Widget Function(String? selectedId);

/// A generic wrapper that handles:
/// 1. Responsive layout (Split vs Stack)
/// 2. Animated split-view transitions on desktop
/// 3. Selection highlighting support
class MasterDetailScaffold extends StatelessWidget {
  final ListWidgetBuilder listWidgetBuilder;
  final double sidebarWidthRatio;
  final String parameterName; // Generic parameter support

  /// Enable/disable OnePlus Canvas-style control bars
  final bool showControlBars;

  /// Height of the control bar at top of each pane
  final double controlBarHeight;

  /// Border radius for rounded corners on panes
  final double borderRadius;

  const MasterDetailScaffold({
    required this.listWidgetBuilder,
    super.key,
    this.sidebarWidthRatio = 0.5,
    this.parameterName = 'id', // Default to 'id'
    this.showControlBars = true,
    this.controlBarHeight = 44.0,
    this.borderRadius = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLarge = !context.isMobile;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) => Scaffold(
        body: AutoRouter(
          builder: (BuildContext context, Widget child) {
            final RouteData currentRoute = context.router.current;
            // Use the generic parameter name
            final String? selectedId = currentRoute.pathParams.optString(
              parameterName,
            );
            final bool hasSelection =
                selectedId != null && selectedId.isNotEmpty;

            if (!isLarge) {
              return child;
            }

            return _AnimatedSplitView(
              constraints: constraints,
              sidebarWidthRatio: sidebarWidthRatio,
              listWidgetBuilder: listWidgetBuilder,
              hasSelection: hasSelection,
              selectedId: selectedId,
              detailChild: child,
              showControlBars: showControlBars,
              controlBarHeight: controlBarHeight,
              borderRadius: borderRadius,
            );
          },
        ),
      ),
    );
  }
}

class _AnimatedSplitView extends StatefulWidget {
  final BoxConstraints constraints;
  final double sidebarWidthRatio;
  final ListWidgetBuilder listWidgetBuilder;
  final bool hasSelection;
  final String? selectedId;
  final Widget detailChild;
  final bool showControlBars;
  final double controlBarHeight;
  final double borderRadius;

  const _AnimatedSplitView({
    required this.constraints,
    required this.sidebarWidthRatio,
    required this.listWidgetBuilder,
    required this.hasSelection,
    required this.selectedId,
    required this.detailChild,
    required this.showControlBars,
    required this.controlBarHeight,
    required this.borderRadius,
  });

  @override
  State<_AnimatedSplitView> createState() => _AnimatedSplitViewState();
}

class _AnimatedSplitViewState extends State<_AnimatedSplitView>
    with TickerProviderStateMixin {
  late AnimationController _widthController; // Handles Master/Detail open/close
  late AnimationController
  _ratioController; // Handles transitions between split ratios
  late AnimationController
  _fadeController; // Handles crossfades between detail content
  late AnimationController
  _radiusController; // Handles the slow corner radius transition
  late AnimationController _blurController; // Handles smooth blur for resizing
  late AnimationController
  _handleController; // Handles divider handle activation
  late AnimationController
  _paneFadeController; // Handles fade for pane opening/closing
  late AnimationController
  _controlBarSlideController; // Handles control bar slide animation

  late Animation<double> _ratioAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _widthAnimation; // Entrance/Exit animation
  late Animation<double> _radiusAnimation; // Slow radius animation
  late Animation<double> _blurAnimation; // Blur animation for resizing
  late Animation<double> _handleAnimation; // Handle height/color animation
  late Animation<double> _paneFadeAnimation; // Fade animation for panes
  late Animation<Offset> _controlBarSlideAnimation; // Control bar slide animation

  Widget? _currentShowingDetail;

  // Current target split ratio (independent of open/close state)
  late double _targetSplitRatio;

  // UI state for divider
  bool _isResizing = false;
  bool _isHovering = false;
  bool _isEntranceAnimation = false;

  // OnePlus Canvas-style split view state
  SplitViewState _splitViewState = const SplitViewState();

  // 2-finger gesture tracking
  final Map<int, double> _pointerPositions = <int, double>{};
  int? _leadPointerId;
  double? _leadPointerStartDx;
  bool _isSwiping = false;

  // No longer using average X as it fails on emulators due to mirroring

  void _handlePointerDown(PointerDownEvent event) {
    _pointerPositions[event.pointer] = event.position.dx;
    
    // The first pointer down becomes the 'Lead' (mouse on emulator)
    if (_leadPointerId == null) {
      _leadPointerId = event.pointer;
      _leadPointerStartDx = event.position.dx;
    }

    if (_pointerPositions.length >= 2) {
      _isSwiping = true;
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    _pointerPositions[event.pointer] = event.position.dx;

    // We only process swipes if at least 2 pointers are down
    // but we follow the 'Lead' pointer's delta to support emulator mirroring
    if (_isSwiping && _pointerPositions.length >= 2 && _leadPointerId != null && _leadPointerStartDx != null) {
      // Ensure the lead pointer is still down, if not, pick the next available one
      if (!_pointerPositions.containsKey(_leadPointerId)) {
        _leadPointerId = _pointerPositions.keys.first;
        _leadPointerStartDx = _pointerPositions[_leadPointerId];
        return;
      }

      final double currentLeadX = _pointerPositions[_leadPointerId!]!;
      final double delta = currentLeadX - _leadPointerStartDx!;
      const double threshold = 35.0;

      if (delta.abs() > threshold) {
        final bool isRtl = Directionality.of(context) == TextDirection.rtl;

        if (delta > 0) {
          // Swipe Right
          if (isRtl) {
            _handleExpand(PaneType.detail);
          } else {
            _handleExpand(PaneType.master);
          }
        } else {
          // Swipe Left
          if (isRtl) {
            _handleExpand(PaneType.master);
          } else {
            _handleExpand(PaneType.detail);
          }
        }
        
        // Continuous Swipe: Update the anchor to current position
        _leadPointerStartDx = currentLeadX;
      }
    }
  }

  void _handlePointerUp(PointerEvent event) {
    _pointerPositions.remove(event.pointer);
    
    if (_pointerPositions.length < 2) {
      _isSwiping = false;
    }

    // If the lead pointer was lifted, reassign to the next one if available
    if (event.pointer == _leadPointerId) {
      if (_pointerPositions.isNotEmpty) {
        _leadPointerId = _pointerPositions.keys.first;
        _leadPointerStartDx = _pointerPositions[_leadPointerId];
      } else {
        _leadPointerId = null;
        _leadPointerStartDx = null;
      }
    }
  }

  @override
  void initState() {
    super.initState();

    // Initialize the base ratio
    _targetSplitRatio = widget.sidebarWidthRatio;

    // 1. Width Controller (Open/Close)
    _widthController = AnimationController(
      duration: const Duration(milliseconds: 600),
      reverseDuration: const Duration(milliseconds: 300), // Faster closing
      vsync: this,
    );
    _widthAnimation = CurvedAnimation(
      parent: _widthController,
      curve: kSlideAnimationCurve,
      reverseCurve: Curves.easeInCubic, // Smooth, fast closing
    );

    // 1b. Radius Controller (Slow transition)
    _radiusController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _radiusAnimation = CurvedAnimation(
      parent: _radiusController,
      curve: Curves.easeInOut,
    );

    // 1c. Blur Controller (Opening/Closing blur - ends 200ms before animation)
    _blurController = AnimationController(
      duration: const Duration(milliseconds: 250),
      reverseDuration: const Duration(milliseconds: 100),  
      vsync: this,
    );
    _blurAnimation = CurvedAnimation(
      parent: _blurController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.linear,
    );

    // 1d. Handle Controller (Hover/Drag)
    _handleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _handleAnimation = CurvedAnimation(
      parent: _handleController,
      curve: Curves.easeInOut,
    );

    // 1e. Pane Fade Controller (Opening/Closing fade)
    _paneFadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      reverseDuration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _paneFadeAnimation = CurvedAnimation(
      parent: _paneFadeController,
      curve: Curves.easeIn,
      reverseCurve: Curves.easeOut,
    );

    // 2. Ratio Controller (Transition between modes)
    _ratioController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _ratioAnimation =
        Tween<double>(begin: _targetSplitRatio, end: _targetSplitRatio).animate(
          CurvedAnimation(parent: _ratioController, curve: Curves.easeOutCubic),
        );

    // 3. Fade Controller (Crossfades)
    _fadeController = AnimationController(
      duration: kDetailFadeDuration,
      vsync: this,
      value: 1.0,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.linear,
    );

    // 4. Control Bar Slide Controller
    _controlBarSlideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _controlBarSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.0), // Start from top (off-screen)
      end: Offset.zero, // End at normal position
    ).animate(
      CurvedAnimation(
        parent: _controlBarSlideController,
        curve: Curves.easeOutCubic,
      ),
    );

    if (widget.hasSelection) {
      _widthController.value = 1.0;
      _radiusController.value = 1.0;
      _paneFadeController.value = 1.0;
      _controlBarSlideController.value = 1.0;
      _currentShowingDetail = widget.detailChild;
    }
  }

  @override
  void didUpdateWidget(_AnimatedSplitView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.sidebarWidthRatio != oldWidget.sidebarWidthRatio) {
      setState(() {
        _targetSplitRatio = widget.sidebarWidthRatio;
        _ratioAnimation = AlwaysStoppedAnimation<double>(_targetSplitRatio);
      });
    }

    if (widget.hasSelection && !oldWidget.hasSelection) {
      _targetSplitRatio = widget.sidebarWidthRatio;
      _ratioAnimation = AlwaysStoppedAnimation<double>(_targetSplitRatio);
      _splitViewState = _splitViewState.copyWith(
        displayMode: PaneDisplayMode.balanced,
        customBalancedRatio: _targetSplitRatio,
      );

      _isEntranceAnimation = true;
      _blurController.forward();
      _paneFadeController.forward();
      _widthController.forward().then((_) {
        if (mounted) {
          _isEntranceAnimation = false;
        }
      });
      _radiusController.forward();
      _fadeController.value = 0.0;
      _fadeController.forward();
      
      // Slide in control bar after a delay (200ms into 600ms animation)
      Future<void>.delayed(const Duration(milliseconds: 350), () {
        if (mounted) {
          _controlBarSlideController.forward();
          _blurController.reverse();
        }
      });
    } else if (!widget.hasSelection && oldWidget.hasSelection) {
      _controlBarSlideController.reverse();
      _blurController.reverse();
      _paneFadeController.reverse();
      _widthController.reverse();
      _radiusController.reverse();
    }

    if (widget.selectedId != oldWidget.selectedId &&
        widget.hasSelection &&
        oldWidget.hasSelection) {
      _performCrossfade(oldWidget.detailChild);
    }
  }

  Future<void> _performCrossfade(Widget oldChild) async {
    // Stop any current animation to prevent conflicts
    _fadeController.stop();

    setState(() {
      _currentShowingDetail = oldChild;
    });

    // Fade current (old) content out to transparent (white background shows through)
    await _fadeController.animateTo(kCrossfadeMinOpacity);

    if (!mounted) return;

    // Swap to new content while transparent
    setState(() {
      _currentShowingDetail = widget.detailChild;
    });

    // Fade new content in
    _fadeController.forward();
  }

  void _handleDividerDrag(DragUpdateDetails details, double totalWidth) {
    if (_widthController.status != AnimationStatus.completed) {
      return;
    }

    if (_splitViewState.displayMode != PaneDisplayMode.balanced) {
      setState(() {
        _splitViewState = _splitViewState.copyWith(
          displayMode: PaneDisplayMode.balanced,
        );
      });
    }

    const double innerDividerWidth = 32.0;
    final double availableWidth = totalWidth - innerDividerWidth;

    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final double dragDelta = isRtl ? -details.delta.dx : details.delta.dx;

    final double currentSidebarWidth = availableWidth * _targetSplitRatio;
    final double newSidebarWidth = currentSidebarWidth + dragDelta;

    final double newRatio = (newSidebarWidth / availableWidth).clamp(
      PaneRatios.minDragRatio,
      PaneRatios.maxDragRatio,
    );

    if (newRatio != _targetSplitRatio) {
      setState(() {
        _targetSplitRatio = newRatio;
        _ratioAnimation = AlwaysStoppedAnimation<double>(newRatio);
        _splitViewState = _splitViewState.copyWith(
          customBalancedRatio: newRatio,
        );
      });
    }
  }

  void _handleExpand(PaneType type) {
    if (type == PaneType.master) {
      _transitionToMode(PaneDisplayMode.masterExpanded);
    } else {
      _transitionToMode(PaneDisplayMode.detailExpanded);
    }
  }

  void _handleMaximize(PaneType paneType) {
    if (paneType == PaneType.master) {
      _handleCloseDetail();
    } else {
      _transitionToMode(PaneDisplayMode.detailMaximized);
    }
  }

  void _handleCloseDetail() {
    if (mounted) {
      context.router.removeLast();
    }
  }

  void _restorePaneToBalanced(PaneType paneType) {
    final PaneDisplayMode newMode = paneType == PaneType.master
        ? PaneDisplayMode.masterExpanded
        : PaneDisplayMode.detailExpanded;
    _transitionToMode(newMode);
  }

  void _handleSplit() {
    setState(() {
      _splitViewState = _splitViewState.copyWith(customBalancedRatio: 0.5);
    });
    _transitionToMode(PaneDisplayMode.balanced, targetRatio: 0.5);
  }

  Future<void> _transitionToMode(
    PaneDisplayMode newMode, {
    double? targetRatio,
  }) async {
    final double endRatio =
        targetRatio ??
        _splitViewState.copyWith(displayMode: newMode).getMasterRatio();

    if (_splitViewState.displayMode == newMode && _targetSplitRatio == endRatio)
      return;

    setState(() {
      _currentShowingDetail = widget.detailChild;
      _ratioController.value = 0;
      _ratioAnimation = Tween<double>(begin: _targetSplitRatio, end: endRatio)
          .animate(
            CurvedAnimation(
              parent: _ratioController,
              curve: Curves.slowMiddle,
            ),
          );

      _splitViewState = _splitViewState.copyWith(isTransitioning: true);
    });

    _blurController.forward();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await _ratioController.forward();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _blurController.reverse();

    if (mounted) {
      setState(() {
        _targetSplitRatio = endRatio;
        _currentShowingDetail = null;
        _splitViewState = _splitViewState.copyWith(
          displayMode: newMode,
          isTransitioning: false,
        );
      });
    }
  }

  void _updateHandleState() {
    if (_isHovering || _isResizing) {
      _handleController.forward();
    } else {
      _handleController.reverse();
    }
  }

  @override
  void dispose() {
    _widthController.dispose();
    _ratioController.dispose();
    _fadeController.dispose();
    _radiusController.dispose();
    _blurController.dispose();
    _handleController.dispose();
    _paneFadeController.dispose();
    _controlBarSlideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge(<Listenable>[
      _widthController,
      _ratioController,
      _fadeController,
      _radiusController,
      _blurController,
      _handleController,
      _paneFadeController,
      _controlBarSlideController,
    ]),
    builder: (BuildContext context, Widget? _) {
      final double totalWidth = widget.constraints.maxWidth;
      final bool showDetail = _widthController.value > 0.01;

      final double layoutProgress = _widthAnimation.value;
      final double radiusProgress = _radiusAnimation.value;
      const double topBottomPadding = 0.0;
      final double currentBorderRadius = 12 * radiusProgress;

      final double effectiveMasterRatio =
          1.0 - (1.0 - _ratioAnimation.value) * _widthAnimation.value;

      const double dividerWidth = 12.0;

      final double availableWidth =
          totalWidth - (showDetail ? dividerWidth : 0);

      final double sidebarWidth = availableWidth * effectiveMasterRatio;
      final double detailWidth = availableWidth - sidebarWidth;

      final bool isMasterMaximized =
          !showDetail || _splitViewState.isPaneMaximized(PaneType.master);
      final bool isDetailMaximized = _splitViewState.isPaneMaximized(
        PaneType.detail,
      );

      final Widget masterContent = widget.listWidgetBuilder(widget.selectedId);

      return Listener(
        onPointerDown: _handlePointerDown,
        onPointerMove: _handlePointerMove,
        onPointerUp: _handlePointerUp,
        onPointerCancel: _handlePointerUp,
        child: Container(
          color: Colors.black,
          child: SafeArea(
            // Only apply top/bottom SafeArea when details are shown (Master + Detail view)
            // Left/right are always false to prevent horizontal overflow in split-view
            top: showDetail,
            bottom: showDetail,
            left: false,
            right: false,
            child: Row(
              children: <Widget>[
                if (!isDetailMaximized)
                  _PaneScope(
                    paneType: PaneType.master,
                    content: masterContent,
                    width: isMasterMaximized
                        ? sidebarWidth
                        : sidebarWidth - (4.0 * layoutProgress),
                    padding: EdgeInsetsDirectional.only(
                      top: isMasterMaximized ? 0 : topBottomPadding,
                      bottom: isMasterMaximized ? 0 : topBottomPadding,
                      end: isMasterMaximized ? 0 : 4.0 * layoutProgress,
                    ),
                    borderRadius: isMasterMaximized ? 0 : currentBorderRadius,
                    showControlBars: widget.showControlBars && showDetail,
                    blurSigma: _blurAnimation.value * 25.0,
                    onExpand: () => _handleExpand(PaneType.master),
                    onMaximize: () => _handleMaximize(PaneType.master),
                    onSplit: _handleSplit,
                    isResizing: _isResizing,
                    displayMode: _splitViewState.displayMode,
                    opacity: const AlwaysStoppedAnimation<double>(1.0),
                    paneFadeOpacity: const AlwaysStoppedAnimation<double>(1.0),
                    restoreToBalanced: () =>
                        _restorePaneToBalanced(PaneType.master),
                    layoutProgress: layoutProgress,
                    controlBarSlideAnimation: _controlBarSlideAnimation,
                  ),

                if (showDetail &&
                    (_splitViewState.displayMode == PaneDisplayMode.balanced ||
                        _splitViewState.displayMode ==
                            PaneDisplayMode.masterExpanded ||
                        _splitViewState.displayMode ==
                            PaneDisplayMode.detailExpanded))
                  _DividerHandle(
                    width: dividerWidth,
                    handleProgress: _handleAnimation.value,
                    onHoverChanged: (bool h) {
                      setState(() {
                        _isHovering = h;
                        _updateHandleState();
                      });
                    },
                    onDragStart: () {
                      setState(() {
                        _isResizing = true;
                        _updateHandleState();
                      });
                      _blurController.forward();
                    },
                    onDragEnd: () {
                      setState(() {
                        _isResizing = false;
                        _updateHandleState();
                      });
                      _blurController.reverse();
                    },
                    onDragCancel: () {
                      setState(() {
                        _isResizing = false;
                        _updateHandleState();
                      });
                      _blurController.reverse();
                    },
                    onDragUpdate: (DragUpdateDetails d) =>
                        _handleDividerDrag(d, totalWidth),
                  ),

                if (showDetail && !isMasterMaximized)
                  _PaneScope(
                    paneType: PaneType.detail,
                    content: _currentShowingDetail ?? widget.detailChild,
                    width: isDetailMaximized
                        ? detailWidth
                        : (detailWidth > (4.0 * layoutProgress)
                              ? detailWidth - (4.0 * layoutProgress)
                              : 0),
                    padding: EdgeInsetsDirectional.only(
                      top: isDetailMaximized ? 0 : topBottomPadding,
                      bottom: isDetailMaximized ? 0 : topBottomPadding,
                      start: isDetailMaximized ? 0 : 4.0 * layoutProgress,
                    ),
                    borderRadius: isDetailMaximized ? 0 : currentBorderRadius,
                    showControlBars: widget.showControlBars && showDetail,
                    blurSigma:  _blurAnimation.value * 25.0,
                    onExpand: () => _handleExpand(PaneType.detail),
                    onClose: _handleCloseDetail,
                    onSplit: _handleSplit,
                    isResizing: _isResizing,
                    displayMode: _splitViewState.displayMode,
                    opacity: _fadeAnimation,
                    paneFadeOpacity: _paneFadeAnimation,
                    restoreToBalanced: () =>
                        _restorePaneToBalanced(PaneType.detail),
                    balancedWidth:
                        (availableWidth * (1.0 - _targetSplitRatio)) - 4.0,
                    layoutProgress: layoutProgress,
                    controlBarSlideAnimation: _controlBarSlideAnimation,
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Specialized internal widget to handle individual pane rendering and performance.
class _PaneScope extends StatelessWidget {
  final PaneType paneType;
  final Widget content;
  final double width;
  final EdgeInsetsDirectional padding;
  final double borderRadius;
  final bool showControlBars;
  final double blurSigma;
  final VoidCallback? onExpand;
  final VoidCallback? onMaximize;
  final VoidCallback? onClose;
  final VoidCallback? onSplit;
  final bool isResizing;
  final PaneDisplayMode displayMode;
  final Animation<double> opacity;
  final Animation<double> paneFadeOpacity;
  final VoidCallback restoreToBalanced;
  final double? balancedWidth;
  final double? layoutProgress;
  final Animation<Offset>? controlBarSlideAnimation;

  const _PaneScope({
    required this.paneType,
    required this.content,
    required this.width,
    required this.padding,
    required this.borderRadius,
    required this.showControlBars,
    required this.blurSigma,
    required this.isResizing,
    required this.displayMode,
    required this.restoreToBalanced,
    required this.opacity,
    required this.paneFadeOpacity,
    this.onExpand,
    this.onMaximize,
    this.onClose,
    this.onSplit,
    this.balancedWidth,
    this.layoutProgress,
    this.controlBarSlideAnimation,
  });

  @override
  Widget build(BuildContext context) {
    if (width <= 0.01) return const SizedBox.shrink();

    // Only apply slicing mode after entrance animation completes
    // During entrance (layoutProgress < 1), use OverflowBox instead
    final bool isEntranceAnimation = (layoutProgress ?? 1.0) < 0.99;
    final bool isSlicing = width < 300 && !isEntranceAnimation;
    final double targetWidth = balancedWidth ?? 0;

    final BorderRadiusDirectional effectiveBorderRadius =
        paneType == PaneType.master
        ? BorderRadiusDirectional.horizontal(end: Radius.circular(borderRadius))
        : BorderRadiusDirectional.horizontal(
            start: Radius.circular(borderRadius),
          );

    Widget innerContent = Stack(
      children: <Widget>[
        ClipRRect(
          borderRadius: effectiveBorderRadius,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (showControlBars)
                SlideTransition(
                  position: controlBarSlideAnimation ?? const AlwaysStoppedAnimation(Offset.zero),
                  child: PaneControlBar(
                    paneType: paneType,
                    currentMode: displayMode,
                    borderRadius: borderRadius,
                    onExpand: onExpand,
                    onMaximize: onMaximize,
                    onClose: onClose,
                    onSplit: onSplit,
                  ),
                ),
              Expanded(child: content),
            ],
          ),
        ),
        if (blurSigma > 0.1)
          Positioned.fill(
            child: RepaintBoundary(
              child: ClipRRect(
                borderRadius: effectiveBorderRadius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: blurSigma,
                    sigmaY: blurSigma,
                  ),
                  child: Container(
                    color: Colors.white.withOpacity(
                      0.08 + (blurSigma / 25.0) * 0.12,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (isResizing && blurSigma > 2.0)
          Center(
            child: Lottie.asset(
              'assets/lottie/resize.json',
              width: 100,
              height: 100,
              repeat: true,
            ),
          ),
      ],
    );

    Widget paneContent = Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: effectiveBorderRadius,
      ),
      child: FadeTransition(
        opacity: paneFadeOpacity,
        child: FadeTransition(opacity: opacity, child: innerContent),
      ),
    );

    // Apply Luxury Scale Effect with more pronounced animation
    // Master: 1.0 (no scaling - stays constant)
    // Detail: 0.88 (initial) -> 1.0 (scales up to full size, creates expansion feeling)
    if (layoutProgress != null) {
      final double scale = paneType == PaneType.detail
          ? 0.88 + (0.12 * layoutProgress!) // Detail scales from 0.88 to 1.0
          : 1.0; // Master stays at 1.0 (no scaling)

      paneContent = Transform.scale(
        scale: scale,
        alignment: paneType == PaneType.detail
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        child: paneContent,
      );
    }

    if (paneType == PaneType.detail &&
        !isSlicing &&
        balancedWidth != null &&
        width < targetWidth - 0.5 &&
        !isResizing) {
      paneContent = OverflowBox(
        minWidth: targetWidth,
        maxWidth: targetWidth,
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(width: targetWidth, child: paneContent),
      );
    }

    if (isSlicing) {
      paneContent = GestureDetector(
        onTap: restoreToBalanced,
        child: ClipRRect(
          borderRadius: effectiveBorderRadius,
          child: OverflowBox(
            minWidth: 300.0,
            maxWidth: 300.0,
            alignment: paneType == PaneType.master
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: 300.0,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: paneType == PaneType.master
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  end: paneType == PaneType.master
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  colors: <Color>[
                    Colors.transparent,
                    Colors.black.withOpacity(0.05),
                  ],
                  stops: const <double>[0.85, 1.0],
                ),
              ),
              child: IgnorePointer(ignoring: true, child: paneContent),
            ),
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: Padding(
        padding: padding,
        child: SizedBox(width: width, child: paneContent),
      ),
    );
  }
}

class _DividerHandle extends StatelessWidget {
  final double width;
  final double handleProgress;
  final ValueChanged<bool> onHoverChanged;
  final VoidCallback onDragStart;
  final VoidCallback onDragEnd;
  final VoidCallback onDragCancel;
  final ValueChanged<DragUpdateDetails> onDragUpdate;

  const _DividerHandle({
    required this.width,
    required this.handleProgress,
    required this.onHoverChanged,
    required this.onDragStart,
    required this.onDragEnd,
    required this.onDragCancel,
    required this.onDragUpdate,
  });

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.resizeColumn,
    child: GestureDetector(
      onForcePressStart: (_) => onHoverChanged(true),
      onForcePressEnd: (_) => onHoverChanged(false),
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: (_) => onDragStart(),
      onHorizontalDragEnd: (_) => onDragEnd(),
      onHorizontalDragCancel: onDragCancel,
      onHorizontalDragUpdate: onDragUpdate,
      child: Container(
        width: width,
        color: Colors.transparent,
        child: Center(
          child: RepaintBoundary(
            child: Container(
              width: 6,
              height: 80.0 + (handleProgress * 40.0),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(
                  0.75 + (handleProgress * 0.2), // Maps 0.75 to 0.95
                ),
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
