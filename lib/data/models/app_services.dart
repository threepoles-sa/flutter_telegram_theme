import 'package:dartz/dartz.dart';
import 'package:event_tracker/data/analytics_provider.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/cache/auth_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/services/event_providers/mixpanel_provider.dart';
import 'package:salon_template/services/event_providers/posthog_provider.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:salon_template/services/quick_actions_service.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/permission.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/temp_cache.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/user_token.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';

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

  void updateSetupProgress({
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
  });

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

  /// Check if user has a specific permission
  bool hasPermission(Object? permissionOrKey);

  /// Check if user has any of the provided permissions
  bool hasAnyPermission(Iterable<Object?> permissionOrKeys);

  /// Check if user has all of the provided permissions
  bool hasAllPermissions(Iterable<Object?> permissionOrKeys);

  /// Update the current salon with the provided salon object.
  /// If [updateSettings] is true, it will also fetch and update salon settings.
  Future<void> updateSalon(Salon salon, {bool updateSettings = true});

  /// Set the active salon id for API header and persist it in `authSettings`.
  /// Passing `null` will remove the header and clear the active salon id.
  Future<void> setActiveSalonId(String? salonId);

  /// Refresh token.
  Future<void> refreshToken({String? token});

  /// Sets the user and updates the cache and related settings.
  Future<void> setUser(User user);

  /// Re-fetches current user and active salon from backend and refreshes app state.
  Future<Either<ApiException, Tuple2<Salon?, User>>> requestCurrentUser();

  @override
  String toString() =>
      'AppServices{user: $user, currentSalon: $_salon,  appSettingsCache: $appSettingsCache}';
}

/// The concrete implementation of `AppServices`.
class AppServicesImplementation extends AppServices {
  final AuthCache _authCache = const AuthCache();
  final UserSettingsCubit userSettingsCubit;

