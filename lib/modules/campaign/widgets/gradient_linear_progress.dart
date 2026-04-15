import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:salon_template/themes/v2/app_colors.dart';

class GradientLinearProgress extends StatelessWidget {
  final double progress; // 0.0 → 1.0
  final double height;
  final double borderRadius;
  final List<Color>? colors;
  final List<double>? stops;
  final Color? trackColor;
  final double borderWidth;
  final Color? borderColor;
  const GradientLinearProgress({
    required this.progress,
    super.key,
    this.height = 18,
    this.borderRadius = 100,
    this.colors,
    this.stops,
    this.trackColor,
    this.borderWidth = 2,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final AppColors appColors = Theme.of(context).extension<AppColors>()!;
    final List<Color> resolvedColors =
        colors ?? <Color>[appColors.tertiary, appColors.tertiary];
    final Color resolvedTrackColor = trackColor ?? Colors.transparent;
    final Color resolvedBorderColor = borderColor ?? appColors.tertiary;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: resolvedTrackColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: resolvedBorderColor, width: borderWidth),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          math.max(borderRadius - borderWidth, 0),
        ),
        child: LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          backgroundColor: Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius),
          valueColor: AlwaysStoppedAnimation(resolvedColors.first),
        ),
      ),
    );
  }
}
