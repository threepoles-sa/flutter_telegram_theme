import '../models/app_settings.dart';
import '../models/base/cache_base.dart';

class AppSettingsCache {
  late CacheBase _cacheService;

  AppSettingsCache._();

  static Future<AppSettingsCache> instance() async {
    final instance = AppSettingsCache._();
    instance._cacheService = await CacheBase.instance();
    return instance;
  }

  bool isUserSpecialist() {
    return _cacheService.getBool('is_user_specialist');
  }

  Future<void> putUserType({required bool isUserSpecialist}) async {
    return _cacheService.putBool('is_user_specialist', isUserSpecialist);
  }

  AppSettings getAppSettings() {
    return AppSettings.fromJson(_cacheService.getString('app_settings'));
  }

  Future<void> updateAppSettings(AppSettings appSettings) async {
    await _cacheService.putString('app_settings', appSettings.toJson());
  }
}
