import 'package:flutter/material.dart';

class WaveBackground extends StatelessWidget {
  final Widget child;
  final Color color;
  final BoxShape? shape;
  final double? width;
  final double? height;
  final double? spread;
  final EdgeInsets? margin;

  const WaveBackground({
    super.key,
    required this.child,
    required this.color,
    this.shape,
    this.width,
    this.height,
    this.margin,
    this.spread,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: margin ?? const EdgeInsets.symmetric(horizontal: 16),
        width: width,
        height: height,
        decoration: BoxDecoration(
          shape: shape ?? BoxShape.circle,
          color: Colors.transparent,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: color,
              blurRadius: 1,
              spreadRadius: spread ?? 4,
              offset: const Offset(0, 0), // Shadow position
            ),
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 1,
              spreadRadius: spread != null ? (spread! * 2) : 8,
              offset: const Offset(0, 0), // Shadow position
            ),
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 1,
              spreadRadius: spread != null ? (spread! * 4) : 16,
              offset: const Offset(0, 0), // Shadow position
            ),
          ],
        ),
        child: child,
      );
}
