import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/models/pane_display_mode.dart';
import 'package:salon_template/widgets/pane_control_bar.dart';

// ============================================================================
// CONFIGURABLE ANIMATION SETTINGS
// ============================================================================

/// Duration for sidebar width animation when opening/closing detail pane
const Duration kSidebarAnimationDuration = Duration(milliseconds: 300);

/// Duration for the detail content fade animation (in/out)
const Duration kDetailFadeDuration = Duration(milliseconds: 300);

/// Minimum opacity during selection change crossfade (0.0 - 1.0)
/// Set to 0.3 to avoid "empty view" feeling, set to 0.0 for full fade
const double kCrossfadeMinOpacity = 0.0;

// ============================================================================

/// Callback type for building the list widget with optional selection support.
typedef ListWidgetBuilder = Widget Function(String? selectedId);

/// A generic wrapper that handles:
/// 1. Responsive layout (Split vs Stack)
/// 2. Animated split-view transitions on desktop
/// 3. Selection highlighting support
class MasterDetailScaffold extends StatelessWidget {
  final ListWidgetBuilder listWidgetBuilder;
  final String? placeholderText;
  final double sidebarWidthRatio;
  final String parameterName; // Generic parameter support

  /// Enable/disable OnePlus Canvas-style control bars
  final bool showControlBars;

  /// Height of the control bar at top of each pane
  final double controlBarHeight;

  /// Border radius for rounded corners on panes
  final double borderRadius;

  /// Title for master pane control bar
  final String? masterTitle;

  /// Title for detail pane control bar
  final String? detailTitle;

  const MasterDetailScaffold({
    required this.listWidgetBuilder,
    super.key,
    this.placeholderText,
    this.sidebarWidthRatio = 0.5,
    this.parameterName = 'id', // Default to 'id'
    this.showControlBars = true,
    this.controlBarHeight = 44.0,
    this.borderRadius = 16.0,
    this.masterTitle,
    this.detailTitle,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLarge = context.isLargerThanTablet;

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
              masterTitle: masterTitle,
              detailTitle: detailTitle,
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
  final String? masterTitle;
  final String? detailTitle;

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
    required this.masterTitle,
    required this.detailTitle,
  });

  @override
  State<_AnimatedSplitView> createState() => _AnimatedSplitViewState();
}

