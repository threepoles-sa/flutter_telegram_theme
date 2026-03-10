import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';

export 'summary_stats_card.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final String? description;
  final Color? backgroundColor;
  final BoxConstraints? boxConstraint;
  final Widget? icon;

  /// Padding of the container, and also space between the title and description.
  final double spacing;

  const SummaryCard({
    required this.title,
    super.key,
    this.description,
    this.backgroundColor,
    this.boxConstraint,
    this.spacing = 22,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    final bool isIconExist = icon != null;
    final bool isDescriptionExist = description != null;

    return Container(
      padding: EdgeInsets.all(spacing),
      constraints: boxConstraint,
      decoration: BoxDecoration(
        color: backgroundColor ?? context.appColors.primary,
        borderRadius: kDefaultRadius,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (isIconExist)
            Padding(
              padding: EdgeInsets.only(
                bottom: isDescriptionExist ? 10 : spacing,
              ),
              child: icon ?? const SizedBox(),
            ),
          if (isDescriptionExist)
            Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: Text(
                description ?? '',
                softWrap: true,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
            ),
          FittedBox(
            child: Text(
              title,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
