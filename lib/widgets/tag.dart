import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class Tag extends StatelessWidget {
  final Color titleColor;
  final Color backgroundColor;
  final String title;
  final EdgeInsets? margin;

  const Tag({
    super.key,
    required this.title,
    this.titleColor = kPrimaryColor,
    this.backgroundColor = kPrimaryColorBrighter,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(6),
        margin: margin ?? const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(40),
        ),
        constraints: const BoxConstraints(minWidth: 70),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            style: TextStyle(
                color: titleColor, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ));
  }
}
