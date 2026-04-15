import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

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
              style: context.appTextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.normal,
                color: context.appColors.onSurface,
              ),
            ),
            if (description != null)
              Text(
                description!,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.appColors.onSurfaceSecondary,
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
                style: context.appTextStyles.titleMedium.copyWith(
                  color: context.appColors.secondary,
                ),

            ),
          ),
        if (children != null)
          Row(mainAxisSize: MainAxisSize.min, children: children!),
      ],
    );
  }
}