class _AnimatedSplitViewState extends State<_AnimatedSplitView>
    with TickerProviderStateMixin {
  late AnimationController _widthController; // Handles Master/Detail open/close
  late AnimationController _ratioController; // Handles transitions between split ratios
  late AnimationController _fadeController; // Handles crossfades between detail content
  
  late Animation<double> _ratioAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _widthAnimation; // Entrance/Exit animation

  Widget? _cachedDetailChild;
  bool _isTransitioning = false;

  // Current target split ratio (independent of open/close state)
  late double _targetSplitRatio;

  // Draggable width ratio
  // late double _currentWidthRatio; // Removed - using _targetSplitRatio instead

  // UI state for divider
  bool _isResizing = false;
  bool _isHovering = false;

  // OnePlus Canvas-style split view state
  SplitViewState _splitViewState = const SplitViewState();



  @override
  void initState() {
    super.initState();

    // Initialize the base ratio
    _targetSplitRatio = widget.sidebarWidthRatio;

    // 1. Width Controller (Open/Close)
    _widthController = AnimationController(
      duration: kSidebarAnimationDuration,
      vsync: this,
    );
    _widthAnimation = CurvedAnimation(
      parent: _widthController,
      curve: Curves.linear,
    );

    // 2. Ratio Controller (Transition between modes)
    _ratioController = AnimationController(
      duration: kSidebarAnimationDuration,
      vsync: this,
    );
    _ratioAnimation = Tween<double>(
      begin: _targetSplitRatio,
      end: _targetSplitRatio,
    ).animate(CurvedAnimation(
      parent: _ratioController,
      curve: Curves.linear,
    ));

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

    if (widget.hasSelection) {
      _widthController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_AnimatedSplitView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update animation if ratio changed externally
    if (widget.sidebarWidthRatio != oldWidget.sidebarWidthRatio) {
      setState(() {
        _targetSplitRatio = widget.sidebarWidthRatio;
        _ratioAnimation = AlwaysStoppedAnimation<double>(_targetSplitRatio);
      });
    }

    if (widget.hasSelection && !oldWidget.hasSelection) {
      // Reset to balanced mode and default ratio when opening a fresh detail pane
      _targetSplitRatio = widget.sidebarWidthRatio;
      _ratioAnimation = AlwaysStoppedAnimation<double>(_targetSplitRatio);
      _splitViewState = _splitViewState.copyWith(
        displayMode: PaneDisplayMode.balanced,
        customBalancedRatio: _targetSplitRatio,
      );

      _widthController.forward();
      _fadeController.value = 0.0;
      _fadeController.forward();
    } else if (!widget.hasSelection && oldWidget.hasSelection) {
      _widthController.reverse();
    }

    if (widget.selectedId != oldWidget.selectedId &&
        widget.hasSelection &&
        oldWidget.hasSelection) {
      _performCrossfade(oldWidget.detailChild);
    }
  }

  Future<void> _performCrossfade(Widget oldChild) async {
    _cachedDetailChild = oldChild;
    _isTransitioning = true;

    await _fadeController.animateTo(kCrossfadeMinOpacity);

    if (!mounted) return;

    setState(() {
      _isTransitioning = false;
      _cachedDetailChild = null;
    });

    _fadeController.forward();
  }

  void _handleDividerDrag(DragUpdateDetails details, double totalWidth) {
    if (_widthController.status != AnimationStatus.completed) {
      return;
    }

    // Reset to balanced mode when user starts dragging
    if (_splitViewState.displayMode != PaneDisplayMode.balanced) {
      setState(() {
        _splitViewState = _splitViewState.copyWith(
          displayMode: PaneDisplayMode.balanced,
        );
      });
    }

    const double dividerWidth = 32.0;
    final double availableWidth = totalWidth - dividerWidth;

    final double currentSidebarWidth = availableWidth * _targetSplitRatio;
    final double newSidebarWidth = currentSidebarWidth + details.delta.dx;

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

  // ============================================================================
  // OnePlus Canvas-style control actions
  // ============================================================================

  /// Expand a pane to take ~88% of screen (other shows slice)
  void _handleExpand(PaneType type) {
    if (type == PaneType.master) {
      _transitionToMode(PaneDisplayMode.masterExpanded);
    } else {
      _transitionToMode(PaneDisplayMode.detailExpanded);
    }
  }

  /// Maximize a pane - for master, this closes detail (like OnePlus closing other apps)
  void _handleMaximize(PaneType paneType) {
    if (paneType == PaneType.master) {
      // Maximizing master = close detail route (like OnePlus closing apps)
      _handleCloseDetail();
    } else {
      // Maximizing detail - just hide master visually
      _transitionToMode(PaneDisplayMode.detailMaximized);
    }
  }

  /// Close detail pane and return to master-only view
  void _handleCloseDetail() {
    // Use AutoRouter to remove the detail route (child) without affecting parent
    if (mounted) {
      context.router.removeLast();
    }
  }

  /// Expands a minimized pane (makes it 88% and other becomes slice)
  void _restorePaneToBalanced(PaneType paneType) {
    // When clicking on a slice, expand that pane (not balanced)
    final PaneDisplayMode newMode = paneType == PaneType.master
        ? PaneDisplayMode.masterExpanded
        : PaneDisplayMode.detailExpanded;
    _transitionToMode(newMode);
  }

  /// Reset to 50/50 balanced view
  void _handleSplit() {
    setState(() {
      _splitViewState = _splitViewState.copyWith(
        customBalancedRatio: 0.5,
      );
    });
    _transitionToMode(PaneDisplayMode.balanced, targetRatio: 0.5);
  }

  /// Transition to a new display mode with animation
  Future<void> _transitionToMode(PaneDisplayMode newMode, {double? targetRatio}) async {
    final double endRatio = targetRatio ?? _splitViewState.copyWith(displayMode: newMode).getMasterRatio();
    
    // If neither mode nor ratio is changing, nothing to do
    if (_splitViewState.displayMode == newMode && _targetSplitRatio == endRatio) return;

    setState(() {
      _isTransitioning = true;
      _cachedDetailChild = widget.detailChild;
      
      _splitViewState = _splitViewState.copyWith(
        displayMode: newMode,
        isTransitioning: true,
      );
    });

    // Animate the ratio change
    _ratioAnimation = Tween<double>(
      begin: _targetSplitRatio,
      end: endRatio,
    ).animate(
      CurvedAnimation(
        parent: _ratioController,
        curve: Curves.linear,
      ),
    );

    await _ratioController.forward(from: 0);

    if (mounted) {
      setState(() {
        _targetSplitRatio = endRatio;
        _isTransitioning = false;
        _cachedDetailChild = null;
        _splitViewState = _splitViewState.copyWith(isTransitioning: false);
      });
    }
  }

  @override
  void dispose() {
    _widthController.dispose();
    _ratioController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge(<Listenable>[
      _widthController,
      _ratioController,
      _fadeController,
    ]),
    builder: (BuildContext context, Widget? _) {
      final double totalWidth = widget.constraints.maxWidth;
      final bool showDetail = _widthController.value > 0.01;

      // Dynamic layout elements based on how much the detail pane is "open"
      // (0.0 = closed/full-screen master, 1.0 = fully split/balanced/expanded)
      final double layoutProgress = _widthAnimation.value;
      final double currentPadding = 8.0 * layoutProgress;
      final double currentBorderRadius = widget.borderRadius * layoutProgress;

      // Calculate the effective master ratio:
      // When closed (widthAnimation=0), ratio is 1.0 (Full Master)
      // When open (widthAnimation=1), ratio is the current split ratio
      final double effectiveMasterRatio = 
          1.0 - (1.0 - _ratioAnimation.value) * _widthAnimation.value;

      // If showing detail, subtract divider width (e.g. 32px)
      // otherwise sidebar takes full width (ratio=1.0)
      const double dividerWidth = 32.0;

      // Calculate available width for content
      final double availableWidth =
          totalWidth - (showDetail ? dividerWidth : 0);

      final double sidebarWidth = availableWidth * effectiveMasterRatio;
      final double detailWidth = availableWidth - sidebarWidth;

      // When a pane is maximized (fills 100%), it should not have padding or rounded corners
      final bool isMasterMaximized = !showDetail || _splitViewState.isPaneMaximized(PaneType.master);
      final bool isDetailMaximized = _splitViewState.isPaneMaximized(PaneType.detail);

      final Widget detailContent =
          _isTransitioning && _cachedDetailChild != null
          ? _cachedDetailChild!
          : widget.detailChild;

      // Build master widget directly to ensure state changes (like edits) are reflected
      final Widget masterContent = widget.listWidgetBuilder(widget.selectedId);

      return Container(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.grey[100]
            : Colors.grey[900],
        child: Row(
          children: <Widget>[
            // Master pane (list view)
            if (!isDetailMaximized)
              RepaintBoundary(
                child: Padding(
                  padding: EdgeInsets.all(isMasterMaximized ? 0 : currentPadding),
                  child: SizedBox(
                    width: isMasterMaximized ? sidebarWidth : sidebarWidth - (currentPadding * 2),
                    child: _buildPane(
                      paneType: PaneType.master,
                      content: masterContent,
                      currentWidth: isMasterMaximized ? sidebarWidth : sidebarWidth - (currentPadding * 2),
                      balancedWidth: (availableWidth * 0.5) - 16.0,
                      showDetail: showDetail,
                      borderRadius: isMasterMaximized ? 0 : currentBorderRadius,
                      isFloating: !isMasterMaximized,
                    ),
                  ),
                ),
              ),
          // Draggable divider (show in balanced and expanded modes, not maximized)
          if (showDetail &&
              (_splitViewState.displayMode == PaneDisplayMode.balanced ||
                  _splitViewState.displayMode ==
                      PaneDisplayMode.masterExpanded ||
                  _splitViewState.displayMode ==
                      PaneDisplayMode.detailExpanded)) ...<Widget>[
            MouseRegion(
              cursor: SystemMouseCursors.resizeColumn,
              onEnter: (_) => setState(() => _isHovering = true),
              onExit: (_) => setState(() => _isHovering = false),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: (_) =>
                    setState(() => _isResizing = true),
                onHorizontalDragEnd: (_) => setState(() => _isResizing = false),
                onHorizontalDragUpdate: (DragUpdateDetails details) {
                  _handleDividerDrag(details, totalWidth);
                },
                child: Container(
                  width: dividerWidth,
                  color: Colors.transparent, // Invisible but clickable
                  child: Center(
                    child: Container(
                      width: 2,
                      decoration: BoxDecoration(
                        color: (_isResizing || _isHovering)
                            ? Theme.of(context).primaryColor
                            : Colors.grey.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          // Detail pane (content view)
            if (showDetail && !isMasterMaximized)
              RepaintBoundary(
                child: Padding(
                  padding: EdgeInsets.all(isDetailMaximized ? 0 : currentPadding),
                  child: SizedBox(
                    width: isDetailMaximized 
                        ? detailWidth 
                        : (detailWidth > (currentPadding * 2) ? detailWidth - (currentPadding * 2) : 0),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: _buildPane(
                        paneType: PaneType.detail,
                        content: detailContent,
                        currentWidth: isDetailMaximized ? detailWidth : detailWidth - (currentPadding * 2),
                        balancedWidth: (availableWidth * 0.5) - 16.0,
                        showDetail: showDetail,
                        borderRadius: isDetailMaximized ? 0 : currentBorderRadius,
                        isFloating: !isDetailMaximized,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );

  /// Build a pane with control bar and rounded corners
  Widget _buildPane({
    required PaneType paneType,
    required Widget content,
    required double currentWidth,
    required double balancedWidth,
    required bool showDetail,
    required double borderRadius,
    required bool isFloating,
  }) {
    // A pane is in "slicing" mode if it's below 300px
    final bool isSlicing = currentWidth < 300;

    // Use selective rounding for slices to feel like they extend off-screen
    final BorderRadius effectiveBorderRadius = isSlicing
        ? (paneType == PaneType.master
            ? BorderRadius.horizontal(right: Radius.circular(borderRadius))
            : BorderRadius.horizontal(left: Radius.circular(borderRadius)))
        : BorderRadius.circular(borderRadius);

    final Widget paneContent = Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: effectiveBorderRadius,
        boxShadow: isFloating
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: effectiveBorderRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Control bar at top
            if (widget.showControlBars && showDetail)
              PaneControlBar(
                paneType: paneType,
                currentMode: _splitViewState.displayMode,
                title: paneType == PaneType.master
                    ? widget.masterTitle
                    : widget.detailTitle,
                borderRadius: borderRadius,
                onExpand: () => _handleExpand(paneType),
                onMaximize: paneType == PaneType.master 
                    ? () => _handleMaximize(paneType)
                    : null,
                onClose: paneType == PaneType.detail ? _handleCloseDetail : null,
                onSplit: _handleSplit,
              ),
            // Actual pane content
            Expanded(
              child: content,
            ),
          ],
        ),
      ),
    );

    if (isSlicing) {
      return GestureDetector(
        onTap: () => _restorePaneToBalanced(paneType),
        child: ClipRRect(
          borderRadius: effectiveBorderRadius,
          child: OverflowBox(
            minWidth: balancedWidth,
            maxWidth: balancedWidth,
            alignment: paneType == PaneType.master
                ? Alignment.centerRight // Master slice shows right edge (end)
                : Alignment.centerLeft, // Detail slice shows left edge (start)
            child: Container(
              width: balancedWidth,
              decoration: BoxDecoration(
                // Optional: Subtle gradient fade on clipped edge
                gradient: LinearGradient(
                  begin: paneType == PaneType.master
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  end: paneType == PaneType.master
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  colors: <Color>[
                    Colors.transparent,
                    Colors.black.withOpacity(0.05),
                  ],
                  stops: const <double>[0.85, 1.0],
                ),
              ),
              child: IgnorePointer(
                ignoring: true, // Freeze all interactions except tap
                child: paneContent,
              ),
            ),
          ),
        ),
      );
    }

    return paneContent;
  }
}
