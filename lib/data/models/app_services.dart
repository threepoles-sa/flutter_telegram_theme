import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/cache/auth_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/salon_settings.dart';
import 'package:salon_template/data/models/temp_cache.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/models/user_token.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:url_launcher/url_launcher.dart';

/// This file contains the abstract class `AppServices` and its implementation `AppServicesImplementation`.
/// `AppServices` defines the methods and properties required for managing the application services.
/// `AppServicesImplementation` is the concrete implementation of `AppServices` and provides the actual implementation for the methods.
abstract class AppServices {
  User? user;
  Salon? salon;
  SalonSettings? salonSettings;
  AuthSettings? authSettings;
  String? deviceId;
  late AppSettingsCache appSettingsCache;
  UserPreferences userPreferences = const UserPreferences();
  AppSettings appSettings = const AppSettings(
    isSpecialistsCompleted: true,
    isServicesCompleted: true,
    isWorkingHoursCompleted: true,
  );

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

  /// Refresh token.
  Future<void> refreshToken({String? token});

  @override
  String toString() =>
      'AppServices{user: $user, currentSalon: $salon,  appSettingsCache: $appSettingsCache, appSettings: $appSettings, userPreferences: $userPreferences, salonSettings: $salonSettings}';
}

/// The concrete implementation of `AppServices`.
class AppServicesImplementation extends AppServices {
  final AuthCache _authCache = const AuthCache();

  AppServicesImplementation({
    required CacheBase cacheBase,
    String? deviceId,
    User? user,
    Salon? salon,
    AuthSettings? authSettings,
    SalonSettings? salonSettings,
  }) {
    super.deviceId = deviceId;
    super.user = user;
    super.salon = salon;
    super.authSettings = authSettings;
    super.salonSettings = salonSettings;

    appSettingsCache = AppSettingsCache(cacheBase, userId: user?.id ?? '');
    appSettings = appSettingsCache.getAppSettings(userId: user?.id);
    userPreferences = appSettingsCache.getUserPreferences(userId: user?.id);
  }

