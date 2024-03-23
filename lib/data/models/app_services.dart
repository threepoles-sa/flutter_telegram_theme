import 'package:auto_size_text/auto_size_text.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/salon_settings.dart';
import 'package:salon_template/data/models/temp_cache.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/snack_bar/app_snack_bar.dart';
import 'package:salon_template/services/one_signal_service.dart';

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
  AppSettings appSettings = const AppSettings(
    isSpecialistsCompleted: true,
    isServicesCompleted: true,
    isWorkingHoursCompleted: true,
  );
  UserPreferences userPreferences = const UserPreferences();

  /// Initializes the application data.
  Future<void> initializeAppData(bool isUserSpecialist);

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
  Future<void> signIn({required User user});

  /// Signs out the current user.
  Future<void> signOut();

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

  /// Is subscription activated?
  ///
  /// If the subscription is inactivated, the user will not be able to use the app.
  /// If the subscription is activated, the user will be able to use the app.
  bool isSubscriptionActivated({BuildContext? context});

  /// Refresh token.
  Future<void> refreshToken(String token);

  @override
  String toString() =>
      'AppServices{user: $user, currentSalon: $salon,  appSettingsCache: $appSettingsCache, appSettings: $appSettings, userPreferences: $userPreferences, salonSettings: $salonSettings}';
}

/// The concrete implementation of `AppServices`.
class AppServicesImplementation extends AppServices {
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
  }) async {
    // Updating user id in cache object
    appSettingsCache = appSettingsCache.copyWith(userId: user.id ?? '0');

    // Get user preferences
    userPreferences = appSettingsCache.getUserPreferences(userId: user.id);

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
    //
    // // Get user data & salon data
    // await userRepository.getCurrentUser().then(
    //       (Either<ApiException, Map<String, dynamic>> value) =>
    //           value.fold((ApiException l) => null, (Map<String, dynamic> r) {
    //         salon = r['salon'];
    //         this.user = r['user'];
    //       }),
    //     );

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
        loggedUserData: <String, String>{
          this.user?.id ?? '1': this.user?.token ?? user.token ?? '',
        },
      );

      await updateAuthSettings(newAuthSettings);
    } else {
      final Map<String, String> users =
          Map<String, String>.from(authSettings!.loggedUserData);
      users[user.id ?? '1'] = this.user?.token ?? user.token ?? '';

      final AuthSettings updatedAuthSettings = authSettings!.copyWith(
        activeUserId: this.user?.id,
        loggedUserData: users,
      );

      await updateAuthSettings(updatedAuthSettings);
    }

    // Updating user data in app services
    OneSignalService.setUserData(phoneNumber: user.phoneNumber);
  }

  @override
  Future<void> signOut() async {
    // Update [authSettings]
    await updateAuthSettings(
      AuthSettings(
        quickLoginUserId: authSettings?.quickLoginUserId,
        loggedUserData: authSettings?.loggedUserData ?? <String, String>{},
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
    salon = null;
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
    await appSettingsCache.putAuthSettings(newAuthSettings);
  }

  @override
  Future<void> initializeAppData(bool isUserSpecialist) async {
    /* Load specialist data */
    if (isUserSpecialist) {
      // currentSpecialist
      //     .bindStream(SpecialistsRepository.instance.getCurrentSpecialist());
      // currentSpecialist.listen((p0) {
      //   log(p0.toString(), name: "Specialist Stream");
      // });
    }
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
  bool isSubscriptionActivated({BuildContext? context}) {
    // final bool isActivated = (salon?.status?.isActive ?? false) &&
    //     (salon?.subscription?.isActive ?? false);
    final bool isSubscriptionActive = salon?.subscription?.isActive ?? false;

    // Show subscription expired dialog
    if (!isSubscriptionActive && context != null) {
      final TextTheme textTheme = context.textTheme;
      SnackbarController? snackBar;

      snackBar = GetSnackBar(
        context: context,
        messageText: Row(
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
                      LocaleKeys.the_subscription_has_been_expired.tr(),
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
                      LocaleKeys.please_contact_us_to_renew_your_subscription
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
                snackBar?.close();
              },
              child: RichText(
                text: TextSpan(
                  children: <InlineSpan>[
                    const WidgetSpan(
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(end: 8),
                        child: Icon(
                          Icons.call_outlined,
                          color: kPrimaryColor,
                        ),
                      ),
                    ),
                    TextSpan(
                      text: LocaleKeys.contact_us.tr(),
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
        snackPosition: SnackPosition.top,
        backgroundColor: kWhiteColor100,
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(16),
        borderColor: kWhiteColor200,
        borderRadius: 12,
        duration: const Duration(seconds: 10),
      ).show();
    }
    return isSubscriptionActive;
  }

  @override
  Future<void> refreshToken(String token) async {
    // Updating token in ApiBaseHelper
    GetIt.I<ApiBaseHelper>().updateToken(token);

    // Updating user token
    user = user?.copyWith(token: token);

    // Updating auth settings

    final Map<String, String> users =
        Map<String, String>.from(authSettings!.loggedUserData);
    users[user?.id ?? '1'] = user?.token ?? '';

    final AuthSettings updatedAuthSettings = authSettings!.copyWith(
      activeUserId: user?.id,
      loggedUserData: users,
    );

    await updateAuthSettings(updatedAuthSettings);
  }

  @override
  String toString() =>
      'AppServices{user: $user, currentSalon: $salon, appSettingsCache: $appSettingsCache, appSettings: $appSettings, userPreferences: $userPreferences, salonSettings: $salonSettings}';
}
