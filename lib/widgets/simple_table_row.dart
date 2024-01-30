import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class SimpleTableRow extends StatelessWidget {
  final String title;
  final String value;
  final bool isDark;

  const SimpleTableRow({
    required this.title,
    required this.value,
    super.key,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      color: isDark ? kWhiteColor100 : kWhiteColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: kDarkWhiteColor500,
              fontWeight: FontWeight.w400,
            ),
          ),
          Text(
            value,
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
