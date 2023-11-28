import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';

class ToggleOption extends StatelessWidget {
  final String option;
  final bool selected;
  final double? minWidth;
  final Color? color;
  final bool enableBorder;
  final BorderRadius? borderRadius;

  const ToggleOption({
    super.key,
    required this.option,
    required this.selected,
    this.color,
    this.minWidth,
    this.enableBorder = false,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) => Container(
        constraints: BoxConstraints(minWidth: minWidth ?? 0, minHeight: 45),
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        decoration: BoxDecoration(
          color: color ?? (selected ? kPrimaryColor : Colors.white),
          borderRadius:
              borderRadius ?? const BorderRadius.all(Radius.circular(10)),
          border: enableBorder
              ? Border.all(color: selected ? kPrimaryColor : kLightGrayColor)
              : null,
        ),
        child: Center(
          child: Text(
            option,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : kBlackColor,
              fontSize: 14,
            ),
          ),
        ),
      );
}
