import 'package:auto_size_text/auto_size_text.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/cache/auth_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/temp_cache.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/user_token.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';

/// This file contains the abstract class `AppServices` and its implementation `AppServicesImplementation`.
/// `AppServices` defines the methods and properties required for managing the application services.
/// `AppServicesImplementation` is the concrete implementation of `AppServices` and provides the actual implementation for the methods.
abstract class AppServices {
  User? user;
  Salon? _salon; // Private property
  AuthSettings? authSettings;
  String? deviceId;
  late AppSettingsCache appSettingsCache;

  /// Getter for salon
  Salon? get salon;

  /// Check if the salon is complete.
  bool get isSalonComplete;

  /// Check if the user able to complete setup process.
  ///
  bool get isAbleToCompleteSetupProcess;

  /// Updates the application settings with the provided new settings.
  /// This method also updates the settings in the cache.
  Future<void> updateAppSettings(AppSettings newAppSettings);

  /// Updates the user preferences with the provided new preferences.
  /// This method also updates the preferences in the cache.
  Future<void> updateUserPreferences(UserPreferences userPreferences);

  /// Update [authSettings] with the provided new settings.
  /// This method also updates the settings in the cache.
  Future<void> updateAuthSettings(AuthSettings newAuthSettings);

  /// Signs in the user with the provided user object.
  /// This method also updates the user data in the cache.
  /// It will update token in the ApiBaseHelper.
  /// It will also update the user data in the OneSignalService.
  /// it will also update the user data in the cache.
  Future<void> signIn({
    required User user,
    required VerificationPurpose verificationPurpose,
    required BuildContext context,
  });

  /// Signs out the current user.
  /// If [isLogoutPermanently] is true, the user will be logged out permanently, the switch user feature will be disabled. Otherwise, the user will be logged out temporarily.
  /// This method also updates the auth settings.
  Future<void> signOut({bool isLogoutPermanently = false});

  /// Update specialists setup status.
  /// - [permanently] if true the status will be updated in the cache.
  Future<void> updateSpecialistsSetupStatus({
    bool isSpecialistsCompleted = true,
    bool permanently = false,
  });

  /// Update services setup status.
  /// - [permanently] if true the status will be updated in the cache.
  Future<void> updateServicesSetupStatus({
    bool isServicesCompleted = true,
    bool permanently = false,
  });

  /// Update working hours setup status.
  /// - [permanently] if true the status will be updated in the cache.
  Future<void> updateWorkingHoursSetupStatus({
    bool isWorkingHoursCompleted = true,
    bool permanently = false,
  });

  /// Update temporary cache data.
  Future<void> updateTempCacheData(TempCache tempCache);

  /// Is function accessible?
  /// This method checks salon subscription status and demo mode status.
  /// If the subscription is inactivated, the user will not be able to use the app.
  /// If the demo mode is activated, the user will be able to use the app, but with limited features.
  /// If the function is not accessible, it will show a warning sheet, if [showSheet] is true.
  ///
  /// params:
  /// - [context] the build context.
  /// - [action] the action to check.
  /// - [showSheet] if true, it will show a warning sheet.
  ///
  bool isFunctionAccessible({
    BuildContext? context,
    FunctionAction? action,
    bool showSheet = false,
  });

  /// Update the current salon with the provided salon object.
  /// If [updateSettings] is true, it will also fetch and update salon settings.
  Future<void> updateSalon(Salon salon, {bool updateSettings = true});

  /// Refresh token.
  Future<void> refreshToken({String? token});

  /// Check the setup status.
  /// If the setup is not complete, a snackbar will be displayed to the user.
  ///
  /// - [context] the current context.
  void checkSetup({
    required BuildContext context,
    Function()? onCompleteSetup,
  });

  /// Sets the user and updates the cache and related settings.
  Future<void> setUser(User user);

  @override
  String toString() =>
      'AppServices{user: $user, currentSalon: $_salon,  appSettingsCache: $appSettingsCache}';
}

/// The concrete implementation of `AppServices`.
class AppServicesImplementation extends AppServices {
  final AuthCache _authCache = const AuthCache();
  final UserSettingsCubit userSettingsCubit;

  /// Reference to the active setup completion toast
  ToastificationItem? _activeSetupToast;

