import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_answer_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';

class OnboardingNavigationHandler {
  /// Handle next button press with screen-specific logic
  static Future<void> handleNext({
    required BuildContext context,
    required OnboardingScreenConfig config,
    required VoidCallback collapseBackground,
    required Future<void> Function() reverseBackgroundAnimation,
    required void Function(bool) setFadeToWhite,
  }) async {
    final OnboardingCubit cubit = context.read<OnboardingCubit>();

    switch (config.type) {
      case OnboardingScreenType.salonType:
        // Move to register screen
        cubit.nextScreen();
        break;

      case OnboardingScreenType.registerStep1:
        // Validate step 1 and move to step 2
        final RegisterCubit? registerCubit1 = context.read<RegisterCubit?>();
        if (registerCubit1 != null) {
          final bool isStep1Valid =
              registerCubit1.validateStep1?.call() ?? false;

          if (isStep1Valid) {
            cubit.nextScreen();
          }
        } else {
          cubit.nextScreen();
        }
        break;

      case OnboardingScreenType.registerStep2:
        // Validate step 2 and submit registration
        final RegisterCubit? registerCubit2 = context.read<RegisterCubit?>();
        if (registerCubit2 != null) {
          final bool isStep2Valid =
              registerCubit2.validateStep2?.call() ?? false;

          if (isStep2Valid) {
            final OnboardingAnswerModel? salonTypeAnswer =
                cubit.state.answers['salon_type'];

            print(
              '---===--- salonType on register: ${salonTypeAnswer?.toJson()}',
            );
            // After building salonType, directly register with salonType only
            await registerCubit2.registerSalon(
              context,
              salonType: salonTypeAnswer?.toJson(),
            );
            // After successful registration, move to OTP screen
            if (registerCubit2.state.requestStatus == RequestStatus.success) {
              cubit.nextScreen();
            }
          }
        } else {
          cubit.nextScreen();
        }
        break;

      case OnboardingScreenType.otpVerification:
        break;

      case OnboardingScreenType.completeAccountStep1:
        // Validate step 1 and move to step 2
        final CompleteAccountCubit? completeAccountCubit1 = context
            .read<CompleteAccountCubit?>();
        if (completeAccountCubit1 != null) {
          final bool isStep1Valid =
              completeAccountCubit1.validateStep1?.call() ?? false;

          if (isStep1Valid) {
            cubit.nextScreen();
          }
        } else {
          cubit.nextScreen();
        }
        break;

      case OnboardingScreenType.completeAccountStep2:
        // Validate step 2 and submit complete account, including salon type
        final CompleteAccountCubit? completeAccountCubit2 = context
            .read<CompleteAccountCubit?>();
        if (completeAccountCubit2 != null) {
          final bool isStep2Valid =
              completeAccountCubit2.validateStep2?.call() ?? false;

          if (isStep2Valid) {
            final OnboardingAnswerModel? salonTypeAnswer =
                cubit.state.answers['salon_type'];
            print(
              '---===--- salonType on complete: ${salonTypeAnswer?.toJson()}',
            );

            await completeAccountCubit2.submit(
              salonType: salonTypeAnswer?.toJson(),
            );
          }
        } else {
          cubit.nextScreen();
        }
        GetIt.I.get<CacheBase>().putBool('onboarding_incomplete', false);
        break;

      case OnboardingScreenType.summary:
        // Submit onboarding
        final bool success = await cubit.submitOnboarding();

        if (!success) {
          // Show error snackbar if submission failed
          if (context.mounted) {
            final String errorMessage =
                cubit.state.error ?? LocaleKeys.error_happened.tr();
            context.showErrorSnackBar(message: errorMessage);
          }
          return;
        }

        // On success, fade background to white then navigate
        if (!context.mounted) {
          return;
        }
        // Fade to white
        setFadeToWhite(true);
        await Future.delayed(const Duration(milliseconds: 450));

        if (!context.mounted) {
          return;
        }

        cubit.restoreDefaultSystemUi();

        // Handle different flow types

        // FirstLaunch or Register flows - show welcome sheet
        final AppServices? appServices = GetIt.I.getSafe<AppServices>();
        if (appServices == null) {
          // Fallback to login if no app services
          AutoRouter.of(context).replace(OnboardingRoute(isLoginMode: true));
          return;
        }
        GetIt.I.get<CacheBase>().putBool('onboarding_incomplete', false);
        context.router.replace(NavigationBarRoute());
        break;

      case OnboardingScreenType.previousExperience:
      case OnboardingScreenType.support:
        // Skippable screens - clear if no selection
        if (!config.hasSelection(context.read<OnboardingCubit>().state)) {
          if (config.screenId != null) {
            cubit.clearAnswer(screenId: config.screenId!);
          }
        }
        cubit.nextScreen();
        break;

      default:
        // Normal navigation
        cubit.nextScreen();
        break;
    }
  }

