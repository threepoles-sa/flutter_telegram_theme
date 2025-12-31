import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';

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
  final String title;
  final double sidebarWidthRatio;

  const MasterDetailScaffold({
    required this.listWidgetBuilder,
    super.key,
    this.placeholderText,
    this.title = 'List',
    this.sidebarWidthRatio = 0.5,
  });

  @override
  Widget build(BuildContext context) {
    final bool isLarge = context.isLargerThanTablet;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) => Scaffold(
        body: AutoRouter(
          builder: (BuildContext context, Widget child) {
            final RouteData currentRoute = context.router.current;
            final String? selectedId = currentRoute.pathParams.optString('id');
            final bool hasSelection =
                selectedId != null && selectedId.isNotEmpty;

            if (!isLarge) {
              return child;
            }

            return _AnimatedSplitView(
              constraints: constraints,
              sidebarWidthRatio: sidebarWidthRatio,
              title: title,
              listWidgetBuilder: listWidgetBuilder,
              hasSelection: hasSelection,
              selectedId: selectedId,
              detailChild: child,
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
  final String title;
  final ListWidgetBuilder listWidgetBuilder;
  final bool hasSelection;
  final String? selectedId;
  final Widget detailChild;

  const _AnimatedSplitView({
    required this.constraints,
    required this.sidebarWidthRatio,
    required this.title,
    required this.listWidgetBuilder,
    required this.hasSelection,
    required this.selectedId,
    required this.detailChild,
  });

  @override
  State<_AnimatedSplitView> createState() => _AnimatedSplitViewState();
}

class _AnimatedSplitViewState extends State<_AnimatedSplitView>
    with TickerProviderStateMixin {
  late AnimationController _widthController;
  late AnimationController _fadeController;
  late Animation<double> _widthRatioAnimation;
  late Animation<double> _fadeAnimation;

  Widget? _cachedDetailChild;
  bool _isTransitioning = false;

  @override
  void initState() {
    super.initState();

    _widthController = AnimationController(
      duration: kSidebarAnimationDuration,
      vsync: this,
    );
    _widthRatioAnimation =
        Tween<double>(begin: 1.0, end: widget.sidebarWidthRatio).animate(
          CurvedAnimation(parent: _widthController, curve: Curves.easeInOut),
        );

    _fadeController = AnimationController(
      duration: kDetailFadeDuration,
      vsync: this,
      value: 1.0,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    if (widget.hasSelection) {
      _widthController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_AnimatedSplitView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.hasSelection && !oldWidget.hasSelection) {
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

  @override
  void dispose() {
    _widthController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge(<Listenable>[
      _widthController,
      _fadeController,
    ]),
    builder: (BuildContext context, Widget? _) {
      final double sidebarWidth =
          widget.constraints.maxWidth * _widthRatioAnimation.value;
      final double detailWidth = widget.constraints.maxWidth - sidebarWidth - 1;
      final bool showDetail = _widthController.value > 0.01;

      final Widget detailContent =
          _isTransitioning && _cachedDetailChild != null
          ? _cachedDetailChild!
          : widget.detailChild;

      return Row(
        children: <Widget>[
          SizedBox(
            width: sidebarWidth,
            child: Scaffold(
              appBar: AppBar(
                title: Text(widget.title),
                elevation: 0,
                automaticallyImplyLeading: false,
              ),
              body: widget.listWidgetBuilder(widget.selectedId),
            ),
          ),
          if (showDetail) ...<Widget>[
            const VerticalDivider(width: 1, thickness: 1),
            SizedBox(
              width: detailWidth > 0 ? detailWidth : 0,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: detailContent,
              ),
            ),
          ],
        ],
      );
    },
  );
}
