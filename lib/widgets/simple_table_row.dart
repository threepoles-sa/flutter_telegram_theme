import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class SimpleTableRow extends StatelessWidget {
  final String? title;

  /// The title widget to be displayed if [title] is null.
  final Widget? titleWidget;

  final String? value;

  /// The value widget to be displayed if [value] is null.
  final Widget? valueWidget;

  final bool isDark;

  const SimpleTableRow({
    this.title,
    this.value,
    this.titleWidget,
    this.valueWidget,
    super.key,
    this.isDark = false,
  })  : assert(
          (title != null || titleWidget != null) ,
          'title or titleWidget must be provided',
        ),
        assert(
          (value != null || valueWidget != null) ,
          'value or valueWidget must be provided',
        );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      color: isDark ? kWhiteColor100 : kWhiteColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          titleWidget ??
              Text(
                title ?? '',
                style: textTheme.titleMedium?.copyWith(
                  color: kDarkWhiteColor500,
                  fontWeight: FontWeight.w400,
                ),
              ),
          valueWidget ??
              Text(
                value ?? '',
                style: textTheme.titleMedium?.copyWith(
                  color: kDarkWhiteColor500,
                  fontWeight: FontWeight.w400,
                ),
              ),
        ],
      ),
    );
  }
}
