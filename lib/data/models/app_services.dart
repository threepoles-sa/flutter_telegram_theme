import 'package:salon_template/data/models/user_preferences.dart';

import '../../constants/app_strings.dart';
import '../base/cache_base.dart';
import '../cache/app_settings_cache.dart';
import 'app_settings.dart';
import 'salon.dart';
import 'service_type.dart';
import 'specialist.dart';
import 'user.dart';

abstract class AppServices {
  User? user;
  String salonId = "";
  Salon? currentSalon;
  Specialist? currentSpecialist;
  bool isUserSpecialist = false;

  List<ServiceType> stageServices = [];

  late AppSettingsCache appSettingsCache;
  AppSettings appSettings = AppSettings();
  final UserPreferences userPreferences = const UserPreferences();

  Map<String, bool> salonSettings = {
    AppStrings.disableCustomerInfoInputKey: false,
    AppStrings.bookWithoutServiceKey: true,
  };

  Future<void> initializeAppData(bool isUSerSpecialist);

  Future<void> updateAppSettings(AppSettings newAppSettings);

  /// Method to update user object
  Future<void> signIn({required User user});

  /// Method to clear signed user
  Future<void> signOut();
}

class AppServicesImplementation extends AppServices {
  AppServicesImplementation._();

  static Future<AppServicesImplementation> init() async {
    final AppServicesImplementation instance = AppServicesImplementation._();
    await instance.loadAppSettings();

    return instance;
  }

  Future<void> loadAppSettings() async {
    appSettingsCache = await AppSettingsCache.instance(userId: user?.id ?? '');
    appSettings = appSettingsCache.getAppSettings();
  }

  @override
  Future<void> signIn({required User user}) async {
    this.user = user;

    // Updating user id in cache object
    appSettingsCache = await AppSettingsCache.instance(userId: user.id ?? '');
  }

  @override
  Future<void> signOut() async {
    // Remove old data
    final CacheBase prefs = await CacheBase.instance();
    await prefs.removeAllCacheData();
  }

  @override
  Future<void> updateAppSettings(AppSettings newAppSettings) async {
    // Updating in app service
    appSettings = newAppSettings;

    // Updating in cache
    await appSettingsCache.updateAppSettings(appSettings);
  }

  @override
  Future<void> initializeAppData(bool isUSerSpecialist) async {
    /* Load all stage services */
    // await SalonRepository.instance
    //     .getStageServices()
    //     .then((value) => value.fold((l) => null, (r) {
    //           return stageServices = r;
    //         }));

    /* Load salon data */
    // currentSalon.bindStream(SalonRepository.instance.getCurrentSalon());
    // currentSalon.listen((salonData) {
    //   // Set salon privileges
    //   salonSettings = salonData!.salonSettings!;
    //   log(salonData.toString(), name: "Salon Stream");
    // });

    /* Get app settings */
    // if (appSettings.language.isEmpty) {
    //   appSettings = appSettings.copyWith(
    //       language: Get.deviceLocale?.languageCode ?? 'ar');
    //   appSettingsCache.updateAppSettings(appSettings);
    // }

    /* Load specialist data */
    if (isUserSpecialist) {
      // currentSpecialist
      //     .bindStream(SpecialistsRepository.instance.getCurrentSpecialist());
      // currentSpecialist.listen((p0) {
      //   log(p0.toString(), name: "Specialist Stream");
      // });
    }

    // salonId = salonID;
    // await currentSalon.stream.first;
    // log("${currentSalon.value}");
  }
}
