import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class SmoothHeroShuttle extends StatelessWidget {
  final Animation<double> animation;
  final HeroFlightDirection flightDirection;
  final BuildContext fromHeroContext;
  final BuildContext toHeroContext;

  const SmoothHeroShuttle({
    required this.animation,
    required this.flightDirection,
    required this.fromHeroContext,
    required this.toHeroContext,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle textStyle = DefaultTextStyle.of(toHeroContext).style;
    final CurvedAnimation curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.fastOutSlowIn,
    );

    return DefaultTextStyle(
      style: textStyle,
      child: AnimatedBuilder(
        animation: curvedAnimation,
        builder: (BuildContext context, _) {
          // Calculate interpolated border radius
          final BorderRadius borderRadius = BorderRadius.circular(
            kRadius * curvedAnimation.value,
          );

          // Calculate opacity for smooth transition
          final double fromOpacity = flightDirection == HeroFlightDirection.push
              ? 1.0 - curvedAnimation.value
              : curvedAnimation.value;

          final double toOpacity = flightDirection == HeroFlightDirection.push
              ? curvedAnimation.value
              : 1.0 - curvedAnimation.value;

          // Use AnimatedSwitcher for smooth widget transitions
          return RepaintBoundary(
            child: ClipRRect(
              borderRadius: borderRadius,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  // From widget
                  AnimatedOpacity(
                    opacity: fromOpacity.clamp(0.0, 1.0),
                    duration: const Duration(milliseconds: 100),
                    curve: Curves.easeInOut,
                    child: _PerformanceOptimizedChild(
                      child: fromHeroContext.widget,
                    ),
                  ),

                  // To widget
                  AnimatedOpacity(
                    opacity: toOpacity.clamp(0.0, 1.0),
                    duration: const Duration(milliseconds: 100),
                    curve: Curves.easeInOut,
                    child: _PerformanceOptimizedChild(
                      child: toHeroContext.widget,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PerformanceOptimizedChild extends StatelessWidget {
  final Widget child;

  const _PerformanceOptimizedChild({required this.child});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Offstage(
      offstage: false,
      child: TickerMode(
        enabled: false,
        child: ExcludeSemantics(child: IgnorePointer(child: child)),
      ),
    ),
  );
}
