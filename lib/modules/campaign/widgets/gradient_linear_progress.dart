import 'package:flutter/material.dart';

/// A linear progress bar with a customizable gradient fill.
class GradientLinearProgress extends StatelessWidget {
  final double progress; // 0.0 → 1.0
  final double height;
  final double borderRadius;
  final List<Color> colors;
  final List<double>? stops;
  final Color trackColor;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;

  const GradientLinearProgress({
    required this.progress,
    super.key,
    this.height = 10,
    this.borderRadius = 100,
    this.colors = const <Color>[
      Color(0xFF67B8AC),
      Color(0xFF4A857C),
      Color(0xFF2E524D),
    ],
    this.stops,
    this.trackColor = const Color(0xFFE8F5F3),
    this.begin = Alignment.centerLeft,
    this.end = Alignment.centerRight,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double totalWidth = constraints.maxWidth;
      final double fillWidth = totalWidth * progress.clamp(0.0, 1.0);

      return Container(
        height: height,
        width: totalWidth,
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            width: fillWidth,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: LinearGradient(
                colors: colors,
                stops: stops,
                begin: begin,
                end: end,
              ),
            ),
          ),
        ),
      );
    },
  );
}
