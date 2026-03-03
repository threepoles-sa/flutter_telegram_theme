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
  final String? labelText;
  final TextStyle? labelStyle;
  final Widget? child;

  const GradientLinearProgress({
    required this.progress,
    Key? key,
    this.height = 48,
    this.borderRadius = 100,
    this.colors = const [Color(0xFF67B8AC), Color(0xFF67B8AC)],
    this.stops,
    this.trackColor = Colors.transparent,
    this.borderWidth = 2,
    this.borderColor = kTealColor,
    this.labelText,
    this.labelStyle,
    this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final totalWidth = constraints.maxWidth;
      final availableWidth = totalWidth - borderWidth * 2;
      final fillWidth = availableWidth * progress.clamp(0.0, 1.0);

      return Container(
        height: height,
        width: totalWidth,
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        child: Stack(
          children: [
            // Fill bar (inset by border + 1px left margin for SVG accuracy)
            Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeInOut,
                width: fillWidth,
                height: height - borderWidth * 2,
                margin: EdgeInsets.all(borderWidth + 1),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    math.max(borderRadius - borderWidth, 0),
                  ),
                  gradient: LinearGradient(
                    colors: colors,
                    stops: stops,
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                  ),
                ),
              ),
            ),

            // Text centered on the fill bar rather than the full track.
            if (labelText != null || child != null)
              // use a Positioned widget sized to the width of the filled portion
              // (the same width used by the AnimatedContainer above) and then
              // center the content within that box.  This keeps the label locked
              // inside the gradient instead of floating over the empty track.
              Positioned(
                left: borderWidth + 1, // match margin used for fill
                width: fillWidth,
                top: 0,
                bottom: 0,
                child: Center(
                  child: IntrinsicWidth(
                    child: DefaultTextStyle(
                      style:
                          labelStyle ??
                          const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                      child: child ?? Text(labelText!),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
