import 'package:auto_size_text/auto_size_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';

abstract class SetupSalonHelper {
  bool startSpecialistSetup;
  bool startServicesSetup;
  bool startOpeningHoursSetup;

  SetupSalonHelper({
    required this.startSpecialistSetup,
    required this.startServicesSetup,
    required this.startOpeningHoursSetup,
  });

  void updateSpecialistSetupStatus(bool startSpecialistSetup) =>
      this.startSpecialistSetup = startSpecialistSetup;

  void updateServicesSetupStatus(bool startServicesSetup) =>
      this.startServicesSetup = startServicesSetup;

  void updateOpeningHoursSetupStatus(bool startOpeningHoursSetup) =>
      this.startOpeningHoursSetup = startOpeningHoursSetup;

  /// Check the setup status.
  /// If the setup is not complete, a snackbar will be displayed to the user.
  ///
  /// - [context] the current context.
  void checkSetup({
    required BuildContext context,
    required bool isSpecialistsCompleted,
    required bool isServicesCompleted,
    required bool isWorkingHoursCompleted,
    Function()? onCompleteSetup,
  });
}

class SetupSalonHelperImpl extends SetupSalonHelper {
  // Note: enabling setup of any module is by checkSetup method.
  SetupSalonHelperImpl()
      : super(
          startSpecialistSetup: false,
          startServicesSetup: false,
          startOpeningHoursSetup: false,
        );

  @override
  void checkSetup({
    required BuildContext context,
    required bool isSpecialistsCompleted,
    required bool isServicesCompleted,
    required bool isWorkingHoursCompleted,
    Function()? onCompleteSetup,
  }) {
    // If all the setup is completed, return.
    if (isSpecialistsCompleted &&
        isServicesCompleted &&
        isWorkingHoursCompleted) {
      return;
    }

    final double progressPercentage = (isSpecialistsCompleted ? 1 : 0) +
        (isServicesCompleted ? 1 : 0) +
        (isWorkingHoursCompleted ? 1 : 0);
    final TextTheme textTheme = context.textTheme;

    ToastificationItem? snackBar;

    snackBar = SnackBarHelper.show(
      context: context,
      alignment: Alignment.topCenter,
      backgroundColor: kWhiteColor100,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(
        color: kWhiteColor200,
        width: 1,
      ),
      duration: const Duration(minutes: 2),
      message: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Title
                    Flexible(
                      child: AutoSizeText(
                        LocaleKeys.complete_your_data.tr(),
                        maxLines: 3,
                        style: textTheme.headlineSmall?.copyWith(
                          color: kBlackColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Description
                    Flexible(
                      child: AutoSizeText(
                        LocaleKeys.complete_your_data_to_improve_your_experience
                            .tr(),
                        maxLines: 3,
                        style: textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Completing data button
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  onCompleteSetup?.call();

                  startSpecialistSetup = !isSpecialistsCompleted;
                  startServicesSetup = !isServicesCompleted;
                  startOpeningHoursSetup = !isWorkingHoursCompleted;

                  if (snackBar != null) {
                    toastification.dismiss(snackBar);
                  }
                },
                child: RichText(
                  text: TextSpan(
                    children: <InlineSpan>[
                      const WidgetSpan(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(end: 8),
                          child: Icon(
                            Icons.edit_outlined,
                            color: kPrimaryColor,
                          ),
                        ),
                      ),
                      TextSpan(
                        text: LocaleKeys.completing.tr(),
                        style: textTheme.titleLarge?.copyWith(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          kVerticalSpace,

          // Progress bar
          Row(
            children: <Widget>[
              // Percentage text
              Text(
                '${(progressPercentage / 3 * 100).toStringAsFixed(0)}%',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              kHorizontalSpace,

              Expanded(
                child: LinearProgressIndicator(
                  backgroundColor: kWhiteColor,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(kPrimaryColor),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(100),
                  value: progressPercentage / 3,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    // snackBar.
  }
}
