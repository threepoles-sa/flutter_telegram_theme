import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';

class ToggleOption extends StatelessWidget {
  final String title;
  final bool isSelected;
  final double? minWidth;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final bool enableBorder;
  final BorderRadius? borderRadius;
  final EdgeInsets margin;

  const ToggleOption({
    required this.title,
    this.isSelected = false,
    super.key,
    this.activeColor = kPrimaryColor,
    this.inactiveColor = kLightGrayColor,
    this.minWidth,
    this.enableBorder = false,
    this.borderRadius,
    this.margin = const EdgeInsets.symmetric(
      horizontal: 8.0,
    ),
    this.activeTextColor = kBlackColor,
    this.inactiveTextColor = kBlackColor,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        constraints: BoxConstraints(minWidth: minWidth ?? 0, minHeight: 20),
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        duration: kThemeAnimationDuration,
        margin: margin,
        decoration: BoxDecoration(
          color: isSelected ? activeColor : inactiveColor,
          borderRadius:
              borderRadius ?? const BorderRadius.all(Radius.circular(10)),
          border: enableBorder
              ? Border.all(color: isSelected ? kPrimaryColor : kLightGrayColor)
              : null,
        ),
        child: Center(
          child: Text(
            title,
            textAlign: TextAlign.center,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
            ),
            style: TextStyle(
              color: isSelected ? activeTextColor : inactiveTextColor,
              fontSize: 14,
            ),
          ),
        ),
      );
}
