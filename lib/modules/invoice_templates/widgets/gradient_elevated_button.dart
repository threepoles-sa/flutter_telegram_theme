import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

/// A button with a gradient background that supports ink splash and elevation.
///
/// Usage:
/// ```dart
/// GradientElevatedButton(
///   onPressed: () {},
///   child: const Text('Continue'),
/// );
/// ```
class GradientElevatedButton extends StatelessWidget {
  const GradientElevatedButton({
    required this.onPressed,
    required this.child,
    super.key,
    this.gradient = kAIButtonGradient,
    this.borderRadius = kDefaultRadius,
    this.padding = const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    this.elevation = 0,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Gradient gradient;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double elevation;

  @override
  Widget build(BuildContext context) => Ink(
    decoration: BoxDecoration(gradient: gradient, borderRadius: borderRadius),
    child: InkWell(
      borderRadius: borderRadius,
      onTap: onPressed,
      child: Padding(
        padding: padding,
        child: DefaultTextStyle(
          style:
              context.appTheme.elevatedButtonTheme.style?.textStyle?.resolve({
                WidgetState.focused,
              })?.copyWith(
                color: kWhiteColor,
              ) ??
              const TextStyle(color: Colors.white),
          child: Center(child: child),
        ),
      ),
    ),
  );
}
