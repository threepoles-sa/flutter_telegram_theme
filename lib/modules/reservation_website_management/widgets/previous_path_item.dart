import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class PreviousPathItem extends StatelessWidget {
  final String path;
  final DateTime expiresAt;
  final VoidCallback onReuse;
  final bool isLoading;

  const PreviousPathItem({
    required this.path,
    required this.expiresAt,
    required this.onReuse,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Duration remaining = expiresAt.difference(DateTime.now());
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: context.appColors.warningContainer,
        border: Border.all(color: context.appColors.warning, width: 1),
      ),
      child: Row(
        spacing: 6,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.history, color: context.appColors.warning),

          Expanded(
            child: RichText(
              softWrap: true,
              text: TextSpan(
                text: LocaleKeys.previous_path.tr(),
                children: <InlineSpan>[
                  const TextSpan(text: ' :'),
                  TextSpan(
                    text: path,
                    style: context.appTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                style: context.appTextStyles.bodyLarge.copyWith(
                  color: context.appColors.warning,
                ),
              ),
            ),
          ),

          // Reuse button
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: InkWell(
              onTap: isLoading ? null : onReuse,
              child: Column(
                spacing: 4,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Row(
                    spacing: 6,
                    children: <Widget>[
                      isLoading
                          ? LoadingAnimationWidget.fourRotatingDots(
                              size: 18,
                              color: context.appColors.primary,
                            )
                          : Icon(
                              Icons.refresh,
                              size: 18,
                              color: context.appColors.onSurface,
                            ),
                      Text(
                        LocaleKeys.recovery.tr(),
                        style: context.appTextStyles.bodyLarge.copyWith(
                          color: context.appColors.onSurface,
                        ),
                      ),
                    ],
                  ),

                  Text(
                    LocaleKeys.expires_in_days.plural(remaining.inDays),
                    style: context.appTextStyles.bodyLarge.copyWith(
                      color: context.appColors.warning,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
