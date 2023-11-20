import '../base/cache_base.dart';
import '../models/app_settings.dart';

class AppSettingsCache {
  late CacheBase _cacheService;

  AppSettingsCache._();

  static Future<AppSettingsCache> instance() async {
    final AppSettingsCache instance = AppSettingsCache._();
    instance._cacheService = await CacheBase.instance();
    return instance;
  }

  bool isUserSpecialist() => _cacheService.getBool('is_user_specialist');

  Future<void> putUserType({required bool isUserSpecialist}) async =>
      _cacheService.putBool('is_user_specialist', isUserSpecialist);

  AppSettings getAppSettings() =>
      AppSettings.fromMap(_cacheService.getMap('app_settings'));

  Future<void> updateAppSettings(AppSettings appSettings) async =>
      await _cacheService.putMap('app_settings', appSettings.toMap());
}
