import 'package:flutter/material.dart';

/// A widget that animates its child with a fade and slide effect.
/// Used for staggered animations in onboarding screens.
class StaggeredAnimationItem extends StatefulWidget {
  const StaggeredAnimationItem({
    required this.child,
    required this.delay,
    this.fadeDuration = const Duration(milliseconds: 400),
    this.slideDuration = const Duration(milliseconds: 300),
    this.slideOffset = const Offset(0, .30),
    this.startAnimation = true,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration fadeDuration;
  final Duration slideDuration;
  final Offset slideOffset;
  final bool startAnimation;

  @override
  State<StaggeredAnimationItem> createState() => _StaggeredAnimationItemState();
}

class _StaggeredAnimationItemState extends State<StaggeredAnimationItem>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: widget.slideDuration,
    );
    _slideController = AnimationController(
      vsync: this,
      duration: widget.slideDuration,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.fastOutSlowIn),
    );

    _slideAnimation = Tween<Offset>(begin: widget.slideOffset, end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _slideController,
            curve: Curves.fastOutSlowIn,
          ),
        );

    // Start animation after delay (only if requested)
    if (widget.startAnimation) {
      _scheduleStart();
    }
  }

  void _scheduleStart() {
    Future<void>.delayed(widget.fadeDuration - widget.delay, () {
      if (mounted) {
        _fadeController.forward();
      }
    });

    Future<void>.delayed(widget.slideDuration - widget.delay, () {
      if (mounted) {
        _slideController.forward();
      }
    });
  }

  @override
  void didUpdateWidget(covariant StaggeredAnimationItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If startAnimation transitioned from false->true, (re)start the
    // animation sequence. Reset controllers so animation plays from
    // the beginning.
    if (!oldWidget.startAnimation && widget.startAnimation) {
      _fadeController.reset();
      _slideController.reset();
      _scheduleStart();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _fadeAnimation,
    child: SlideTransition(position: _slideAnimation, child: widget.child),
  );
}
