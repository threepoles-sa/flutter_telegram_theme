import 'package:flutter/material.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/onboarding_view.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/gradient_background.dart';

/// Simplified animated background that fades to/from white
class AnimatedBackground extends StatefulWidget {
  final bool isExpanded;
  final VoidCallback? onExpandedComplete;
  final VoidCallback? onCollapsedComplete;
  final int shakeToken;
  final bool fadeToWhite;

  const AnimatedBackground({
    required this.isExpanded,
    super.key,
    this.onExpandedComplete,
    this.onCollapsedComplete,
    this.shakeToken = 0,
    this.fadeToWhite = false,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;


  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: kOnboardingTransitionDuration,
      vsync: this,
    );
    
    // Start fully expanded when requested to avoid initial white flash
    // for screens that use the onboarding background as a static theme
    if (widget.isExpanded) {
      _controller.value = 1.0;
    }

    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        widget.onExpandedComplete?.call();
      } else if (status == AnimationStatus.dismissed) {
        widget.onCollapsedComplete?.call();
      }
    });
  }

  @override
  void didUpdateWidget(AnimatedBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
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

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        GradientBackground(shakeToken: widget.shakeToken),
        AnimatedContainer(
          duration: kOnboardingTransitionDuration,
          curve: Curves.easeInOut,
          color: widget.fadeToWhite ? Colors.white : Colors.white.withOpacity(0.0),
        ),
      ],
    );
  }
}
