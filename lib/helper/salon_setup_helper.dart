import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/setup_salon/widgets/new_salon_setup_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/setup_salon/widgets/setup_required_info_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/setup_salon/widgets/setup_working_hours_sheet.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/extensions/list_extension.dart';

/// Helper class for showing the new salon setup sheet
final class SalonSetupHelper {
  const SalonSetupHelper._();

  /// On

  /// Shows the new salon setup sheet for guiding owners through initial salon setup
  static Future<void> showNewSalonSetupSheet(
    BuildContext context, {
    VoidCallback? onSetupCompleted,
    List<User>? availableUsers,
    List<Service>? availableServices,
    bool isServiceFirst = false,
  }) async => CustomBottomSheet.show(
    context,
    isDismissible: false,
    enableDrag: false,
    isScrollControlled: true,
    height: double.maxFinite,
    backgroundColor: Colors.transparent,
    margin: EdgeInsets.zero,
    useRootNavigator: true,
    // builder: (BuildContext context) => NewSalonSetupSheet(
    //   onSetupCompleted: onSetupCompleted,
    // ),
    title: LocaleKeys.setup_your_salon.tr(),
    widget: (BuildContext context) => NewSalonSetupSheet(
      onSetupCompleted: onSetupCompleted,
      availableServices: availableServices,
      availableUsers: availableUsers,
      isServiceFirst: isServiceFirst,
    ),
  );

  /// Shows an info sheet informing users they need to create specialists and services
  /// before they can create reservations
  static Future<void> showSetupRequiredInfoSheet(
    BuildContext context, {
    VoidCallback? onStartSetup,
    VoidCallback? onDismiss,
    List<User>? availableUsers,
    List<Service>? availableServices,
  }) async => availableServices.isBlank || availableUsers.isBlank
      ? CustomBottomSheet.show(
          context,
          height: 600,
          isDismissible: true,
          enableDrag: true,
          isScrollControlled: true,
          useRootNavigator: true,
          backgroundColor: Colors.transparent,
          widget: (BuildContext context) => SetupRequiredInfoSheet(
            isServiceSetupDone: availableServices.isNotBlank,
            isSpecialistSetupDone: availableUsers.isNotBlank,
            onStartSetup: () {
              // Open the new salon setup sheet
              showNewSalonSetupSheet(
                context,
                onSetupCompleted: onStartSetup,
                availableUsers: availableUsers,
                availableServices: availableServices,
                isServiceFirst: availableUsers.isNotBlank,
              );

              onStartSetup?.call();
            },
            onDismiss: onDismiss,
          ),
        )
      : showSetupWorkingHoursSheet(
          context,

          onSetupNow: () {
            // Navigate to the opening hours view
            context.appRouter.push(OpeningHoursRoute());
          },
        );

  /// Shows a sheet asking users if they want to set up working hours
  /// after completing the specialists and services setup
  static Future<void> showSetupWorkingHoursSheet(
    BuildContext context, {
    VoidCallback? onSetupNow,
    VoidCallback? onSetupLater,
  }) async => CustomBottomSheet.show(
    context,
    height: 550,
    isDismissible: true,
    enableDrag: true,
    isScrollControlled: true,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    widget: (BuildContext context) => SetupWorkingHoursSheet(
      onSetupNow: onSetupNow,
      onSetupLater: onSetupLater,
    ),
  );
}
