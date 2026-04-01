import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

/// A more flexible, fully-customizable version of `CompactSetupCard`.
///
/// Use this when you need to present a setup/progress card but with
/// custom leading widget, action widget, description widget, custom
/// progress bar styling and fully controlled segments.
class PlatformMessageCard extends StatelessWidget {
  final Widget? title; // overrides titleKey/titleText
  final String? titleKey; // Locale key used when `title` is null
  final Widget? description;
  final String? descriptionKey;
  final Widget? leading;
  // Primary/secondary actions are text-only buttons styled with theme colors
  final String? primaryActionText;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionText;
  final VoidCallback? onSecondaryAction;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final bool isLoading;

  const PlatformMessageCard({
    this.title,
    this.titleKey,
    this.description,
    this.descriptionKey,
    this.leading,
    this.primaryActionText,
    this.onPrimaryAction,
    this.secondaryActionText,
    this.onSecondaryAction,
    this.onTap,
    this.margin = const EdgeInsets.all(16),
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    final String resolvedTitle = titleKey != null
        ? titleKey!.tr()
        : LocaleKeys.complete_your_data.tr();
    final Widget titleWidget =
        title ??
        Text(
          resolvedTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w400,
            fontSize: 19,
            color: colors.onSurface,
          ),
        );

    final Widget? descriptionWidget =
        description ??
        (descriptionKey != null
            ? Text(
                descriptionKey != null ? descriptionKey!.tr() : '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: colors.onSurface.withOpacity(0.7),
                ),
              )
            : null);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: isLoading ? null : onTap,
      child: Skeletonizer(
        enabled: isLoading,
        child: Container(
          margin: margin,
          padding: padding,
          decoration: BoxDecoration(
            color: backgroundColor ?? (!isLoading ? colors.surfaceVariant : theme.disabledColor),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colors.outline.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Row(
            spacing: 16,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (leading != null)
                Skeletonizer(enabled: isLoading, child: leading!),

              Flexible(
                child: Column(
                  spacing: 8,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    DefaultTextStyle(
                      maxLines: 2,
                      softWrap: true,
                      textAlign: TextAlign.start,
                      style:
                          textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w400,
                            fontSize: 19,
                            color: !isLoading ? colors.onSurface : theme.disabledColor,
                          ) ??
                          const TextStyle(),
                      child: Skeletonizer(
                        enabled: isLoading,
                        child: titleWidget,
                      ),
                    ),

                    if (descriptionWidget != null)
                      DefaultTextStyle(
                        softWrap: true,
                        textAlign: TextAlign.start,
                        style:
                            textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: 12,
                              color: colors.onSurface.withOpacity(0.7),
                            ) ??
                            const TextStyle(),
                        child: Skeletonizer(
                          enabled: isLoading,
                          child: descriptionWidget,
                        ),
                      ),

                    kGap0,

                    if (primaryActionText != null ||
                        secondaryActionText != null)
                      Skeletonizer(
                        enabled: isLoading,
                        child: Row(
                          spacing: 18,
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            // Action buttons
                            if (secondaryActionText != null)
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(60, 40),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  foregroundColor: colors.secondary,
                                ),
                                onPressed: isLoading ? null : onSecondaryAction,
                                child: Text(secondaryActionText!),
                              ),
                            if (primaryActionText != null)
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(60, 40),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  foregroundColor: colors.tertiary,
                                ),
                                onPressed: isLoading ? null : onPrimaryAction,
                                child: Text(primaryActionText!),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