  /// Handle previous button press with screen-specific logic
  static Future<void> handlePrevious({
    required BuildContext context,
    required OnboardingScreenConfig config,
    required VoidCallback collapseBackground,
    required Future<void> Function() reverseBackgroundAnimation,
    required void Function(bool) setFadeToWhite,
  }) async {
    final OnboardingCubit cubit = context.read<OnboardingCubit>();
    final OnboardingState state = cubit.state;

    // Handle special cases for first screen of complete account flow
    if (state.currentScreenIndex == 0 && state.isCompleteAccount) {
      final TextTheme textTheme = Theme.of(context).textTheme;
      CustomBottomSheet.show(
        context.router.root.navigatorKey.currentContext ?? context,
        title: LocaleKeys.logout_confirmation_title.tr(),
        height: 220,
        widget: (BuildContext sheetContext) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              LocaleKeys.logout_confirmation_message.tr(),
              style: textTheme.titleLarge,
              softWrap: true,
              maxLines: 4,
            ),
            SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kRedColor,
                        foregroundColor: kWhiteColor,
                        side: BorderSide.none,
                      ),
                      onPressed: () async {
                        // Close the bottom sheet first
                        context.router.root.maybePop();

                        try {
                          await GetIt.I<AppServices>().signOut();
                        } finally {
                          try {
                            await OneSignalService.logoutUser();
                          } catch (_) {}
                        }
                        if (!context.mounted) {
                          return;
                        }
                        context.replaceRoute(
                          OnboardingRoute(isLoginMode: true, key: UniqueKey()),
                        );
                      },
                      child: Text(LocaleKeys.sign_out.tr()),
                    ),
                  ),
                  kHorizontalSpace,
                  Expanded(
                    child: ElevatedButton(
                      style: kElevatedOutlinedButtonTheme,
                      onPressed: () => context.router.root.maybePop(),
                      child: Text(LocaleKeys.cancel.tr()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      return;
    }

    // Clear current screen answer when going back
    if (config.screenId != null) {
      cubit.clearAnswer(screenId: config.screenId!);
    }

    if (config.type == OnboardingScreenType.valueProposition &&
        !state.isCompleteAccount) {
      cubit.setBackFromValueProp(true);

      // Fade from gradient back to white when returning to welcome
      setFadeToWhite(true);

      Future<void> reverseFuture = Future<void>.value();
      if (context.mounted) {
        reverseFuture = reverseBackgroundAnimation();
      }

      // Trigger collapse immediately so reveal starts reversing
      collapseBackground();

      await reverseFuture;

      if (context.mounted) {
        cubit.previousScreen();
        Future<void>.delayed(const Duration(milliseconds: 80), () {
          if (context.mounted) cubit.setBackFromValueProp(false);
        });
      }
    } else {
      // All other screens: just navigate (staggered animations handle the rest)
      cubit.previousScreen();
    }
  }
}
