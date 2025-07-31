import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/setup_salon/widgets/new_salon_setup_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/setup_salon/widgets/setup_required_info_sheet.dart';

/// Helper class for showing the new salon setup sheet
class SalonSetupHelper {
  /// Shows the new salon setup sheet for guiding owners through initial salon setup
  static Future<void> showNewSalonSetupSheet(
    BuildContext context, {
    VoidCallback? onSetupCompleted,
  }) async =>
      CustomBottomSheet.show(
        context,
        isDismissible: false,
        enableDrag: false,
        isScrollControlled: true,
        height: double.maxFinite,
        backgroundColor: Colors.transparent,
        margin: EdgeInsets.zero,
        // builder: (BuildContext context) => NewSalonSetupSheet(
        //   onSetupCompleted: onSetupCompleted,
        // ),
        title: LocaleKeys.setup_your_salon.tr(),
        widget: (BuildContext context) => NewSalonSetupSheet(
          onSetupCompleted: onSetupCompleted,
        ),
      );

  /// Shows an info sheet informing users they need to create specialists and services
  /// before they can create reservations
  static Future<void> showSetupRequiredInfoSheet(
    BuildContext context, {
    VoidCallback? onStartSetup,
    VoidCallback? onDismiss,
  }) async =>
      CustomBottomSheet.show(
        context,
        height: 600,
        isDismissible: true,
        enableDrag: true,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        widget: (BuildContext context) => SetupRequiredInfoSheet(
          onStartSetup: () {
            // Open the new salon setup sheet
            showNewSalonSetupSheet(
              context,
              onSetupCompleted: onStartSetup,
            );

            onStartSetup?.call();
          },
          onDismiss: onDismiss,
        ),
      );
}
