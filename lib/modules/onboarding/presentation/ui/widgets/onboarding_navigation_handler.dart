import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/core/services/onboarding_storage_helper.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/salon_setup_helper.dart';
import 'package:salon_template/helper/welcome_helper.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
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
        // Start registration flow by moving to register screen
        cubit.startRegistrationFlow();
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
            await registerCubit2.registerSalon(context);
          }
        } else {
          cubit.nextScreen();
        }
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
        // Validate step 2 and submit complete account
        final CompleteAccountCubit? completeAccountCubit2 = context
            .read<CompleteAccountCubit?>();
        if (completeAccountCubit2 != null) {
          final bool isStep2Valid =
              completeAccountCubit2.validateStep2?.call() ?? false;

          if (isStep2Valid) {
            await completeAccountCubit2.submit();
          }
        } else {
          cubit.nextScreen();
        }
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
        OnboardingStorageHelper.setOnboardingShown();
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
          AutoRouter.of(context).replace(const LoginRoute());
          return;
        }

        final Salon salon = appServices.salon ?? kNullSalon;
        context.router.replace(
          NavigationBarRoute(
            onInit: () {
              WelcomeHelper.showWelcomeSheet(
                context,
                user: appServices.user,
                salon: salon,
                onGetStarted: () async {
                  final TabsRouter? tabsRouter = GetIt.I.getSafe<TabsRouter>();
                  tabsRouter?.globalRouterKey.currentContext?.appRouter
                      .popUntilRoot();

                  if (tabsRouter
                          ?.globalRouterKey
                          .currentContext
                          ?.appRouter
                          .currentChild
                          ?.name ==
                      NavigationBarRoute.name) {
                    tabsRouter?.setActiveIndex(3);

                    final ListsCubit? listsCubit = GetIt.I
                        .getSafe<ListsCubit>();
                    if (listsCubit != null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        listsCubit.scrollToIncompleteSetup();
                      });
                    } else {
                      Future<void>.delayed(
                        const Duration(milliseconds: 100),
                        () => GetIt.I
                            .getSafe<ListsCubit>()
                            ?.scrollToIncompleteSetup(),
                      );
                    }
                  } else {
                    List<Service>? availableServices;
                    List<User>? availableUsers;
                    final ApiBaseHelper apiBaseHelper =
                        GetIt.I.getSafe<ApiBaseHelper>() ??
                        ApiBaseHelper.light(Dio());

                    final ServicesRepository servicesRepository =
                        ServicesRepository(
                          salonId: appServices.salon?.id ?? '',
                          userId: appServices.user?.id ?? '',
                          apiBaseHelper: apiBaseHelper,
                        );
                    final UserRepository userRepository = UserRepository(
                      salonId: appServices.salon?.id ?? '',
                      userId: appServices.user?.id ?? '',
                      apiBaseHelper: apiBaseHelper,
                    );

                    await Future.wait(<Future<Null>>[
                      userRepository
                          .getFilteredUsers(
                            roles: <String>[
                              UserRole.specialist.value,
                              UserRole.supervisor.value,
                            ],
                            statuses: <String>[],
                          )
                          .then((Either<ApiException, List<User>> result) {
                            availableUsers = result.getOrElse(() => <User>[]);
                          }),
                      servicesRepository
                          .getAllServices(
                            userPreferences: const UserPreferences(),
                          )
                          .then((Either<ApiException, List<Service>> result) {
                            availableServices = result.getOrElse(
                              () => <Service>[],
                            );
                          }),
                    ]);

                    SalonSetupHelper.showSetupRequiredInfoSheet(
                      tabsRouter?.globalRouterKey.currentContext ?? context,
                      availableServices: availableServices,
                      availableUsers: availableUsers,
                    );
                  }
                },
              );

              if (salon.status.isSubscriptionExpired) {
                CustomBottomSheet.showSubscriptionBottomSheet(context);
              }
            },
          ),
        );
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
  }) async {
    final OnboardingCubit cubit = context.read<OnboardingCubit>();
    final OnboardingState state = cubit.state;

    // Handle special cases for first screen of non-firstLaunch flows
    if (state.currentScreenIndex == 0) {
      if (state.flowType == OnboardingFlowType.register) {
        // Pop back to login screen, fallback to replace if cannot pop
        cubit.restoreDefaultSystemUi();
        final StackRouter router = AutoRouter.of(context);
        if (router.canPop()) {
          router.pop();
        } else {
          router.replace(const LoginRoute());
        }
        return;
      } else if (state.flowType == OnboardingFlowType.completeAccount) {
        final TextTheme textTheme = Theme.of(context).textTheme;
        final StackRouter appRouter = context.appRouter;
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
                          await appRouter.pushAndPopUntil(
                            const LoginRoute(),
                            predicate: (Route<dynamic> r) => false,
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
    }

    // Clear current screen answer when going back
    if (config.screenId != null) {
      cubit.clearAnswer(screenId: config.screenId!);
    }

    if (config.type == OnboardingScreenType.valueProposition &&
        state.flowType == OnboardingFlowType.firstLaunch) {
      // Screen 1 → 0: run background animation then navigate (only for firstLaunch)
      collapseBackground();
      await reverseBackgroundAnimation();
      if (context.mounted) {
        cubit.previousScreen();
      }
    } else {
      // All other screens: just navigate (staggered animations handle the rest)
      cubit.previousScreen();
    }
  }
}
