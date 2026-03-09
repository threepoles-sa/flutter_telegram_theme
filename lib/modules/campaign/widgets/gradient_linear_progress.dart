import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class GradientLinearProgress extends StatelessWidget {
  final double progress; // 0.0 → 1.0
  final double height;
  final double borderRadius;
  final List<Color> colors;
  final List<double>? stops;
  final Color trackColor;
  final double borderWidth;
  final Color borderColor;
  const GradientLinearProgress({
    required this.progress,
    super.key,
    this.height = 18,
    this.borderRadius = 100,
    this.colors = const <Color>[Color(0xFF67B8AC), Color(0xFF67B8AC)],
    this.stops,
    this.trackColor = Colors.transparent,
    this.borderWidth = 2,
    this.borderColor = kTealColor,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: trackColor,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: borderWidth),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(
        math.max(borderRadius - borderWidth, 0),
      ),
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        backgroundColor: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        valueColor: AlwaysStoppedAnimation(colors.first),
      ),
    ),
  );
}
