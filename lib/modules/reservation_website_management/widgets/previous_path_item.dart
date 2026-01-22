import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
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
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: kOrangeColor100,
        border: Border.all(color: kOrangeColor, width: 1),
      ),
      child: Row(
        spacing: 12,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kOrangeColor100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.history, color: kOrangeColor),
          ),

          Expanded(
            child: RichText(
              softWrap: true,
              text: TextSpan(
                text: LocaleKeys.previous_path.tr(),
                children: [
                  const TextSpan(text: ' :'),

                  TextSpan(
                    text: path,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),

                  const TextSpan(text: '\n'),

                  TextSpan(
                    text: remaining.inDays > 0
                        ? LocaleKeys.previous_path_days_left_to_return.tr(
                            args: <String>[remaining.inDays.toString()],
                          )
                        : LocaleKeys.expiring_soon.tr(),
                  ),
                ],
                style: const TextStyle(color: kOrangeColor),
              ),
              // style: const TextStyle(fontSize: 17, color: Colors.black87),
            ),
          ),

          // Reuse button
          InkWell(
            onTap: isLoading ? null : onReuse,
            child: Row(
              spacing: 6,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                isLoading
                    ? LoadingAnimationWidget.fourRotatingDots(
                        size: 18,
                        color: context.appTheme.primaryColor,
                      )
                    : const Icon(Icons.refresh, size: 18),
                Text(LocaleKeys.reuse.tr()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
