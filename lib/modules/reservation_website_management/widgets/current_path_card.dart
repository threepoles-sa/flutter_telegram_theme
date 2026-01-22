import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/info_card.dart';

class CurrentPathCard extends StatelessWidget {
  final String fullUrl;
  final String path;

  const CurrentPathCard({required this.fullUrl, required this.path, super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.tertiary, width: 1),
      ),
      // title: Row(
      //   children: <Widget>[
      //     Container(
      //       padding: const EdgeInsets.all(8),
      //       decoration: BoxDecoration(
      //         color: Colors.blue.shade50,
      //         borderRadius: BorderRadius.circular(8),
      //       ),
      //       child: const Icon(Icons.link, color: Colors.blueAccent),
      //     ),
      //     const SizedBox(width: 12),
      //     Text(
      //       LocaleKeys.current_path.tr(),
      //       style: const TextStyle(fontWeight: FontWeight.bold),
      //     ),
      //     const Spacer(),
      //     TextButton.icon(
      //       onPressed: () async {
      //         await Clipboard.setData(ClipboardData(text: fullUrl));
      //         CustomSnackBar.successful(
      //           context,
      //           message: LocaleKeys.url_copied.tr(),
      //         );

      //         HapticFeedback.lightImpact();
      //       },
      //       icon: const Icon(Icons.copy, size: 16),
      //       label: Text(LocaleKeys.copy_url.tr()),
      //       style: TextButton.styleFrom(foregroundColor: kDarkGreenColor),
      //     ),
      //   ],
      // ),
      // body: Align(
      //   alignment: AlignmentDirectional.centerStart,
      //   child: Column(
      //     crossAxisAlignment: CrossAxisAlignment.start,
      //     mainAxisSize: MainAxisSize.min,
      //     children: <Widget>[
      //       const SizedBox(height: 6),
      //       Text(
      //         path,
      //         style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      //       ),
      //       const SizedBox(height: 6),
      //       Text(
      //         fullUrl,
      //         style: Theme.of(
      //           context,
      //         ).textTheme.bodySmall?.copyWith(color: Colors.blueAccent),
      //       ),
      //     ],
      //   ),
      // ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.link, color: Colors.blueAccent),
                ),
                Text(
                  LocaleKeys.current_path.tr(),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),

                TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: fullUrl));
                    CustomSnackBar.successful(
                      context,
                      message: LocaleKeys.url_copied.tr(),
                    );

                    HapticFeedback.lightImpact();
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: Text(LocaleKeys.copy_url.tr()),
                  style: TextButton.styleFrom(foregroundColor: kDarkGreenColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
