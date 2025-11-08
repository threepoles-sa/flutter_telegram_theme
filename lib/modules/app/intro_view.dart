import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_udid/flutter_udid.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/whats_new/whats_new_view.dart';
import 'package:salon_template/services/app_update_service.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/auth_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_token.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

@RoutePage()
class IntroView extends StatefulWidget {
  /// Route name for the next screen.
  final String? routeTo;

  const IntroView({super.key, this.routeTo});

  @override
  State<IntroView> createState() => _IntroViewState();
}

class _IntroViewState extends State<IntroView>
    with SingleTickerProviderStateMixin {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final FocusNode confirmPasswordFocusNode = FocusNode();

  // Animation controllers and animations
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Alignment> _positionAnimation;
  final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();
  String? appVersion;
  // (App name and slogan removed - no fade animations needed)

  // EventSender eventSender = EventSender(
  //   postHogApiKey: Env.postHogApiKey,
  //   postHogHost: Env.postHogHost,
  // );

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Scale animation: starts at 1.0 to match splash screen (no initial scaling)
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    // Position animation: keep centered to match splash screen
    _positionAnimation =
        Tween<Alignment>(
          begin: Alignment.center,
          end: Alignment.center, // Stay centered like splash
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
          ),
        );

    // Start the animation and load data in parallel
    _animationController.forward();
    // Fetch data when the splash screen initializes
    loadData();

    // Also, update appVersion as soon as PackageInfo is available so the
    // UI doesn't wait for the longer loadData() process to finish.
    _packageInfo.then((PackageInfo info) {
      if (mounted) {
        setState(() {
          appVersion = info.version;
        });
      }
    }).ignore();
  }

  Future<void> _maybeShowWhatsNewSheet(
    AppServicesImplementation? appServices,
    AppSettings appSettings,
  ) async {
    try {
      // Ensure package info is available
      final PackageInfo packageInfo = await _packageInfo;
      // Update visible app version in the UI
      if (context.mounted) {
        setState(() {
          appVersion = packageInfo.version;
        });
      }
      logger.i('App Version: ${packageInfo.version}');

      final String? oldVersion = appSettings.appVersion;
      final String newVersion = packageInfo.version;

      // Decide whether to show the sheet. Here we show when versions differ.
      final bool shouldShow = oldVersion != null && oldVersion != newVersion;

      if (shouldShow) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            CustomBottomSheet.show(
              context,
              isDismissible: true,
              enableDrag: true,
              isScrollControlled: true,
              useRootNavigator: true,
              confirmText: LocaleKeys.close.tr(),
              onConfirm: (BuildContext context) =>
                  Navigator.of(context).maybePop(),
              widget: (BuildContext context) => const WhatsNewView(),
            );
          }
        });
      }

      // Persist the new version in app settings so the sheet won't show again
      final AppSettings updated = appSettings.copyWith(appVersion: newVersion);
      if (appServices != null) {
        await appServices.updateAppSettings(updated);
      }
    } catch (e, s) {
      logger.e('Failed to show Whats New sheet', error: e, stackTrace: s);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    AppServicesImplementation? appServices;

    // Note: package info will be awaited where we decide to show the "What's
    // New" sheet to ensure the version is available before running that logic.

    try {
      CountryHelper.getCountryCode();

      if (!(GetIt.I.isRegistered<AppServices>() &&
          GetIt.I.isRegistered<ApiBaseHelper>() &&
          GetIt.I.isRegistered<CacheBase>())) {
        AuthCache authCache = const AuthCache();
        AuthSettings? authSettings = await authCache.getAuthSettings;
        final UserToken? activeToken = authSettings?.getActiveUser;

        // Initializing base classes.
        // These classes are used by the Repository class.
        final CacheBase cacheBase = await CacheBase.getInstance();
        final ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance(
          cacheOptions: CacheOptions(
            maxStale: const Duration(minutes: 10),
            store: HiveCacheStore(
              kIsWeb
                  ? null
                  : await getTemporaryDirectory().then(
                      (Directory result) => result.path,
                    ),
            ),
            policy: CachePolicy.request,
          ),
          dio: Dio(
            BaseOptions(
              baseUrl: Env.apiUrl,
              headers: <String, String?>{
                'Accept': 'application/x.salon.v1+json',
                'Connection': 'keep-alive',
                'Authorization': activeToken?.isBlank ?? true
                    ? null
                    : AppStrings.tokenKey(activeToken?.token ?? ''),
                'Content-Type': 'application/json',
              },
            ),
          ),
        );

        logger.i('AuthSettings: $authSettings');
        logger.i('ActiveUser: $activeToken');

        if (authSettings != null) {
          if (!(activeToken?.isBlank ?? true)) {
            logger.i('Updating token...');
            apiBaseHelper.updateToken(
              AppStrings.tokenKey(activeToken?.token ?? ''),
            );

            // Update AppSettingsCache with the active user id.
            // appSettingsCache =
            //     appSettingsCache.copyWith(userId: activeToken?.token ?? '');
          } else {
            logger.i('AuthSettings: null');
          }
        } else {
          logger.i('AuthSettings: null');
        }

        final UserRepository userRepository = UserRepository(
          apiBaseHelper: apiBaseHelper,
          userId: authSettings?.activeUserId ?? '',
          salonId: authSettings?.activeSalonId ?? '',
        );
        final SalonRepository salonRepository = SalonRepository(
          apiBaseHelper: apiBaseHelper,
          userId: authSettings?.activeUserId ?? '',
          salonId: authSettings?.activeSalonId ?? '',
        );

        User? user;
        Salon? salon;
        SalonSettings? salonSettings;

        if (activeToken != null) {
          // // if token is expired, refresh the token
          // if (activeToken.isExpired) {
          //   final Either<ApiException, String> refreshedToken =
          //       await userRepository.refreshToken();
          //   refreshedToken.fold(
          //     (ApiException l) async {
          //       logger.e(
          //         'Error occurred while refreshing the token: ${l.message}',
          //       );

          //       // Close old token
          //       // Updating auth settings
          //       if (authSettings != null) {
          //         authSettings
          //                 ?.loggedUserData[authSettings?.activeUserId ?? ''] =
          //             activeToken.copyWith(
          //           isAbleToRefresh: false,
          //           lastUpdated: DateTime.now(),
          //         );

          //         authSettings =
          //             authSettings?.copyWith(isSwitchUserEnable: false);
          //         await authCache
          //             .putAuthSettings(authSettings ?? AuthSettings());
          //       }
          //     },
          //     (String r) async {
          //       logger.i('Token refreshed successfully: $r');
          //       // Update the token
          //       apiBaseHelper.updateToken(AppStrings.tokenKey(r));

          //       // Update the active user token
          //       authSettings?.loggedUserData[authSettings?.activeUserId ?? ''] =
          //           activeToken.copyWith(
          //         token: r,
          //         lastUpdated: DateTime.now(),
          //         isAbleToRefresh: true,
          //       );

          //       // Update the auth settings
          //       await authCache.putAuthSettings(authSettings!);
          //     },
          //   );
          // }

          // Get user data & salon data
          await Future.wait(<Future<bool>>[
            // Get user data & salon data
            userRepository.getCurrentUser().then(
              (Either<ApiException, Tuple2<Salon, User>> value) => value.fold(
                (ApiException l) async => userRepository.refreshToken().then(
                  (Either<ApiException, String> value) => value.fold(
                    (ApiException l) async {
                      // Close old token
                      // Updating auth settings
                      final Map<String, UserToken> authUserData =
                          Map<String, UserToken>.from(
                            authSettings!.loggedUserData,
                          );
                      authUserData[user?.id ?? '1'] = UserToken(
                        salonId: authSettings?.activeSalonId ?? '',
                        token: user?.token ?? '',
                        isAbleToRefresh: false,
                        lastUpdated: DateTime.now(),
                      );
                      authSettings = authSettings?.copyWith(
                        activeUserId: user?.id,
                        loggedUserData: authUserData,
                      );
                      await authCache.putAuthSettings(authSettings!);
                      return false;
                    },
                    (String r) async {
                      logger.i('Token refreshed successfully: $r');
                      // Update the token
                      apiBaseHelper.updateToken(AppStrings.tokenKey(r));

                      // Update the active user token
                      authSettings?.loggedUserData[authSettings?.activeUserId ??
                          ''] = activeToken.copyWith(
                        token: r,
                      );

                      // Update the auth settings
                      await authCache.putAuthSettings(authSettings!);

                      // Retry the request
                      return userRepository.getCurrentUser().then(
                        (
                          Either<ApiException, Tuple2<Salon, User>> value,
                        ) => value.fold(
                          (ApiException l) {
                            logger.e(
                              'Error occurred while loading user data: ${l.message}',
                            );
                            return false;
                          },
                          (Tuple2<Salon, User> r) {
                            salon = r.value1;
                            user = r.value2;
                            return true;
                          },
                        ),
                      );
                    },
                  ),
                ),
                (Tuple2<Salon, User> r) {
                  logger.i('User: ${r.value2}\nSalon: ${r.value1}');
                  salon = r.value1;
                  user = r.value2;
                  return true;
                },
              ),
            ),

            // Get salon settings
            salonRepository.getSalonSettings().then(
              (Either<ApiException, SalonSettings> value) => value.fold(
                (ApiException l) {
                  logger.e(
                    'Error occurred while loading salon settings: ${l.message}',
                  );
                  salonSettings = const SalonSettings();
                  return false;
                },
                (SalonSettings result) {
                  salonSettings = result;
                  return true;
                },
              ),
            ),
          ]);
        }

        appServices = AppServicesImplementation(
          cacheBase: cacheBase,
          deviceId: kIsWeb ? null : await FlutterUdid.consistentUdid,
          authSettings: authSettings,
          user: user,
          salon: salon,
          salonSettings: salonSettings,
        );

        // Set up singleton instance of
        // [ApiBaseHelper], [CacheBase], [AppServices], and [AppUpdateService].
        GetIt.I.registerSingleton<ApiBaseHelper>(apiBaseHelper);
        GetIt.I.registerSingleton<CacheBase>(cacheBase);
        GetIt.I.registerSingleton<AppServices>(appServices);

        // Register repositories
        GetIt.I.registerSingleton<PosRepository>(
          PosRepository(apiBaseHelper: apiBaseHelper),
        );
        GetIt.I.registerSingleton<ReservationRepository>(
          ReservationRepository(
            salonId: appServices.salon?.id,
            userId: appServices.user?.id,
            apiBaseHelper: apiBaseHelper,
          ),
        );
        // Register AppUpdateService if not already registered
        if (!GetIt.I.isRegistered<AppUpdateService>()) {
          GetIt.I.registerSingleton<AppUpdateService>(AppUpdateService());
        }

        // // Register the setup helper if the user is a salon owner, and the setup is not completed.
        // if ((salon?.status.isActive ?? false) &&
        //     (appServices.user?.role.isAdmin ?? false) &&
        //     (((salon?.specialists.length ?? 1) <= 1) ||
        //         (salon?.weekDays.isEmpty ?? true) ||
        //         (salon?.services.isEmpty ?? true))) {
        //   GetIt.I.registerSingleton<SetupSalonHelper>(
        //     SetupSalonHelperImpl(),
        //   );
        // }

        await GetIt.I.allReady();

        // Check for app updates after all services are ready
        if (GetIt.I.isRegistered<AppUpdateService>() && context.mounted) {
          // Use the improved update check method that handles context better
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              GetIt.I<AppUpdateService>().checkForUpdateWhenReady();
            }
          });
        }

        final UserSettingsCubit userSettingsCubit =
            GetIt.I<UserSettingsCubit>();
        AppSettings appSettings = userSettingsCubit.state.appSettings;

        // Handle "What's New" sheet in a separate method which ensures
        // package info is available before showing.
        await _maybeShowWhatsNewSheet(appServices, appSettings);
      }

      EventSender eventSender;
      if (!GetIt.I.isRegistered<EventSender>()) {
        eventSender = EventSender(
          postHogApiKey: Env.postHogApiKey,
          postHogHost: Env.postHogHost,
          flavor: flavor.name,
          deviceId: appServices?.deviceId ?? '',
          userId: appServices?.user?.id ?? '',
          currentPathGetter: () {
            final String currentPath = globalAppRouter.currentPath;
            return currentPath.split('/').last;
          },
          userProperties: <String, Object>{
            'name': appServices?.user?.name ?? '',
            'phone_number': appServices?.user?.fullPhoneNumber ?? '',
            'salon_name': appServices?.salon?.name ?? '',
            'environment': flavor.name,
          },
        );
        // Register the event sender if not already registered.
        GetIt.I.registerSingleton<EventSender>(eventSender);
      } else {
        eventSender = GetIt.I<EventSender>();
      }

      if (appServices?.salon != null && appServices?.user == null) {
        // if we have a salon but no user, we push the user to the switch account page.
        eventSender.addRouteToEvent(
          SwitchAccountRoute.name,
          properties: <String, dynamic>{
            AppStrings.salonName: appServices?.salon?.id ?? '',
            AppStrings.salonId: appServices?.salon?.id ?? '',
          },
        );
        if (!context.mounted) {
          return;
        }
        // Wait for animation to complete before navigating
        if (!context.mounted) {
          return;
        }
        context.appRouter.replace(const SwitchAccountRoute());
      } else if (widget.routeTo != null) {
        await routeToNextScreen(
          routeToOnboarding: false,
          isUserLoggedIn: appServices?.user != null,
        );
      } else {
        final UserSettingsCubit userSettingsCubit =
            GetIt.I<UserSettingsCubit>();
        AppSettings appSettings = userSettingsCubit.state.appSettings;
        final User? user = appServices?.user;

        // Show password sheet if the user not have a password.
        if (!(user?.hasPassword ?? true) && !appSettings.isPasswordSheetShown) {
          await GetIt.I<AppServices>().updateAppSettings(
            appSettings.copyWith(
              isPasswordSheetShown: user?.hasPassword ?? false,
            ),
          );
        }

        eventSender.addRouteToEvent(
          NavigationBarRoute.name,
          properties: <String, dynamic>{
            AppStrings.userId: user?.id ?? '',
            AppStrings.salonId: appServices?.salon?.id ?? '',
            AppStrings.salonName: appServices?.salon?.name ?? '',
            AppStrings.userName: user?.name ?? '',
          },
        );
        if (!context.mounted) {
          return;
        }
        // Wait for animation to complete before navigating
        if (!context.mounted) {
          return;
        }
        context.appRouter.replace(
          NavigationBarRoute(
            onInit: () {
              if (!context.mounted) {
                return;
              }

              if (appServices?.salon?.status.isSubscriptionExpired ?? false) {
                CustomBottomSheet.showSubscriptionBottomSheet(context);
              }
              // Show password sheet if the user not have a password.
              else if (!(appServices?.user?.hasPassword ?? true) &&
                  appSettings.isPasswordSheetShown) {
                final User user = appServices?.user ?? kNullUser;
                final UserRepository userRepository = UserRepository(
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  userId: user.id ?? '',
                  salonId: appServices?.salon?.id ?? '',
                );

                bool isNewPasswordVisible = false;
                bool isConfirmPasswordVisible = false;
                const EdgeInsets itemPadding = EdgeInsets.symmetric(
                  vertical: 8,
                );
                bool isLoading = false;

                if (!context.mounted) {
                  return;
                }

                CustomBottomSheet.show(
                  context,
                  title: LocaleKeys.add_password_to_your_account.tr(),
                  height: 350,
                  widget: (BuildContext sheetContext) => Center(
                    child: StatefulBuilder(
                      builder: (BuildContext context, setState) {
                        final TextTheme textTheme = context.textTheme;

                        return Form(
                          key: formKey,
                          child: Column(
                            children: <Widget>[
                              // - New password
                              Padding(
                                padding: itemPadding,
                                child: BorderlessTextField(
                                  controller: newPasswordController,
                                  isTextObscure: !isNewPasswordVisible,
                                  textInputAction: TextInputAction.next,
                                  onEditingComplete: () => FocusScope.of(
                                    context,
                                  ).requestFocus(confirmPasswordFocusNode),
                                  validator: (String? password) =>
                                      password == null ||
                                          password.length < 8 ||
                                          password.contains(RegExp(r'\s'))
                                      ? LocaleKeys
                                            .please_enter_a_password_that_is_not_less_than_8_characters
                                            .tr()
                                      : null,
                                  labelWidget: RichText(
                                    text: TextSpan(
                                      text: LocaleKeys.new_password.tr(),
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: kBlackColor900,
                                      ),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: ' *',
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: kRedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  suffixWidget: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isNewPasswordVisible =
                                            !isNewPasswordVisible;
                                      });
                                    },
                                    child: Icon(
                                      isNewPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: kBlackColor,
                                    ),
                                  ),
                                ),
                              ),

                              // - Confirm password
                              Padding(
                                padding: itemPadding,
                                child: BorderlessTextField(
                                  controller: confirmPasswordController,
                                  isTextObscure: !isConfirmPasswordVisible,
                                  focusNode: confirmPasswordFocusNode,
                                  validator: (String? password) =>
                                      password != newPasswordController.text
                                      ? LocaleKeys.passwords_do_not_match.tr()
                                      : password == null ||
                                            password.length < 8 ||
                                            password.contains(RegExp(r'\s'))
                                      ? LocaleKeys
                                            .please_enter_a_password_that_is_not_less_than_8_characters
                                            .tr()
                                      : null,
                                  labelWidget: RichText(
                                    text: TextSpan(
                                      text: LocaleKeys.confirm_password.tr(),
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: kBlackColor900,
                                      ),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: ' *',
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: kRedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  suffixWidget: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        isConfirmPasswordVisible =
                                            !isConfirmPasswordVisible;
                                      });
                                    },
                                    child: Icon(
                                      isConfirmPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: kBlackColor,
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),

                              // - Save button
                              Padding(
                                padding: itemPadding,
                                child: IndicatorButton(
                                  text: LocaleKeys.confirm_by_otp.tr(),
                                  onLoadingText: LocaleKeys.confirming.tr(),
                                  isLoading: isLoading,
                                  onPressed: () async {
                                    // Validate form
                                    if (formKey.currentState?.validate() ??
                                        false) {
                                      // Start loading
                                      setState(() => isLoading = true);

                                      // Confirm by OTP
                                      await userRepository
                                          .sendOtp(
                                            dialCode: user.dialCode ?? '',
                                            phoneNumber: user.phoneNumber ?? '',
                                          )
                                          .then((
                                            Either<
                                              ApiException,
                                              Map<String, dynamic>
                                            >
                                            value,
                                          ) {
                                            value.fold(
                                              (ApiException l) {
                                                if (context.mounted) {
                                                  CustomSnackBar.error(
                                                    context,
                                                    message: l.message,
                                                  );
                                                }
                                              },
                                              (
                                                Map<String, dynamic> data,
                                              ) async {
                                                if (context.mounted) {
                                                  context.appRouter.push(
                                                    OtpRoute(
                                                      dialCode:
                                                          user.dialCode ?? '',
                                                      phoneNumber:
                                                          user.phoneNumber ??
                                                          '',
                                                      otp:
                                                          data['otp'] ??
                                                          data['code'] ??
                                                          '',
                                                      objectId:
                                                          data['object_id'] ??
                                                          '',
                                                      verificationPurpose:
                                                          VerificationPurpose
                                                              .updatePassword,
                                                      onOtpValidated: () async {
                                                        // Update password
                                                        await userRepository
                                                            .updateUser(
                                                              userId:
                                                                  user.id ?? '',
                                                              password:
                                                                  newPasswordController
                                                                      .text,
                                                            )
                                                            .then((
                                                              Either<
                                                                ApiException,
                                                                User
                                                              >
                                                              value,
                                                            ) {
                                                              value.fold(
                                                                (
                                                                  ApiException
                                                                  l,
                                                                ) {
                                                                  if (context
                                                                      .mounted) {
                                                                    CustomSnackBar.error(
                                                                      context,
                                                                      message: l
                                                                          .message,
                                                                    );
                                                                  }
                                                                },
                                                                (User r) {
                                                                  if (context
                                                                      .mounted) {
                                                                    CustomSnackBar.successful(
                                                                      context,
                                                                      message: LocaleKeys
                                                                          .password_updated_successfully
                                                                          .tr(),
                                                                    );
                                                                    Navigator.of(
                                                                      context,
                                                                    ).pop();
                                                                  }
                                                                },
                                                              );
                                                            });
                                                        setState(
                                                          () =>
                                                              isLoading = true,
                                                        );
                                                      },
                                                    ),
                                                  );
                                                }
                                              },
                                            );
                                          });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ).then((value) async {
                  // Update app settings to prevent showing the password sheet again.
                  await GetIt.I<AppServices>().updateAppSettings(
                    appSettings.copyWith(isPasswordSheetShown: true),
                  );
                });
              }
            },
          ),
        );
      }
    } catch (e, s) {
      logger.e('Error occurred while loading data', error: e, stackTrace: s);
    }
  }

  /// Extracts the target path by removing the navigation_bar segment
  String _extractTargetPath(String path) {
    final List<String> segments = path
        .split('/')
        .where((String s) => s.isNotEmpty)
        .toList();
    segments.removeWhere(
      (String segment) => segment == DeepLinks.navigationBar,
    );
    return segments.isEmpty ? '/' : '/${segments.join('/')}';
  }

  Future<void> routeToNextScreen({
    bool routeToOnboarding = false,
    bool isUserLoggedIn = false,
  }) async {
    logger.i('Route to next screen: ${widget.routeTo}');
    final String? routeTo = widget.routeTo;

    if (GetIt.I.isRegistered<EventSender>() &&
        GetIt.I.isRegistered<AppServices>()) {
      final EventSender eventSender = GetIt.I<EventSender>();
      final AppServices appServices = GetIt.I<AppServices>();

      eventSender.addRouteToEvent(
        routeTo ?? '',
        properties: <String, dynamic>{
          AppStrings.salonId: appServices.salon?.id ?? '',
          AppStrings.userId: appServices.user?.id ?? '',
          AppStrings.salonName: appServices.salon?.name ?? '',
          AppStrings.userName: appServices.user?.name ?? '',
        },
      );
    }

    if ((routeTo?.length ?? 0) > 1) {
      if (!context.mounted) {
        return;
      }

      // Check if the route contains navigation_bar
      if (routeTo!.contains(DeepLinks.navigationBar)) {
        // Extract the actual target path without navigation_bar
        final String targetPath = _extractTargetPath(routeTo);

        logger.i('Deep link contains navigation_bar. Target path: $targetPath');

        // Initialize NavigationBar first
        context.appRouter.replace(
          NavigationBarRoute(
            onInit: () {
              logger.i('NavigationBar initialized, navigating to: $targetPath');

              if (!context.mounted) {
                return;
              }

              // Navigate to the target route after navigation bar is ready
              if (targetPath.isNotEmpty && targetPath != '/') {
                // Use a small delay to ensure NavigationBar is fully initialized
                Future.delayed(const Duration(milliseconds: 100), () {
                  if (context.mounted) {
                    final String cleanPath = targetPath;

                    logger.i('Attempting to navigate to: $cleanPath');

                    context.appRouter.navigateNamed(
                      cleanPath,
                      includePrefixMatches: true,
                      onFailure: (NavigationFailure failure) {
                        logger.e('Navigation failed: ${failure.toString()}');
                      },
                    );
                  }
                });
              }
            },
          ),
        );
      } else {
        // Direct navigation for non-navigation_bar routes
        logger.i('Direct navigation to: $routeTo');

        context.appRouter.replaceNamed(
          routeTo,
          includePrefixMatches: true,
          onFailure: (NavigationFailure failure) {
            logger.e(
              'Failed to navigate to the next screen: ${failure.toString()}',
            );
            if (context.mounted) {
              context.appRouter.replace(
                isUserLoggedIn
                    ? NavigationBarRoute() as PageRouteInfo
                    : const LoginRoute(),
              );
            }
          },
        );
      }
    } else {
      if (!context.mounted) {
        return;
      }

      context.appRouter.replace(
        isUserLoggedIn
            ? NavigationBarRoute() as PageRouteInfo
            : const LoginRoute(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final TextStyle? versionTitleStyle = textTheme.bodyMedium?.copyWith(
      color: kDarkWhiteColor500,
    );

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(14, 80, 14, 30),
        child: Stack(
          children: <Widget>[
            // App logo with animations - positioned with AlignTransition
            AnimatedBuilder(
              animation: _animationController,
              builder: (BuildContext context, Widget? child) => AlignTransition(
                alignment: _positionAnimation,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Image.asset(AppStrings.appLogo, width: 150),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom section with progress indicator and version
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 10,
                  children: <Widget>[
                    Text(LocaleKeys.app_version.tr(), style: versionTitleStyle),

                    // Version number
                    appVersion != null
                        ? Text(appVersion ?? '', style: versionTitleStyle)
                        : kEmptyWidget,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
