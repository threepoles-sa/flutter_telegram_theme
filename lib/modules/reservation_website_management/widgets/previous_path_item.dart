import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/widgets/info_card.dart';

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
    // return InfoCard(
    //   title: Row(
    //     children: <Widget>[
    //       Container(
    //         padding: const EdgeInsets.all(8),
    //         decoration: BoxDecoration(
    //           color: Colors.orange.shade50,
    //           borderRadius: BorderRadius.circular(8),
    //         ),
    //         child: const Icon(Icons.history, color: Colors.orange),
    //       ),
    //       const SizedBox(width: 10),
    //       Text(
    //         LocaleKeys.previous_path.tr(),
    //         style: const TextStyle(fontWeight: FontWeight.bold),
    //       ),
    //       const Spacer(),
    //       TextButton.icon(
    //         onPressed: isLoading ? null : onReuse,
    //         icon: isLoading
    //             ? const SizedBox(
    //                 width: 18,
    //                 height: 18,
    //                 child: CircularProgressIndicator(strokeWidth: 2),
    //               )
    //             : const Icon(Icons.refresh, size: 18),
    //         label: Text(LocaleKeys.reuse.tr()),
    //         style: TextButton.styleFrom(foregroundColor: kDarkGreenColor),
    //       ),
    //     ],
    //   ),
    //   body: Column(
    //     crossAxisAlignment: CrossAxisAlignment.stretch,
    //     children: <Widget>[
    //       const SizedBox(height: 8),
    //       Row(
    //         children: <Widget>[
    //           Expanded(
    //             child: Text(
    //               path,
    //               style: const TextStyle(
    //                 fontSize: 15,
    //                 fontWeight: FontWeight.w600,
    //               ),
    //             ),
    //           ),
    //           const SizedBox(width: 12),
    //           Column(
    //             crossAxisAlignment: CrossAxisAlignment.end,
    //             children: <Widget>[
    //               Text(
    //                 remaining.inDays > 0
    //                     ? LocaleKeys.expires_in_days.plural(remaining.inDays)
    //                     : LocaleKeys.expiring_soon.tr(),
    //                 style: Theme.of(context).textTheme.bodySmall?.copyWith(
    //                   fontWeight: FontWeight.w600,
    //                 ),
    //               ),
    //             ],
    //           ),
    //         ],
    //       ),
    //     ],
    //   ),
    // );

    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.tertiary, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
              color: kTealColor100.withValues(alpha: 0.50),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
              border: Border(
                bottom: BorderSide(color: colors.tertiary, width: 1),
              ),
            ),
            child: Row(
              spacing: 12,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.history, color: Colors.orange),
                ),

                Text(
                  LocaleKeys.previous_path.tr(),
                  style: const TextStyle(fontSize: 17, color: Colors.black87),
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    path,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      remaining.inDays > 0
                          ? LocaleKeys.expires_in_days.plural(remaining.inDays)
                          : LocaleKeys.expiring_soon.tr(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Reuse button
          InkWell(
            onTap: isLoading ? null : onReuse,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: kWhiteColor200),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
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
          ),
        ],
      ),
    );
  }
}