  AppServicesImplementation({
    required CacheBase cacheBase,
    String? deviceId,
    User? user,
    Salon? salon,
    AuthSettings? authSettings,
    SalonSettings? salonSettings,
  }) : userSettingsCubit = UserSettingsCubit(
         userPreferences: AppSettingsCache(
           cacheBase,
           userId: user?.id ?? '',
         ).getUserPreferences(userId: user?.id),
         salonSettings: salonSettings,
         appSettings: AppSettingsCache(
           cacheBase,
           userId: user?.id ?? '',
         ).getAppSettings(userId: user?.id),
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
      user?.roles.any((UserRole r) => r.isAdmin) == true;

  @override
  void updateSetupProgress({
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
  }) {
    if (isSpecialistsCompleted != null) {
      updateSpecialistsSetupStatus(
        isSpecialistsCompleted: isSpecialistsCompleted,
        permanently: true,
      );
    }

    if (isServicesCompleted != null) {
      updateServicesSetupStatus(
        isServicesCompleted: isServicesCompleted,
        permanently: true,
      );
    }

    if (isWorkingHoursCompleted != null) {
      updateWorkingHoursSetupStatus(
        isWorkingHoursCompleted: isWorkingHoursCompleted,
        permanently: true,
      );
    }

    if (GetIt.I.isRegistered<BaseViewCubit>()) {
      final BaseViewCubit baseViewCubit = GetIt.I<BaseViewCubit>();

      if (isSpecialistsCompleted ?? false) {
        baseViewCubit.finishSpecialistSetup();
      }
      if (isServicesCompleted ?? false) {
        baseViewCubit.finishServicesSetup();
      }
      if (isWorkingHoursCompleted ?? false) {
        baseViewCubit.finishWorkingHoursSetup();
      }
    }

    GetIt.I.getSafe<ListsCubit>()?.checkSalonSetupStatus(
      isSpecialistsCompleted: isSpecialistsCompleted,
      isServicesCompleted: isServicesCompleted,
      isWorkingHoursCompleted: isWorkingHoursCompleted,
    );
  }

  @override
  Future<void> signIn({
    required User user,
    required VerificationPurpose verificationPurpose,
    required BuildContext context,
  }) async {
    // Update user Id in EventSender — profile properties (name, phone) are set
    // AFTER getCurrentUser() resolves to avoid sending empty/null values.
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I<EventSender>().setUserId(user.id);
    } else {
      GetIt.I.registerSingleton<EventSender>(
        EventSender(
          providers: <AnalyticsProvider>[
            MixpanelProvider(token: Env.mixpanelToken),
            PostHogProvider(
              apiKey: Env.postHogApiKey,
              host: Env.postHogHost,
              debug: kDebugMode,
            ),
          ],
          flavor: flavor.name,
          userId: user.id,
          currentPathGetter: () {
            final String currentPath = globalAppRouter.currentPath;
            return currentPath.split('/').last;
          },
        ),
      );
    }

    // Updating user id in cache object
    appSettingsCache = appSettingsCache.copyWith(userId: user.id ?? '0');

    // Get user preferences
    final UserPreferences userPreferences = appSettingsCache.getUserPreferences(
      userId: user.id,
    );
    userSettingsCubit.updateUserPreferences(userPreferences);
    userSettingsCubit.updateAppSettings(
      appSettingsCache.getAppSettings(userId: user.id),
    );

    // Update language if the current language is different from the user language
    logger.i(
      'userPreferences.language: ${userPreferences.language}\n'
      'context.languageCode: ${context.languageCode}',
    );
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
        (
          Either<ApiException, Tuple2<Salon?, User>> value,
        ) => value.fold((ApiException l) => false, (Tuple2<Salon?, User> r) {
          logger.i('User: ${r.value1}\nSalon: ${r.value2}');
          this.user = r.value2;
          _salon = r.value1;

          // Now that we have real user data, update profile properties in EventSender.
          if (GetIt.I.isRegistered<EventSender>()) {
            final String? resolvedSalonName = _salon?.name;
            final String resolvedPhone = r.value2.fullPhoneNumber;
            GetIt.I<EventSender>().setUserId(
              r.value2.id,
              userProperties: <String, Object>{
                if (resolvedSalonName != null) 'salon_name': resolvedSalonName,
                if (r.value2.name.isNotEmpty) 'name': r.value2.name,
                if (resolvedPhone.isNotEmpty) 'phone_number': resolvedPhone,
                'environment': flavor.name,
              },
            );
          }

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

    // Ensure TimezoneConfig reflects the signed-in user's salon
    _ensureTimezoneConfigForCountry(_salon?.countryCode);

    // Update X-Salon-Id header + authSettings via centralized API
    await setActiveSalonId(_salon?.id);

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
      final Map<String, UserToken> authUserData = Map<String, UserToken>.from(
        authSettings!.loggedUserData,
      );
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

    // Initialize Quick Actions for home screen shortcuts
    QuickActionsService.instance.initialize();
  }

  @override
  Future<void> signOut({bool isLogoutPermanently = false}) async {
    logger.i(
      'Signing out user: ${user?.id}, isLogoutPermanently: $isLogoutPermanently',
    );
    final NearpayHelper? nearpayHelper = GetIt.I.getSafe<NearpayHelper>();

    await Future.wait(<Future<void>>[
      // Clear quick actions
      QuickActionsService.instance.clearShortcuts(),

      // Update [authSettings]
      updateAuthSettings(
        authSettings?.customCopyWith(
              removeActiveUserId: true,
              removeActiveSalonId: isLogoutPermanently,
              nearpayUuid: isLogoutPermanently
                  ? <String, String>{}
                  : authSettings?.nearpayUuid,
              isSwitchUserEnable:
                  !isLogoutPermanently &&
                  (authSettings?.isSwitchUserEnable ?? false),
            ) ??
            AuthSettings(
              quickLoginUserPhoneNumber: !kIsWeb
                  ? authSettings?.quickLoginUserPhoneNumber
                  : null,
              isQuickLoginOwner: !kIsWeb
                  ? authSettings?.isQuickLoginOwner ?? false
                  : false,
              loggedUserData:
                  authSettings?.loggedUserData ?? <String, UserToken>{},
              isSwitchUserEnable:
                  !isLogoutPermanently &&
                  (authSettings?.isSwitchUserEnable ?? false),
              activeSalonId: isLogoutPermanently
                  ? null
                  : authSettings?.activeSalonId,
              nearpayUuid: isLogoutPermanently
                  ? <String, String>{}
                  : authSettings?.nearpayUuid ?? <String, String>{},
            ),
      ),

      // Remove old data
      GetIt.I<CacheBase>().removeAllCacheData(),

      // Clear all Hive boxes data
      _clearAllHiveBoxes(),

      // Send logout request to the server
      if (isLogoutPermanently)
        UserRepository(
          userId: user?.id ?? '',
          apiBaseHelper: GetIt.I<ApiBaseHelper>(),
          salonId: _salon?.id ?? '',
        ).logout(),

      // Logout from NearPay SDK
      if (isLogoutPermanently)
        if (nearpayHelper != null) nearpayHelper.logout(),
    ]);

    // Clear all refresh flags
    if (GetIt.I.isRegistered<RefreshManager>()) {
      GetIt.I<RefreshManager>().clearAll();
    }

    // Clear all refresh flags
    if (GetIt.I.isRegistered<RefreshManager>()) {
      GetIt.I<RefreshManager>().clearAll();
    }

    // Remove token from ApiBaseHelper on permanent logout
    if (isLogoutPermanently) {
      GetIt.I<ApiBaseHelper>().removeToken();
    }

    // Always clear X-Salon-Id header and persist removal in AuthSettings when signing out.
    // This prevents a stale salon id from remaining after sign-out.
    await setActiveSalonId(null);

    // Clear EventSender user ID
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I<EventSender>().setUserId(null);
    }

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
  Future<void> setActiveSalonId(String? salonId) async {
    // Update ApiBaseHelper header (defensive)
    try {
      GetIt.I<ApiBaseHelper>().setHeader(AppStrings.xSalonIdHeader, salonId);
    } catch (_) {
      // ignore if ApiBaseHelper isn't registered
    }

    // Update in-memory authSettings and persist
    if (authSettings == null) {
      final AuthSettings newAuth = AuthSettings(activeSalonId: salonId);
      await updateAuthSettings(newAuth);
      return;
    }

    final Map<String, UserToken> authUserData = Map<String, UserToken>.from(
      authSettings!.loggedUserData,
    );

    // Update the UserToken entry for the user identified as the "active user"
    // in authSettings (preferred). Also update the in-memory current user id
    // token entry if present and different. This ensures the token's salonId
    // remains in sync with activeSalonId everywhere.
    final String? authActiveUserId = authSettings!.activeUserId;
    final String? currentUserId = user?.id;

    if (authActiveUserId != null &&
        authActiveUserId.isNotEmpty &&
        authUserData.containsKey(authActiveUserId)) {
      authUserData[authActiveUserId] = authUserData[authActiveUserId]!.copyWith(
        salonId: salonId ?? '',
      );
    }

    if (currentUserId != null &&
        currentUserId.isNotEmpty &&
        currentUserId != authActiveUserId &&
        authUserData.containsKey(currentUserId)) {
      authUserData[currentUserId] = authUserData[currentUserId]!.copyWith(
        salonId: salonId ?? '',
      );
    }

    logger.i(
      'Updating active salon id to: $salonId in auth settings (authActiveUserId: $authActiveUserId, currentUserId: $currentUserId)',
    );

    final AuthSettings updated = authSettings!.copyWith(
      activeSalonId: salonId,
      loggedUserData: authUserData,
    );

    await updateAuthSettings(updated);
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
      case SalonStatus.inactive:
        isActionAccessible = false;
        // Show inactive mode sheet
        if (!isActionAccessible && context != null && showSheet) {
          CustomBottomSheet.showInactiveBottomSheet(context);
        }
        break;
      case SalonStatus.uncompleted:
        isActionAccessible = false;
        break;
      case SalonStatus.onboardingIncompleteBeforeReg:
        isActionAccessible = false;
        break;
      case SalonStatus.onboardingIncompleteAfterReg:
        isActionAccessible = false;
        break;
    }

    return isActionAccessible;
  }

  @override
  bool hasPermission(Object? permissionOrKey) {
    if (user == null) return false;

    if (permissionOrKey is PermissionKey) {
      return user!.permissions.contains(permissionOrKey);
    } else if (permissionOrKey is String) {
      return user!.hasPermission(permissionOrKey);
    }
    return false;
  }

  @override
  bool hasAnyPermission(Iterable<Object?> permissionOrKeys) {
    if (user == null) return false;

    for (final Object? permission in permissionOrKeys) {
      if (hasPermission(permission)) return true;
    }
    return false;
  }

  @override
  bool hasAllPermissions(Iterable<Object?> permissionOrKeys) {
    if (user == null) return false;

    for (final Object? permission in permissionOrKeys) {
      if (!hasPermission(permission)) return false;
    }
    return true;
  }

  @override
  Future<void> refreshToken({String? token}) async {
    if (token != null) {
      // Updating token in ApiBaseHelper
      GetIt.I<ApiBaseHelper>().updateToken(AppStrings.tokenKey(token));

      // Updating user token
      user = user?.copyWith(token: token);

      // Updating auth settings
      final Map<String, UserToken> authUserData = Map<String, UserToken>.from(
        authSettings!.loggedUserData,
      );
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
      final Map<String, UserToken> authUserData = Map<String, UserToken>.from(
        authSettings!.loggedUserData,
      );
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

  void _ensureTimezoneConfigForCountry(String? countryCode) {
    try {
      final String defaultCountryCode = countryCode?.toUpperCase() ?? 'SA';
      final Map<String, String> mergedMap = TimezoneConfig().effectiveMap;
      final String defaultTimezone =
          mergedMap[defaultCountryCode] ?? TimezoneConfig().defaultTimezone;
      final TimezoneConfig newConfig = TimezoneConfig(
        defaultCountryCode: defaultCountryCode,
        defaultTimezone: defaultTimezone,
        countryToTimezoneMap: mergedMap,
      );

      final bool shouldUpdate =
          !GetIt.I.isRegistered<TimezoneConfig>() ||
          GetIt.I<TimezoneConfig>().defaultCountryCode.toUpperCase() !=
              newConfig.defaultCountryCode.toUpperCase() ||
          GetIt.I<TimezoneConfig>().defaultTimezone !=
              newConfig.defaultTimezone;

      if (shouldUpdate) {
        if (GetIt.I.isRegistered<TimezoneConfig>()) {
          GetIt.I.unregister<TimezoneConfig>();
        }
        GetIt.I.registerSingleton<TimezoneConfig>(newConfig);
      }
    } catch (_) {
      // ignore
    }
  }

  @override
  Future<void> updateSalon(Salon salon, {bool updateSettings = false}) async {
    salon = EnvManagementService.instance.applySalon(salon);

    // Update salon property
    _salon = salon;

    // Only update activeSalonId / header when:
    //   1. activeSalonId is not yet set (first login / onboarding), OR
    //   2. The incoming salon matches the one already marked active (safe refresh).
    // Never overwrite an explicitly-selected branch ID with a different value
    // from a routine salon-data refresh or a stale/wrong API response.
    final String? currentActiveSalonId = authSettings?.activeSalonId;
    final bool salonIdIsValid = (salon.id ?? '').isNotEmpty;
    if (salonIdIsValid &&
        (currentActiveSalonId == null ||
            currentActiveSalonId.isEmpty ||
            currentActiveSalonId == salon.id)) {
      await setActiveSalonId(salon.id);
    }
    // If the salon id differs from activeSalonId we still ensure the header
    // reflects the authoritative activeSalonId (not the refreshed salon).
    else if (currentActiveSalonId != null && currentActiveSalonId.isNotEmpty) {
      try {
        GetIt.I<ApiBaseHelper>().setHeader(
          AppStrings.xSalonIdHeader,
          currentActiveSalonId,
        );
      } catch (_) {}
    }

    // Ensure TimezoneConfig reflects the updated salon
    _ensureTimezoneConfigForCountry(salon.countryCode);

    // Update BaseView and Lists setup status so UI reflects the salon state
    try {
      updateSetupProgress(
        isSpecialistsCompleted: salon.hasSpecialists,
        isServicesCompleted: salon.hasServices,
        isWorkingHoursCompleted: salon.hasWeekDays,
      );
    } catch (_) {
      // defensive: ignore if cubits aren't registered yet
    }

    // Update salon settings if required
    if (updateSettings) {
      final SalonRepository salonRepository = SalonRepository(
        userId: user?.id ?? '',
        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
        salonId: salon.id ?? '',
      );

      // Get and update salon settings
      final Either<ApiException, SalonSettings> result = await salonRepository
          .getSalonSettings();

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
  Future<void> setUser(User user) async {
    this.user = EnvManagementService.instance.applyUser(user);

    // Update user ID in cache
    appSettingsCache = appSettingsCache.copyWith(userId: this.user?.id ?? '0');

    // Update user preferences and app settings
    final UserPreferences userPreferences = appSettingsCache.getUserPreferences(
      userId: this.user?.id,
    );
    userSettingsCubit.updateUserPreferences(userPreferences);
    userSettingsCubit.updateAppSettings(
      appSettingsCache.getAppSettings(userId: this.user?.id),
    );

    // Update token in ApiBaseHelper
    if (this.user?.token.isNotBlank ?? false) {
      GetIt.I<ApiBaseHelper>().updateToken(
        AppStrings.tokenKey(this.user?.token ?? ''),
      );
    }

    // Update OneSignal user data
    OneSignalService.setUserData(phoneNumber: this.user?.phoneNumber);
  }

  @override
  Future<Either<ApiException, Tuple2<Salon?, User>>>
  requestCurrentUser() async {
    final String? previousActiveUserId = authSettings?.activeUserId;
    final String? previousActiveSalonId = authSettings?.activeSalonId;

    final UserRepository userRepository = UserRepository(
      userId: user?.id ?? '',
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      salonId: _salon?.id ?? '',
    );

    final Either<ApiException, Tuple2<Salon?, User>> result =
        await userRepository.getCurrentUser();

    // Extract either the error or the refreshed data so we can act on 401.
    ApiException? apiError;
    Tuple2<Salon?, User>? refreshedData;
    result.fold(
      (ApiException l) => apiError = l,
      (Tuple2<Salon?, User> r) => refreshedData = r,
    );

    if (apiError != null) {
      // If /auth/me indicates unauthenticated, clear active salon id from
      // header + persisted AuthSettings so we don't keep a stale salon id.
      if (apiError!.statusNumber == 401) {
        await setActiveSalonId(null);
        try {
          GetIt.I<ApiBaseHelper>().removeToken();
        } catch (_) {}
      }

      return Left(apiError!);
    }

    final Tuple2<Salon?, User> data = refreshedData!;
    logger.i(
      'requestCurrentUser Refreshed User: ${data.value2}\nRefreshed Salon: ${data.value1}',
    );

    await setUser(data.value2);

    final String currentUserId = data.value2.id ?? '';
    final String? fetchedSalonId = data.value1?.id;

    // Keep AuthSettings + UserToken compatible with the fetched current user.
    // This is critical for upgraded apps where active user/salon may have
    // stale persisted values from an older app version.
    if (currentUserId.isNotEmpty) {
      final Map<String, UserToken> authUserData = Map<String, UserToken>.from(
        authSettings?.loggedUserData ?? <String, UserToken>{},
      );

      final UserToken? existingUserToken = authUserData[currentUserId];
      authUserData[currentUserId] =
          (existingUserToken ??
                  UserToken(
                    salonId: '',
                    token: data.value2.token ?? '',
                    isAbleToRefresh: true,
                    lastUpdated: DateTime.now(),
                  ))
              .copyWith(
                token: data.value2.token ?? existingUserToken?.token ?? '',
                // Keep salonId in the token aligned with authoritative active salon.
                // If backend returned a salon for this user, prefer it.
                salonId: (fetchedSalonId?.isNotEmpty ?? false)
                    ? fetchedSalonId!
                    : (existingUserToken?.salonId ??
                          previousActiveSalonId ??
                          ''),
                isAbleToRefresh: true,
                lastUpdated: DateTime.now(),
              );

      final AuthSettings baseAuthSettings =
          authSettings ?? AuthSettings(loggedUserData: <String, UserToken>{});

      await updateAuthSettings(
        baseAuthSettings.copyWith(
          activeUserId: currentUserId,
          // Keep activeSalonId unchanged unless we have a fresh salon id.
          activeSalonId: (fetchedSalonId?.isNotEmpty ?? false)
              ? fetchedSalonId
              : previousActiveSalonId,
          loggedUserData: authUserData,
        ),
      );
    }

    if (data.value1 != null) {
      await updateSalon(data.value1!, updateSettings: true);

      // If current user changed, enforce the fetched salon as active for this
      // user to avoid using a stale salon id from another account.
      final bool didActiveUserChange =
          previousActiveUserId != null &&
          previousActiveUserId.isNotEmpty &&
          previousActiveUserId != currentUserId;
      if ((data.value1?.id ?? '').isNotEmpty && didActiveUserChange) {
        await setActiveSalonId(data.value1!.id);
      }
    } else {
      _salon = null;
      // Do NOT clear activeSalonId here for ordinary API hiccups — clearing
      // is performed above only when the user is proven unauthenticated.
      if (authSettings != null) {
        await updateAuthSettings(
          authSettings!.copyWith(activeUserId: data.value2.id),
        );
      }
    }

    return Right(Tuple2<Salon?, User>(data.value1, data.value2));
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
        // Module config storage used by `ShareekStoreDataService`
        AppStrings.moduleConfigStorageBoxName,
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
