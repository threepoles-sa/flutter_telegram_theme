import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class Tag extends StatelessWidget {
  final Color titleColor;
  final Color backgroundColor;
  final String title;
  final Widget? leading;
  final EdgeInsets? margin;
  final EdgeInsets? padding;
  final TextStyle? textStyle;

  const Tag({
    super.key,
    required this.title,
    this.titleColor = kPrimaryColor,
    this.backgroundColor = kPrimaryColorBrighter,
    this.margin,
    this.leading,
    this.padding,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme appTextTheme = context.appTheme.textTheme;

    return Container(
      padding: padding ?? const EdgeInsets.all(6),
      margin: margin ?? const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(40),
      ),
      constraints: const BoxConstraints(minWidth: 70, maxHeight: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (leading != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Center(child: leading!),
            ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: textStyle ??
                    appTextTheme.bodySmall?.copyWith(
                      color: titleColor,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
