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

  /// Optional icon to show to the left of the title.
  final IconData? icon;

  /// Size of the icon, defaults to 18.
  final double iconSize;

  const ToggleOption({
    required this.title,
    this.isSelected = false,
    super.key,
    this.activeColor = kPrimaryColor,
    this.inactiveColor = kWhiteColor,
    this.minWidth,
    this.enableBorder = false,
    this.borderRadius,
    this.activeTextColor = kBlackColor,
    this.inactiveTextColor = kDarkWhiteColor500,
    this.icon,
    this.iconSize = 18.0,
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
      child: icon != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: iconSize,
                  color: isSelected ? activeTextColor : inactiveTextColor,
                ),
                const SizedBox(width: 4),
                Text(
                  title,
                  softWrap: true,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? activeTextColor : inactiveTextColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          : Text(
              title,
              softWrap: true,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? activeTextColor : inactiveTextColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
    ),
  );
}
