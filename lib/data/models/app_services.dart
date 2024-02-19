import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/period.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/reservation_week_day.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/service_type.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/services/one_signal_service.dart';

/// This file contains the abstract class `AppServices` and its implementation `AppServicesImplementation`.
/// `AppServices` defines the methods and properties required for managing the application services.
/// `AppServicesImplementation` is the concrete implementation of `AppServices` and provides the actual implementation for the methods.
abstract class AppServices {
  User? user;
  Salon? salon;
  AuthSettings? authSettings;
  String? deviceId;

  /// Available services on the platform.
  List<ServiceType> stageServices = <ServiceType>[
    const ServiceType(id: 'id1', arName: 'خدمة1', enName: 'service1'),
    const ServiceType(id: 'id2', arName: 'خدمة2', enName: 'service2'),
    const ServiceType(id: 'id3', arName: 'خدمة3', enName: 'service3'),
    const ServiceType(id: 'id4', arName: 'خدمة4', enName: 'service4'),
    const ServiceType(id: 'id5', arName: 'خدمة5', enName: 'service5'),
    const ServiceType(id: 'id6', arName: 'خدمة6', enName: 'service6'),
  ];
  late AppSettingsCache appSettingsCache;
  AppSettings appSettings = AppSettings(
    isSpecialistsCompleted: true,
    isServicesCompleted: true,
    isWorkingHoursCompleted: true,
  );
  UserPreferences userPreferences = const UserPreferences();
  Map<String, bool> salonSettings = <String, bool>{
    AppStrings.disableCustomerInfoInputKey: false,
    AppStrings.bookWithoutServiceKey: true,
  };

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

  @override
  String toString() =>
      'AppServices{user: $user, currentSalon: $salon, stageServices: $stageServices, appSettingsCache: $appSettingsCache, appSettings: $appSettings, userPreferences: $userPreferences, salonSettings: $salonSettings}';
}

/// The concrete implementation of `AppServices`.
class AppServicesImplementation extends AppServices {
  AppServicesImplementation({
    required CacheBase cacheBase,
    String? deviceId,
    User? user,
    Salon? salon,
    AuthSettings? authSettings,
  }) {
    super.deviceId = deviceId;
    super.user = user;
    super.salon = salon;
    super.authSettings = authSettings;

    appSettingsCache = AppSettingsCache(cacheBase, userId: user?.id ?? '');
    appSettings = appSettingsCache.getAppSettings();

    // TODO: Remove this in production
    // super.user = const User(
    //   id: '2',
    //   name: 'Test User',
    //   phoneNumber: '1234567890',
    //   isSpecialist: false,
    // );
    super.salon = Salon(
      name: 'صالون',
      imagePath:
          'https://img.freepik.com/free-vector/document-vector-colorful-design_341269-1262.jpg',
      isAvailable: true,
      phoneNumber: '966123456789',
      placeGeometry: PlaceGeometry(
        geohash: 'th3jp9h3pjz7',
        latitude: 24.7908525,
        longitude: 46.7419865,
      ),
      specialists: <String>[],
      weekDays: <WeekDay>[
        WeekDay(
          index: 0,
          name: 'sunday',
          periods: <Period>[
            Period(
              from: DateTime(2021, 1, 1, 8, 30),
              to: DateTime(2021, 1, 1, 13, 30),
            ),
            Period(
              from: DateTime(2021, 1, 1, 15, 30),
              to: DateTime(2021, 1, 1, 20, 30),
            ),
          ],
        ),
        WeekDay(
          index: 1,
          name: 'monday',
          periods: <Period>[
            Period(
              from: DateTime(2021, 1, 1, 8, 30),
              to: DateTime(2021, 1, 1, 13, 30),
            ),
            Period(
              from: DateTime(2021, 1, 1, 15, 30),
              to: DateTime(2021, 1, 1, 20, 30),
            ),
          ],
        ),
        WeekDay(
          index: 2,
          name: 'tuesday',
          periods: <Period>[
            Period(
              from: DateTime(2021, 1, 1, 8, 30),
              to: DateTime(2021, 1, 1, 13, 30),
            ),
            Period(
              from: DateTime(2021, 1, 1, 15, 30),
              to: DateTime(2021, 1, 1, 20, 30),
            ),
          ],
        ),
        WeekDay(
          index: 3,
          name: 'wednesday',
          periods: <Period>[
            Period(
              from: DateTime(2021, 1, 1, 8, 30),
              to: DateTime(2021, 1, 1, 13, 30),
            ),
            Period(
              from: DateTime(2021, 1, 1, 15, 30),
              to: DateTime(2021, 1, 1, 20, 30),
            ),
          ],
        ),
        WeekDay(
          index: 4,
          name: 'thursday',
          periods: <Period>[
            Period(
              from: DateTime(2021, 1, 1, 8, 30),
              to: DateTime(2021, 1, 1, 13, 30),
            ),
            Period(
              from: DateTime(2021, 1, 1, 15, 30),
              to: DateTime(2021, 1, 1, 20, 30),
            ),
          ],
        ),
        WeekDay(
          index: 5,
          name: 'friday',
          periods: <Period>[
            Period(
              from: DateTime(2021, 1, 1, 8, 30),
              to: DateTime(2021, 1, 1, 13, 30),
            ),
            Period(
              from: DateTime(2021, 1, 1, 15, 30),
              to: DateTime(2021, 1, 1, 20, 30),
            ),
          ],
        ),
        WeekDay(
          index: 6,
          name: 'saturday',
          periods: <Period>[
            Period(
              from: DateTime(2021, 1, 1, 8, 30),
              to: DateTime(2021, 1, 1, 13, 30),
            ),
            Period(
              from: DateTime(2021, 1, 1, 15, 30),
              to: DateTime(2021, 1, 1, 20, 30),
            ),
          ],
        ),
      ],
      reservationWeekDays: <ReservationWeekDay>[],
      commercialRegisterUrl:
          'https://img.freepik.com/free-vector/document-vector-colorful-design_341269-1262.jpg',
      lastOrder: 0,
      isUserSetup: false,
    );
  }

  @override
  Future<void> signIn({required User user}) async {
    this.user = user;

    // Updating user id in cache object
    appSettingsCache = appSettingsCache.copyWith(userId: user.id ?? '1');

    // Save user data in cache

    // Updating user data in app services
    OneSignalService.setUserData(phoneNumber: user.phoneNumber);
  }

  @override
  Future<void> signOut() async {
    // Remove old data
    await GetIt.I<CacheBase>().removeAllCacheData();

    // Remove token from ApiBaseHelper
    GetIt.I<ApiBaseHelper>().removeToken();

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
    appSettingsCache.putUserPreferences(userPreferences);
  }

  @override
  Future<void> updateAuthSettings(AuthSettings newAuthSettings) async {
    authSettings = newAuthSettings;
    appSettingsCache.putAuthSettings(newAuthSettings);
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
  String toString() =>
      'AppServices{user: $user, currentSalon: $salon, stageServices: $stageServices, appSettingsCache: $appSettingsCache, appSettings: $appSettings, userPreferences: $userPreferences, salonSettings: $salonSettings}';
}
