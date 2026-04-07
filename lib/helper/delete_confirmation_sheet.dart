import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/widgets/indicator_button.dart';

/// Reusable sheet for showing affected packages when deleting a service.
///
/// Shows a message to the user about which packages are affected when
/// a service is deleted.
class AffectedPackagesSheet {
  static Future<void> show({
    required BuildContext context,
    required String message,
    required List<String> affectedPackages,
    VoidCallback? onDismiss,
  }) async {
    await CustomBottomSheet.show(
      context,
      height: 400,
      title: LocaleKeys.alert.tr(),
      widget: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Info icon
          const Spacer(),
          Center(
            child: Icon(
              Icons.info_outline,
              size: 80,
              color: context.appColors.warning,
            ),
          ),
          const Spacer(),

          // Alert message
          Text(
            message,
            style: context.appTextStyles.headlineSmall.copyWith(
              color: context.appColors.onSurface,
            ),
          ),
          const SizedBox(height: 16),

          Text(
            LocaleKeys.affected_packages.tr(),
            style: context.appTextStyles.titleMedium.copyWith(
              color: context.appColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          // List of affected packages
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: affectedPackages
                    .map(
                      (String packageName) => Chip(
                        label: Text(packageName),
                        labelStyle: context.appTextStyles.bodyMedium.copyWith(
                          color: context.appColors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                        backgroundColor: context.appColors.surfaceContainer,
                        side: BorderSide(
                          color: context.appColors.outlineVariant,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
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
            child: IndicatorButton(
              onPressed: () async {
                await sheetContext.appRouter.maybePop();
              },
              isLoading: false,
              text: LocaleKeys.ok.tr(),
            ),
          ),
        ],
      ),
    );

    onDismiss?.call();
  }
}
