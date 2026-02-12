import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class HomeSectionHeader extends StatelessWidget {
  final String title;
  final String? description;
  final String? actionText;
  final VoidCallback? onAction;
  final List<Widget>? children;

  const HomeSectionHeader({
    required this.title,
    this.description,
    this.actionText,
    this.onAction,
    this.children,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    return Row(
      spacing: 8,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        // Left: title and optional description stacked
        Column(
          spacing: 4,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              title,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.normal,
                color: colors.onSurface,
              ),
            ),
            if (description != null)
              Text(
                description!,
                style: textTheme.bodyLarge?.copyWith(
                  color: kDarkWhiteColor500,
                ),
              ),
          ],
        ),

        // Right: optional action and additional children
        if (actionText != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionText!,
              style: TextStyle(fontSize: 16, color: colors.surfaceBright),
            ),
          ),
        if (children != null)
          Row(mainAxisSize: MainAxisSize.min, children: children!),
      ],
    );
  }
}
