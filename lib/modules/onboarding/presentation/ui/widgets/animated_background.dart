import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/onboarding_view.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/gradient_background.dart';

class AnimatedBackground extends StatefulWidget {
  final bool isExpanded;
  final Offset? revealCenter;
  final VoidCallback? onExpandedComplete;
  final VoidCallback? onCollapsedComplete;
  final int shakeToken;
  final Rect? revealRect;
  final double? revealBorderRadius;
  final bool fullyCollapsed;
  final bool fadeToWhite;

  const AnimatedBackground({
    required this.isExpanded,
    super.key,
    this.revealCenter,
    this.onExpandedComplete,
    this.onCollapsedComplete,
    this.shakeToken = 0,
    this.revealRect,
    this.revealBorderRadius,
    this.fullyCollapsed = false,
    this.fadeToWhite = false,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: kOnboardingTransitionDuration,
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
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
    final Size screenSize = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        if (_animation.value == 0) {
          return Container(color: Colors.white);
        }

        // Fully collapsed mode - always use clipper to animate collapse to point
        if (widget.fullyCollapsed) {
          return Stack(
            children: <Widget>[
              Container(color: Colors.white),
              ClipPath(
                clipper: _RRectInflateClipper(
                  baseRect:
                      widget.revealRect ??
                      Rect.fromLTWH(0, 0, screenSize.width, screenSize.height),
                  baseRadius: widget.revealBorderRadius ?? 0,
                  progress: _animation.value,
                  screenSize: screenSize,
                  fullyCollapsed: true,
                ),
                child: GradientBackground(shakeToken: widget.shakeToken),
              ),
            ],
          );
        }

        // Rounded-rect reveal animation (expanding from button to full screen)
        if (widget.revealRect != null && _animation.value < 1.0) {
          return Stack(
            children: <Widget>[
              Container(color: Colors.white),
              ClipPath(
                clipper: _RRectInflateClipper(
                  baseRect: widget.revealRect!,
                  baseRadius: widget.revealBorderRadius ?? 16.0,
                  progress: _animation.value,
                  screenSize: screenSize,
                  fullyCollapsed: false,
                ),
                child: GradientBackground(shakeToken: widget.shakeToken),
              ),
            ],
          );
        }

        // Default: show gradient background with optional white fade overlay
        return Stack(
          children: <Widget>[
            GradientBackground(shakeToken: widget.shakeToken),
            AnimatedOpacity(
              opacity: widget.fadeToWhite ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 500),
              child: Container(color: Colors.white),
            ),
          ],
        );
      },
    );
  }
}

/// Custom clipper for rounded rectangle reveal animation
/// Inflates from a base rectangle (e.g., button) to fill the entire screen
class _RRectInflateClipper extends CustomClipper<Path> {
  final Rect baseRect;
  final double baseRadius;
  final double progress;
  final Size screenSize;
  final bool fullyCollapsed;

  _RRectInflateClipper({
    required this.baseRect,
    required this.baseRadius,
    required this.progress,
    required this.screenSize,
    this.fullyCollapsed = false,
  });

  @override
  Path getClip(Size size) {
    // When fully collapsed, shrink from full screen to a point at screen center
    if (fullyCollapsed) {
      final Offset screenCenter = Offset(
        screenSize.width / 2,
        screenSize.height / 2,
      );
      // At progress 1, full screen; at progress 0, tiny point at center
      if (progress == 1.0) {
        // Full screen
        return Path()
          ..addRect(Rect.fromLTWH(0, 0, screenSize.width, screenSize.height));
      }

      // Calculate the maximum dimension needed to cover the screen from center
      final double maxDimension = math.sqrt(
        screenSize.width * screenSize.width +
            screenSize.height * screenSize.height,
      );

      // Shrink from full screen to a tiny point
      final double minSize = 0.1;
      final double currentSize = minSize + (maxDimension * progress);

      final Rect currentRect = Rect.fromCenter(
        center: screenCenter,
        width: currentSize,
        height: currentSize,
      );
      final double currentRadius = currentSize / 2;

      final Path path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(currentRect, Radius.circular(currentRadius)),
        );
      return path;
    }

    // Normal behavior: inflate from base rect to fill screen
    // Calculate how much we need to inflate the base rect to cover the screen
    final double leftInflate = baseRect.left;
    final double rightInflate = screenSize.width - baseRect.right;
    final double topInflate = baseRect.top;
    final double bottomInflate = screenSize.height - baseRect.bottom;
    final double maxInflate =
        math.max(
          math.max(leftInflate, rightInflate),
          math.max(topInflate, bottomInflate),
        ) *
        1.1;

    final double currentInflate = maxInflate * progress;
    final Rect currentRect = baseRect.inflate(currentInflate);

    // Scale corner radius proportionally so shape stays visually consistent
    final double scale = currentRect.width / baseRect.width;
    final double currentRadius = baseRadius * scale;

    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(currentRect, Radius.circular(currentRadius)),
      );
    return path;
  }

  @override
  bool shouldReclip(_RRectInflateClipper oldClipper) =>
      oldClipper.baseRect != baseRect ||
      oldClipper.baseRadius != baseRadius ||
      oldClipper.progress != progress ||
      oldClipper.screenSize != screenSize ||
      oldClipper.fullyCollapsed != fullyCollapsed;
}
