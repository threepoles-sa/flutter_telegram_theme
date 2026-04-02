import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/constants/app_strings.dart';

/// Reusable empty state widget used across lists/pages
class EmptyState extends StatelessWidget {
  final String title;
  final String? description;
  final String? imageAsset;
  final double imageSize;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;

  const EmptyState({
    required this.title,
    this.description,
    this.imageAsset = AppStrings.contractChangesImage,
    this.imageSize = 100,
    this.titleStyle,
    this.descriptionStyle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (imageAsset != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Image.asset(
              imageAsset!,
              height: imageSize,
              width: imageSize,
            ),
          ),

        Text(
          title,
          style: titleStyle ?? textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),

        if (description != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              description!,
              style:
                  descriptionStyle ??
                  textTheme.bodyMedium?.copyWith(
                    color: context.appColors.onSurfaceHint,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
