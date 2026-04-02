import 'package:animated_toggle_switch/animated_toggle_switch.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/themes/v2/app_colors.dart';

/// A compact, customizable two-state switch with smooth animations and
/// built-in loading state. Intended as a lightweight replacement for
/// `AnimatedToggleSwitch` where a simpler, app-styled toggle is sufficient.
class AnimatedSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool loading;
  final double height;
  final double indicatorSize;
  final BorderRadius? borderRadius;
  final Color activeColor;
  final Color inactiveColor;
  final Duration duration;
  final double elevation;
  final EdgeInsetsGeometry padding;
  final List<BoxShadow>? boxShadow;

  const AnimatedSwitch({
    required this.value,
    required this.onChanged,
    super.key,
    this.loading = false,
    this.height = 32.0,
    this.indicatorSize = 32.0,
    this.borderRadius,
    this.activeColor = kPrimaryColor,
    this.inactiveColor = kDarkWhiteColor400,
    this.duration = kAnimationDuration,
    this.elevation = 0.0,
    this.padding = const EdgeInsets.all(4.0),
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius resolvedRadius =
        borderRadius ?? BorderRadius.circular(32.0);
    final AppColors appColors = context.appColors;

    final List<BoxShadow> resolvedBoxShadow =
        boxShadow ??
        <BoxShadow>[
          BoxShadow(
            color: value
                ? activeColor.withOpacity(0.3)
                : inactiveColor.withOpacity(0.2),
            spreadRadius: 0,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ];

    return AnimatedToggleSwitch<bool>.dual(
      current: value,
      first: false,
      second: true,
      height: height,
      borderWidth: 0,
      spacing: -10,
      indicatorSize: Size(indicatorSize, indicatorSize),
      style: ToggleStyle(
        borderColor: Colors.transparent,
        backgroundColor: value ? kPrimaryColor : inactiveColor.withOpacity(0.2),
        borderRadius: resolvedRadius,
        boxShadow: resolvedBoxShadow,
      ),
      styleBuilder: (bool v) => ToggleStyle(
        indicatorColor: v ? kPrimaryColor : inactiveColor,
        backgroundColor: v ? kPrimaryColor : inactiveColor,
      ),
      iconBuilder: (bool v) => Container(
        width: indicatorSize - 8,
        height: indicatorSize - 8,
        decoration: BoxDecoration(
          color: appColors.surface,
          shape: BoxShape.circle,
        ),
      ),
      textBuilder: (bool v) => const SizedBox.shrink(),
      loading: loading,
      loadingIconBuilder:
          (BuildContext ctx, DetailedGlobalToggleProperties<bool> global) =>
              Padding(
                padding: const EdgeInsets.all(6),
                child: SizedBox(
                  width: indicatorSize * 0.6,
                  height: indicatorSize * 0.6,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.0,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      appColors.onSurface,
                    ),
                  ),
                ),
              ),
      onChanged: onChanged,
    );
  }
}