  AppServicesImplementation({
    required CacheBase cacheBase,
    String? deviceId,
    User? user,
    Salon? salon,
    AuthSettings? authSettings,
    SalonSettings? salonSettings,
  }) : userSettingsCubit = UserSettingsCubit(
          userPreferences: AppSettingsCache(cacheBase, userId: user?.id ?? '')
              .getUserPreferences(userId: user?.id),
          salonSettings: salonSettings,
          appSettings: AppSettingsCache(cacheBase, userId: user?.id ?? '')
              .getAppSettings(userId: user?.id),
        ) {
    super.deviceId = deviceId;
    super.user = user;
    super._salon = salon;
    super.authSettings = authSettings;

    appSettingsCache = AppSettingsCache(cacheBase, userId: user?.id ?? '');

    // Inject UserSettingsCubit into the service locator
    GetIt.I.registerSingleton<UserSettingsCubit>(userSettingsCubit);
  }

  @override
  Salon? get salon => _salon;

  @override
  bool get isSalonComplete => _salon?.isComplete ?? false;

  @override
  bool get isAbleToCompleteSetupProcess =>
      !isSalonComplete &&
      _salon?.status == SalonStatus.active &&
      user?.role.isAdmin == true;

  @override
  Future<void> signIn({
    required User user,
    required VerificationPurpose verificationPurpose,
    required BuildContext context,
  }) async {
    // Update user Id in EventSender
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I<EventSender>().setUserId(user.id);
    } else {
      GetIt.I.registerSingleton<EventSender>(
        EventSender(
          postHogApiKey: Env.postHogApiKey,
          postHogHost: Env.postHogHost,
          userId: user.id,
          deviceId: deviceId,
        ),
      );
    }

    // Updating user id in cache object
    appSettingsCache = appSettingsCache.copyWith(userId: user.id ?? '0');

    // Get user preferences
    final UserPreferences userPreferences =
        appSettingsCache.getUserPreferences(userId: user.id);
    userSettingsCubit.updateUserPreferences(userPreferences);
    userSettingsCubit
        .updateAppSettings(appSettingsCache.getAppSettings(userId: user.id));

    // Update language if the current language is different from the user language
    logger.i('userPreferences.language: ${userPreferences.language}\n'
        'context.languageCode: ${context.languageCode}');
    if (userPreferences.language.isNotBlank &&
        userPreferences.language != context.languageCode) {
      await LanguageHelper.updateLanguage(
        context: context,
        languageCode: userPreferences.language ?? context.languageCode,
        updateWithCache: false,
      );
    }
    // Updating token in ApiBaseHelper
    GetIt.I<ApiBaseHelper>().updateToken(AppStrings.tokenKey(user.token ?? ''));

    final UserRepository userRepository = UserRepository(
      userId: user.id,
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: '',
    );
    final SalonRepository salonRepository = SalonRepository(
      userId: user.id,
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: '',
    );

    await Future.wait(<Future<bool>>[
      // Get user data & salon data
      userRepository.getCurrentUser().then(
            (Either<ApiException, Tuple2<Salon, User>> value) =>
                value.fold((ApiException l) => false, (Tuple2<Salon, User> r) {
              logger.i('User: ${r.value1}\nSalon: ${r.value2}');
              this.user = r.value2;
              _salon = r.value1;
              return true;
            }),
          ),

      // Get salon settings
      salonRepository.getSalonSettings().then(
            (Either<ApiException, SalonSettings> value) => value.fold(
              (ApiException l) {
                logger.e(
                  'Error occurred while loading salon settings: ${l.message}',
                );
                return false;
              },
              (SalonSettings r) {
                userSettingsCubit.updateSalonSettings(r);
                return true;
              },
            ),
          ),
    ]);

    // Update user token
    this.user = this.user?.copyWith(token: user.token);

    if (authSettings == null) {
      // Create new auth settings
      final AuthSettings newAuthSettings = AuthSettings(
        activeUserId: this.user?.id,
        activeSalonId: _salon?.id,
        loggedUserData: <String, UserToken>{
          this.user?.id ?? '1': UserToken(
            salonId: _salon?.id ?? '',
            token: this.user?.token ?? user.token ?? '',
            isAbleToRefresh: true,
            lastUpdated: DateTime.now(),
          ),
        },
      );

      await updateAuthSettings(newAuthSettings);
    } else {
      // Update auth settings
      final Map<String, UserToken> authUserData =
          Map<String, UserToken>.from(authSettings!.loggedUserData);
      authUserData[user.id ?? '1'] = UserToken(
        salonId: _salon?.id ?? '',
        token: this.user?.token ?? user.token ?? '',
        isAbleToRefresh: true,
        lastUpdated: DateTime.now(),
      );

      final AuthSettings updatedAuthSettings = authSettings!.copyWith(
        activeUserId: this.user?.id,
        activeSalonId: _salon?.id,
        loggedUserData: authUserData,
        isSwitchUserEnable: (authSettings?.isSwitchUserEnable ?? false)
            ? true
            : verificationPurpose.isSwitchAccount,
      );

      logger.i('updatedAuthSettings: $updatedAuthSettings');

      await updateAuthSettings(updatedAuthSettings);
    }

