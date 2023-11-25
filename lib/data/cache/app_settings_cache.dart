import 'dart:convert';

import 'package:salon_template/data/models/user_preferences.dart';

import '../base/cache_base.dart';
import '../models/app_settings.dart';
import '../models/switch_account_settings.dart';

class AppSettingsCache {
  late final String _userId;

  late final CacheBase _cacheService;

  AppSettingsCache._({required String userId}) {
    _userId = userId;
  }

  static Future<AppSettingsCache> instance({String userId = ''}) async {
    final AppSettingsCache instance = AppSettingsCache._(userId: userId);
    instance._cacheService = await CacheBase.instance();
    return instance;
  }

  bool isUserSpecialist() => _cacheService.getBool('is_user_specialist');

  Future<void> putUserType({required bool isUserSpecialist}) async =>
      _cacheService.putBool('is_user_specialist', isUserSpecialist);

  AppSettings getAppSettings({String? userId}) => AppSettings.fromMap(
      _cacheService.getMap('${userId ?? _userId}-app_settings'));

  Future<void> updateAppSettings(AppSettings appSettings,
          {String? userId}) async =>
      await _cacheService.putMap(
          '${userId ?? _userId}-app_settings', appSettings.toMap());

  AppSettings getUserPreferences({String? userId}) => AppSettings.fromMap(
      _cacheService.getMap('${userId ?? _userId}-user_preferences'));

  Future<void> updateUserPreferences(UserPreferences userPreferences,
          {String? userId}) async =>
      await _cacheService.putMap(
          '${userId ?? _userId}-user_preferences', userPreferences.toJson());

  SwitchAccountSettings? get getSwitchSettings {
    String value = _cacheService.getString('switch_settings');

    return value.isNotEmpty
        ? SwitchAccountSettings.fromJson(jsonDecode(value))
        : null;
  }

  Future<void> putSwitchSettings(
          SwitchAccountSettings switchAccountSettings) async =>
      await _cacheService.putString(
          'switch_settings', jsonEncode(switchAccountSettings.toJson()));

  Future<void> clearSwitchSettings() async =>
      await _cacheService.removeKey('switch_settings');
}
