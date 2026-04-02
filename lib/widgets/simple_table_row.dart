import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

class SimpleTableRow extends StatelessWidget {
  final String? title;

  /// The title widget to be displayed if [title] is null.
  final Widget? titleWidget;

  final String? value;

  /// The value widget to be displayed if [value] is null.
  final Widget? valueWidget;

  final bool isDark;

  /// Wrap the row with [Expanded] widget.
  final bool expanded;

  const SimpleTableRow({
    this.title,
    this.value,
    this.titleWidget,
    this.valueWidget,
    super.key,
    this.isDark = false,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      color: isDark ? context.appColors.surfaceContainerHigh : context.appColors.surface,
      child: DefaultTextStyle(
        style: textTheme.titleMedium?.copyWith(
              color: context.appColors.onSurfaceSecondary,
              fontWeight: FontWeight.w400,
            ) ??
            TextStyle(
              color: context.appColors.onSurfaceSecondary,
              fontWeight: FontWeight.w400,
              fontSize: 16,
            ),
        child: Row(
          spacing: 12,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: expanded
              ? <Widget>[
                  Expanded(
                    child: titleWidget ??
                        Text(
                          title ?? '',
                          softWrap: true,
                        ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: valueWidget ??
                          Text(
                            value ?? '',
                            softWrap: true,
                          ),
                    ),
                  ),
                ]
              : <Widget>[
                  titleWidget ??
                      Text(
                        title ?? '',
                      ),
                  valueWidget ??
                      Text(
                        value ?? '',
                      ),
                ],
        ),
      ),
    );
  }
}
