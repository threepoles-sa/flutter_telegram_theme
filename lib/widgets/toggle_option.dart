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

  const ToggleOption({
    required this.title,
    this.isSelected = false,
    super.key,
    this.activeColor = kPrimaryColor,
    this.inactiveColor = kWhiteColor,
    this.minWidth,
    this.enableBorder = false,
    this.borderRadius,
    this.activeTextColor = kWhiteColor,
    this.inactiveTextColor = kDarkWhiteColor500,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        constraints: BoxConstraints(minWidth: minWidth ?? 0, minHeight: 20),
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        duration: kThemeAnimationDuration,
        decoration: BoxDecoration(
          color: isSelected ? activeColor : inactiveColor,
          borderRadius: borderRadius,
          border: enableBorder
              ? Border.all(color: isSelected ? kPrimaryColor : kLightGrayColor)
              : null,
        ),
        child: Center(
          child: Text(
            title,
            softWrap: true,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSelected ? activeTextColor : inactiveTextColor,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
}
