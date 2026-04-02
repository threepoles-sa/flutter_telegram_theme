import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';

/// Reusable sheet for showing affected packages when deleting a service.
///
/// Shows a message to the user about which packages are affected when
/// a service is deleted.
class AffectedPackagesSheet {
  static void show({
    required BuildContext context,
    required List<String> affectedPackages,
    VoidCallback? onDismiss,
  }) {
    final TextTheme textTheme = context.textTheme;

    CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.alert.tr(),
      widget: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Info icon
          const Spacer(),
          const Center(
            child: Icon(
              Icons.info_outline,
              size: 80,
              color: Color(0xFFFFC107), // Amber warning color
            ),
          ),
          const Spacer(),

          // Alert message
          Text(
            LocaleKeys.service_used_in_packages.tr(),
            style: textTheme.headlineSmall?.copyWith(
              color: const Color(0xFF1A1A1A),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          // List of affected packages
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: affectedPackages
                    .map(
                      (String packageName) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.check_circle_outline,
                              color: Color(0xFFFFC107),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                packageName,
                                style: textTheme.bodyLarge,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Close button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                onDismiss?.call();
                sheetContext.appRouter.maybePop();
              },
              child: Text(LocaleKeys.close.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
