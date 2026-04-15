import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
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
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/screens/onboarding_screen_builder.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';

class OnboardingNavigationHandler {
  static final ShareekEventTags _eventTags = ShareekEventTags.instance;
  static EventSender? get _eventSender =>
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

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
      case OnboardingScreenType.registerStep1:
        // Validate step 1 and move to step 2
        final RegisterCubit? registerCubit1 = context.read<RegisterCubit?>();
        if (registerCubit1 != null) {
          final bool isStep1Valid =
              registerCubit1.validateStep1?.call() ?? false;

          if (isStep1Valid) {
            // Track create_new_salon_name_next_clicked with attributes
            _eventSender?.addEvent(
              AnalyticsEvent(
                _eventTags.createNewSalonNameNextClicked,
                properties: <String, dynamic>{
                  'image_url': registerCubit1.state.salonLogo?.path ?? '',
                  'salon_name': registerCubit1.state.salonName ?? '',
                },
              ),
            );

            // For branch/organization flows, registration happens on step1
            if (registerCubit1.flowType == OnboardingFlowType.newBranch ||
                registerCubit1.flowType == OnboardingFlowType.newOrganization) {
              await registerCubit1.registerSalon(context);
            } else {
              cubit.nextScreen();
            }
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
            // Track create_new_salon_phone_send_otp_clicked with attributes
            _eventSender?.addEvent(
              AnalyticsEvent(
                _eventTags.createNewSalonPhoneSendOtpClicked,
                properties: <String, dynamic>{
                  'country_code':
                      registerCubit2.state.selectedCountry.phoneCode,
                  'phone_number': registerCubit2.state.phoneNumber ?? '',
                  'invetation_code': registerCubit2.state.referralCode ?? '',
                },
              ),
            );

            // Register without answers (answers will be submitted after OTP success)
            await registerCubit2.registerSalon(context);
            // After successful registration, move to OTP screen
            if (registerCubit2.state.requestStatus == RequestStatus.success) {
              // Note: create_new_salon_generate_otp_success is already tracked in RegisterCubit.registerSalon()
              cubit.nextScreen();
            } else if (registerCubit2.state.requestStatus ==
                RequestStatus.failure) {
              // Note: create_new_salon_generate_otp_failed is now tracked in RegisterCubit.registerSalon()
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
            // Track complete_account_name_next_clicked with attributes
            _eventSender?.addEvent(
              AnalyticsEvent(
                _eventTags.completeAccountNameNextClicked,
                properties: <String, dynamic>{
                  'image_url': completeAccountCubit1.state.logo?.path ?? '',
                  'name': completeAccountCubit1.state.userName ?? '',
                  'salon_name': completeAccountCubit1.state.salonName ?? '',
                },
              ),
            );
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
            // Track complete_account_referral_next_clicked with attributes
            _eventSender?.addEvent(
              AnalyticsEvent(
                _eventTags.completeAccountReferralNextClicked,
                properties: <String, dynamic>{
                  'referral_code':
                      completeAccountCubit2.state.referralCode ?? '',
                },
              ),
            );

            // Submit complete account without answers
            await completeAccountCubit2.submit();

            // Submit onboarding answers after successful account completion
            // Fire and forget - don't block navigation or show errors
            if (completeAccountCubit2.state.status == RequestStatus.success) {
              cubit.markAsRegistered();
              cubit.nextScreen();
            } else {
              if (context.mounted) {
                final String errorMessage =
                    completeAccountCubit2.state.error ??
                    LocaleKeys.error_happened.tr();
                context.showErrorSnackBar(message: errorMessage);
              }
            }
          }
        } else {
          cubit.nextScreen();
        }
        break;

      default:
        // Generic check for last screen to trigger submission
        if (cubit.state.isLastScreen) {
          // Submit onboarding final active status
          final bool success = await cubit.submitOnboarding(
            status: SalonStatus.active.value,
          );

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

          // Update salon status *and* organizationStatus to active in memory
          // so route guards (which check organizationStatus) won't redirect back
          final Salon? currentSalon = appServices.salon;
          if (currentSalon != null) {
            await appServices.updateSalon(
              currentSalon.copyWith(
                status: SalonStatus.active,
                organizationStatus: SalonStatus.active,
              ),
            );
          }

          GetIt.I.get<CacheBase>().removeKey('onboarding_status');
          context.router.root.replaceAll(<PageRouteInfo<Object?>>[
            BaseRoute(children: <PageRouteInfo<Object?>>[NavigationBarRoute()]),
          ]);
          return;
        }

        // Skippable screens - clear if no selection
        if (config.canSkip(cubit.state) && !config.hasSelection(cubit.state)) {
          if (config.screenId != null) {
            cubit.clearAnswer(sectionKey: config.screenId!);
          }
        }

        // Normal navigation for everything else
        cubit.nextScreen();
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

    // Handle special cases for first screen when user is logged in
    // User is logged in when: isCompleteAccount OR skipRegistration (resumed after registration)
    final bool isLoggedIn = state.isCompleteAccount || state.skipRegistration;

    // Check if this is first after-reg screen (user can't go back to OTP)
    final String? firstAfterRegKey =
        OnboardingScreenBuilder.getFirstAfterRegistrationScreenKey(
          state.content,
        );
    final bool isFirstAfterRegScreen = config.screenId == firstAfterRegKey;

    // Show logout dialog when: first screen and logged in, OR first after-reg screen when resumed from after-reg status
    // For onboardingIncompleteBeforeReg, resumedAfterReg=false, so no logout on first after-reg screen
    final bool showLogoutDialog =
        (state.currentScreenIndex == 0 && isLoggedIn) ||
        (isFirstAfterRegScreen && state.resumedAfterReg);

    if (showLogoutDialog) {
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
                        // Track onboarding_signout event
                        final String? currentScreenKey =
                            OnboardingScreenBuilder.getSectionKeyAt(
                              state.currentScreenIndex,
                              state.content,
                              state.isCompleteAccount,
                              skipRegistration: state.skipRegistration,
                            );

                        _eventSender?.addEvent(
                          AnalyticsEvent(
                            _eventTags.onboardingSignout,
                            properties: <String, dynamic>{
                              'screen': currentScreenKey ?? 'unknown',
                            },
                          ),
                        );

                        // Close the bottom sheet first
                        context.router.root.maybePop();

                        try {
                          await GetIt.I<AppServices>().signOut(
                            isLogoutPermanently: true,
                          );
                        } finally {
                          try {
                            await OneSignalService.logoutUser();
                          } catch (_) {}
                        }
                        if (!context.mounted) {
                          return;
                        }
                        context.router.root.replaceAll(<PageRouteInfo<Object?>>[
                          OnboardingRoute(isLoginMode: true, key: UniqueKey()),
                        ]);
                      },
                      child: Text(LocaleKeys.sign_out.tr()),
                    ),
                  ),
                  kHorizontalSpace,
                  Expanded(
                    child: IndicatorButton(
                    isLoading: false,
                      outlined: true,
                      onPressed: () => context.router.root.maybePop(),
                      text: (LocaleKeys.cancel.tr()),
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

    // Check if we are at index 1 and going back to Welcome (index 0) in the standard flow
    // Standard flow (!isCompleteAccount, !skipRegistration) starts with Welcome(0) -> ValueProp(1)
    if (state.currentScreenIndex == 1 &&
        !state.isCompleteAccount &&
        !state.skipRegistration) {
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
        _trackPreviousEvent(config);
        cubit.previousScreen();
        Future<void>.delayed(const Duration(milliseconds: 80), () {
          if (context.mounted) cubit.setBackFromValueProp(false);
        });
      }
    } else {
      // Track specific previous events for register/complete account screens
      _trackPreviousEvent(config);

      // All other screens: just navigate (staggered animations handle the rest)
      cubit.previousScreen();
    }
  }

  /// Track specific previous events for register and complete account screens
  static void _trackPreviousEvent(OnboardingScreenConfig config) {
    switch (config.type) {
      case OnboardingScreenType.registerStep1:
        _eventSender?.addEvent(
          AnalyticsEvent(_eventTags.createNewSalonNamePreviousClicked),
        );
        break;
      case OnboardingScreenType.registerStep2:
        _eventSender?.addEvent(
          AnalyticsEvent(_eventTags.createNewSalonPhonePreviousClicked),
        );
        break;
      case OnboardingScreenType.completeAccountStep1:
        _eventSender?.addEvent(
          AnalyticsEvent(_eventTags.completeAccountNamePreviousClicked),
        );
        break;
      case OnboardingScreenType.completeAccountStep2:
        _eventSender?.addEvent(
          AnalyticsEvent(_eventTags.completeAccountReferralPreviousClicked),
        );
        break;
      default:
        // Generic section events are tracked in cubit.previousScreen()
        break;
    }
  }
}