    // Updating user data in app services
    OneSignalService.setUserData(phoneNumber: user.phoneNumber);
  }

  @override
  Future<void> signOut({bool isLogoutPermanently = false}) async {
    // Dismiss any active setup completion toast
    if (_activeSetupToast != null) {
      toastification.dismiss(_activeSetupToast!);
      _activeSetupToast = null;
    }

    await Future.wait(
      <Future<void>>[
        // Update [authSettings]
        updateAuthSettings(
          authSettings?.customCopyWith(
                removeActiveUserId: true,
                removeActiveSalonId: isLogoutPermanently,
                isSwitchUserEnable: !isLogoutPermanently &&
                    (authSettings?.isSwitchUserEnable ?? false),
              ) ??
              AuthSettings(
                quickLoginUserPhoneNumber:
                    !kIsWeb ? authSettings?.quickLoginUserPhoneNumber : null,
                isQuickLoginOwner:
                    !kIsWeb ? authSettings?.isQuickLoginOwner ?? false : false,
                loggedUserData:
                    authSettings?.loggedUserData ?? <String, UserToken>{},
                isSwitchUserEnable: !isLogoutPermanently &&
                    (authSettings?.isSwitchUserEnable ?? false),
                activeSalonId:
                    isLogoutPermanently ? null : authSettings?.activeSalonId,
              ),
        ),

        // Remove old data
        GetIt.I<CacheBase>().removeAllCacheData(),

        // Clear all Hive boxes data
        _clearAllHiveBoxes(),

        // Send logout request to the server
        UserRepository(
          userId: user?.id ?? '',
          apiBaseHelper: GetIt.I<ApiBaseHelper>(),
          salonId: _salon?.id ?? '',
        ).logout().then(
              (Either<ApiException, void> value) => flavor.isProduction
                  ? null
                  : value.fold(
                      (ApiException l) {
                        toastification.show(
                          type: ToastificationType.error,
                          title: Text(
                              'Error occurred while logging out: ${l.message}'),
                        );
                      },
                      (r) {
                        toastification.show(
                          type: ToastificationType.success,
                          title: const Text('Logged out successfully'),
                        );
                      },
                    ),
            ),
      ],
    );

    // Remove token from ApiBaseHelper
    GetIt.I<ApiBaseHelper>().removeToken();

    // Clear EventSender user ID
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I<EventSender>().setUserId(null);
    }

    // TODO: Send logout request to server.
    logger.i('authSettings: $authSettings');

    // Clear user data
    user = null;
    // If logout permanently, clear salon data
    isLogoutPermanently ? _salon = null : null;
  }

  @override
  Future<void> updateAppSettings(AppSettings newAppSettings) async {
    userSettingsCubit.updateAppSettings(newAppSettings);
    await appSettingsCache.putAppSettings(newAppSettings);
  }

  @override
  Future<void> updateUserPreferences(UserPreferences userPreferences) async {
    userSettingsCubit.updateUserPreferences(userPreferences);
    await appSettingsCache.putUserPreferences(userPreferences);
  }

  @override
  Future<void> updateAuthSettings(AuthSettings newAuthSettings) async {
    authSettings = newAuthSettings;
    await _authCache.putAuthSettings(newAuthSettings);
  }

  @override
  Future<void> updateSpecialistsSetupStatus({
    bool isSpecialistsCompleted = true,
    bool permanently = false,
  }) async {
    final AppSettings updatedSettings = userSettingsCubit.state.appSettings
        .copyWith(isSpecialistsCompleted: isSpecialistsCompleted);
    userSettingsCubit.updateAppSettings(updatedSettings);

    if (permanently) {
      await updateAppSettings(updatedSettings);
    }
  }

  @override
  Future<void> updateServicesSetupStatus({
    bool isServicesCompleted = true,
    bool permanently = false,
  }) async {
    final AppSettings updatedSettings = userSettingsCubit.state.appSettings
        .copyWith(isServicesCompleted: isServicesCompleted);
    userSettingsCubit.updateAppSettings(updatedSettings);

    if (permanently) {
      await updateAppSettings(updatedSettings);
    }
  }

  @override
  Future<void> updateWorkingHoursSetupStatus({
    bool isWorkingHoursCompleted = true,
    bool permanently = false,
  }) async {
    final AppSettings updatedSettings = userSettingsCubit.state.appSettings
        .copyWith(isWorkingHoursCompleted: isWorkingHoursCompleted);
    userSettingsCubit.updateAppSettings(updatedSettings);

    if (permanently) {
      await updateAppSettings(updatedSettings);
    }
  }

  @override
  Future<void> updateTempCacheData(TempCache tempCache) async =>
      appSettingsCache.putTempCache(tempCache.toMap());

  @override
  bool isFunctionAccessible({
    BuildContext? context,
    FunctionAction? action,
    bool showSheet = false,
  }) {
    bool isActionAccessible = true;

    switch (_salon?.status ?? SalonStatus.active) {
      case SalonStatus.active:
        isActionAccessible = true;
        break;
      case SalonStatus.suspended:
        isActionAccessible = false;
        break;

      case SalonStatus.subscriptionExpired:
        isActionAccessible = false;

        // Show subscription expired sheet
        if (!isActionAccessible && context != null && showSheet) {
          CustomBottomSheet.showSubscriptionBottomSheet(context);
        }
        break;

      case SalonStatus.demo:
        switch (action) {
          case FunctionAction.addReservation:
            if (appSettingsCache.getReservationList().length >= 5) {
              isActionAccessible = false;
            }
            break;
          case FunctionAction.addPurchase:
            if (appSettingsCache.getPurchasesList().length >= 5) {
              isActionAccessible = false;
            }
            break;
          case FunctionAction.other:
            isActionAccessible = false;
            break;
          case FunctionAction.localAction:
            isActionAccessible = true;
            break;
          default:
            break;
        }
        // Show demo mode sheet
        if (!isActionAccessible && context != null && showSheet) {
          CustomBottomSheet.showDemoBottomSheet(context);
        }
        break;
      case SalonStatus.inactive:
        isActionAccessible = false;
        // Show inactive mode sheet
        if (!isActionAccessible && context != null && showSheet) {
          CustomBottomSheet.showInactiveBottomSheet(context);
        }
        break;
    }

    return isActionAccessible;
  }

  @override
  Future<void> refreshToken({String? token}) async {
    if (token != null) {
      // Updating token in ApiBaseHelper
      GetIt.I<ApiBaseHelper>().updateToken(AppStrings.tokenKey(token));

      // Updating user token
      user = user?.copyWith(token: token);

      // Updating auth settings
      final Map<String, UserToken> authUserData =
          Map<String, UserToken>.from(authSettings!.loggedUserData);
      authUserData[user?.id ?? '1'] = UserToken(
        salonId: _salon?.id ?? '',
        token: token,
        isAbleToRefresh: true,
        lastUpdated: DateTime.now(),
      );

      final AuthSettings updatedAuthSettings = authSettings!.copyWith(
        activeUserId: user?.id,
        loggedUserData: authUserData,
      );
      await updateAuthSettings(updatedAuthSettings);
    } else {
      // Updating auth settings
      final Map<String, UserToken> authUserData =
          Map<String, UserToken>.from(authSettings!.loggedUserData);
      authUserData[user?.id ?? '1'] = UserToken(
        salonId: _salon?.id ?? '',
        token: user?.token ?? '',
        isAbleToRefresh: false,
        lastUpdated: DateTime.now(),
      );

      final AuthSettings updatedAuthSettings = authSettings!.copyWith(
        activeUserId: user?.id,
        loggedUserData: authUserData,
      );
      await updateAuthSettings(updatedAuthSettings);
    }
  }

  @override
  Future<void> updateSalon(Salon salon, {bool updateSettings = false}) async {
    // Update salon property
    _salon = salon;

    // Update salon ID in auth settings if it exists
    if (authSettings != null) {
      final String? userId = user?.id;
      if (userId != null) {
        final Map<String, UserToken> authUserData =
            Map<String, UserToken>.from(authSettings!.loggedUserData);

        if (authUserData.containsKey(userId)) {
          // Update salon ID for the current user
          final UserToken userToken = authUserData[userId]!;
          authUserData[userId] = userToken.copyWith(salonId: salon.id ?? '');

          // Update auth settings
          await updateAuthSettings(
            authSettings!.copyWith(
              activeSalonId: salon.id,
              loggedUserData: authUserData,
            ),
          );
        }
      }
    }

    // Update salon settings if required
    if (updateSettings) {
      final SalonRepository salonRepository = SalonRepository(
        userId: user?.id ?? '',
        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
        salonId: salon.id ?? '',
      );

      // Get and update salon settings
      final Either<ApiException, SalonSettings> result =
          await salonRepository.getSalonSettings();

      result.fold(
        (ApiException exception) {
          logger.e(
            'Error occurred while loading salon settings: ${exception.message}',
          );
        },
        (SalonSettings settings) {
          userSettingsCubit.updateSalonSettings(settings);
        },
      );
    }
  }

  @override
  void checkSetup({
    required BuildContext context,
    Function()? onCompleteSetup,
  }) {
    if (_salon == null) {
      return;
    }

    // If all the setup is completed, return.
    if (!isAbleToCompleteSetupProcess) {
      return;
    }

    // final double progressPercentage = (isSpecialistsCompleted ? 1 : 0) +
    //     (isServicesCompleted ? 1 : 0) +
    //     (isWorkingHoursCompleted ? 1 : 0);
    final double progressPercentage = (salon!.hasServices ? 1 : 0) +
        (salon!.hasSpecialists ? 1 : 0) +
        (salon!.hasWeekDays ? 1 : 0);

    final TextTheme textTheme = context.textTheme;

    // Dismiss any existing setup completion toast before showing a new one
    if (_activeSetupToast != null) {
      toastification.dismiss(_activeSetupToast!);
      _activeSetupToast = null;
    }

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

                  // startSpecialistSetup = !isSpecialistsCompleted;
                  // startServicesSetup = !isServicesCompleted;
                  // startOpeningHoursSetup = !isWorkingHoursCompleted;

                  if (snackBar != null) {
                    toastification.dismiss(snackBar);
                    _activeSetupToast = null;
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

    // Store reference to the active toast so it can be dismissed during logout
    _activeSetupToast = snackBar;
  }

  @override
  Future<void> setUser(User user) async {
    this.user = user;

    // Update user ID in cache
    appSettingsCache = appSettingsCache.copyWith(userId: user.id ?? '0');

    // Update user preferences and app settings
    final UserPreferences userPreferences =
        appSettingsCache.getUserPreferences(userId: user.id);
    userSettingsCubit.updateUserPreferences(userPreferences);
    userSettingsCubit
        .updateAppSettings(appSettingsCache.getAppSettings(userId: user.id));

    // Update token in ApiBaseHelper
    if (user.token.isNotBlank) {
      GetIt.I<ApiBaseHelper>()
          .updateToken(AppStrings.tokenKey(user.token ?? ''));
    }

    // Update OneSignal user data
    OneSignalService.setUserData(phoneNumber: user.phoneNumber);
  }

  /// Clear all Hive boxes data during logout
  Future<void> _clearAllHiveBoxes() async {
    try {
      final List<String> boxNames = <String>[
        AppStrings.userBoxName,
        AppStrings.salonBoxName,
        AppStrings.salonSettingsBoxName,
        AppStrings.reservationsBoxName,
        AppStrings.clientsBoxName,
        AppStrings.usersBoxName,
        AppStrings.servicesBoxName,
        AppStrings.servicesPackagesBoxName,
        AppStrings.purchasesBoxName,
        AppStrings.suppliersBoxName,
        AppStrings.contractsBoxName,
        AppStrings.incentivesBoxName,
        AppStrings.financialReportBoxName,
        AppStrings.usersPurchasesBoxName,
        AppStrings.usersGeneralReportsBoxName,
        AppStrings.workingHoursBoxName,
      ];

      for (final String boxName in boxNames) {
        try {
          await Hive.deleteBoxFromDisk(boxName);
        } catch (e) {
          try {
            if (Hive.isBoxOpen(boxName)) {
              final dynamic box = Hive.box(boxName);
              if (box is BoxBase) {
                await box.clear();
              }
            } else {
              final Box<dynamic> box = await Hive.openBox<dynamic>(boxName);
              await box.clear();
              await box.close();
            }
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  @override
  String toString() =>
      'AppServices{user: $user, currentSalon: $_salon, appSettingsCache: $appSettingsCache}';
}