  @override
  Future<void> signIn({
    required User user,
    required VerificationPurpose verificationPurpose,
    required BuildContext context,
  }) async {
    // Updating user id in cache object
    appSettingsCache = appSettingsCache.copyWith(userId: user.id ?? '0');

    // Get user preferences
    userPreferences = appSettingsCache.getUserPreferences(userId: user.id);
    appSettings = appSettingsCache.getAppSettings(userId: user.id);

    // Update language if the current language is different from the user language
    if (userPreferences.language != context.locale.languageCode) {
      await LanguageHelper.updateLanguage(
        context: context,
        languageCode: userPreferences.language,
        updateWithCache: false,
      );
    }
    // Updating token in ApiBaseHelper
    GetIt.I<ApiBaseHelper>().updateToken(user.token ?? '');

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
            (Either<ApiException, Map<String, dynamic>> value) =>
                value.fold((ApiException l) => false, (Map<String, dynamic> r) {
              logger.i('User: $r\nSalon: $r');
              this.user = r['user'];
              salon = r['salon'];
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
                salonSettings = r;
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
        activeSalonId: salon?.id,
        loggedUserData: <String, UserToken>{
          this.user?.id ?? '1': UserToken(
            salonId: salon?.id ?? '',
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
        salonId: salon?.id ?? '',
        token: this.user?.token ?? user.token ?? '',
        isAbleToRefresh: true,
        lastUpdated: DateTime.now(),
      );

      final AuthSettings updatedAuthSettings = authSettings!.copyWith(
        activeUserId: this.user?.id,
        activeSalonId: salon?.id,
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
    // Update [authSettings]
    await updateAuthSettings(
      authSettings?.customCopyWith(
            removeActiveUserId: true,
            removeActiveSalonId: isLogoutPermanently,
            isSwitchUserEnable: !isLogoutPermanently &&
                (authSettings?.isSwitchUserEnable ?? false),
          ) ??
          AuthSettings(
            quickLoginUserPhoneNumber: authSettings?.quickLoginUserPhoneNumber,
            isQuickLoginOwner: authSettings?.isQuickLoginOwner ?? false,
            loggedUserData:
                authSettings?.loggedUserData ?? <String, UserToken>{},
            isSwitchUserEnable: !isLogoutPermanently &&
                (authSettings?.isSwitchUserEnable ?? false),
            activeSalonId:
                isLogoutPermanently ? null : authSettings?.activeSalonId,
          ),
    );

    // Remove old data
    await GetIt.I<CacheBase>().removeAllCacheData();

    // Remove token from ApiBaseHelper
    GetIt.I<ApiBaseHelper>().removeToken();

    // TODO: Send logout request to server.
    logger.i('authSettings: $authSettings');

    // Clear user data
    user = null;
    // If logout permanently, clear salon data
    isLogoutPermanently ? salon = null : null;
  }

  @override
  Future<void> updateAppSettings(AppSettings newAppSettings) async {
    // Updating in locale
    appSettings = newAppSettings;

    // Updating in cache
    await appSettingsCache.putAppSettings(appSettings);
  }

  @override
  Future<void> updateUserPreferences(UserPreferences userPreferences) async {
    this.userPreferences = userPreferences;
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
    appSettings =
        appSettings.copyWith(isSpecialistsCompleted: isSpecialistsCompleted);

    if (permanently) {
      await updateAppSettings(appSettings);
    }
  }

  @override
  Future<void> updateServicesSetupStatus({
    bool isServicesCompleted = true,
    bool permanently = false,
  }) async {
    appSettings =
        appSettings.copyWith(isServicesCompleted: isServicesCompleted);

    if (permanently) {
      await updateAppSettings(appSettings);
    }
  }

  @override
  Future<void> updateWorkingHoursSetupStatus({
    bool isWorkingHoursCompleted = true,
    bool permanently = false,
  }) async {
    appSettings =
        appSettings.copyWith(isWorkingHoursCompleted: isWorkingHoursCompleted);

    if (permanently) {
      await updateAppSettings(appSettings);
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

    switch (salon?.status ?? SalonStatus.active) {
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
          final TextTheme textTheme = context.textTheme;

          CustomBottomSheet.show(
            context,
            height: 350,
            confirmText: LocaleKeys.contact_us.tr(),
            onConfirm: () {
              launchUrl(
                Uri.parse(AppStrings.whatsappContactUrl),
                mode: LaunchMode.externalApplication,
              );
              Navigator.of(context).pop();
            },
            widget: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Warning image.
                  const Spacer(),
                  const Center(
                    child: Icon(
                      Icons.error_outline,
                      size: 80,
                      color: kOrangeColor,
                    ),
                  ),
                  const Spacer(),

                  // Title
                  Text(
                    LocaleKeys.the_subscription_has_been_expired.tr(),
                    maxLines: 3,
                    style: textTheme.headlineSmall?.copyWith(
                      color: kBlackColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  // Description
                  Text(
                    LocaleKeys.please_contact_us_to_renew_your_subscription
                        .tr(),
                    maxLines: 3,
                    style: textTheme.bodyLarge?.copyWith(
                      color: kDarkWhiteColor500,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          );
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
          final TextTheme textTheme = context.textTheme;

          CustomBottomSheet.show(
            context,
            height: 350,
            confirmText: LocaleKeys.contact_us.tr(),
            onConfirm: () {
              launchUrl(
                Uri.parse(AppStrings.whatsappContactUrl),
                mode: LaunchMode.externalApplication,
              );
              Navigator.of(context).pop();
            },
            widget: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Warning image.
                  const Spacer(),
                  const Center(
                    child: Icon(
                      Icons.error_outline,
                      size: 80,
                      color: kOrangeColor,
                    ),
                  ),
                  const Spacer(),

                  // Title
                  Text(
                    LocaleKeys.demo_mode_warning_title.tr(),
                    maxLines: 3,
                    style: textTheme.headlineSmall?.copyWith(
                      color: kBlackColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  // Description
                  Text(
                    LocaleKeys.demo_mode_warning_message.tr(),
                    maxLines: 3,
                    style: textTheme.bodyLarge?.copyWith(
                      color: kDarkWhiteColor500,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          );
        }
        break;
      default:
        break;
    }

    return isActionAccessible;
  }

  @override
  Future<void> refreshToken({String? token}) async {
    if (token != null) {
      // Updating token in ApiBaseHelper
      GetIt.I<ApiBaseHelper>().updateToken(token);

      // Updating user token
      user = user?.copyWith(token: token);

      // Updating auth settings
      final Map<String, UserToken> authUserData =
          Map<String, UserToken>.from(authSettings!.loggedUserData);
      authUserData[user?.id ?? '1'] = UserToken(
        salonId: salon?.id ?? '',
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
        salonId: salon?.id ?? '',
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
  String toString() =>
      'AppServices{user: $user, currentSalon: $salon, appSettingsCache: $appSettingsCache, appSettings: $appSettings, userPreferences: $userPreferences, salonSettings: $salonSettings}';
}
