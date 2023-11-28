import 'dart:convert';

import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/switch_account_settings.dart';
import 'package:salon_template/data/models/user_preferences.dart';

class AppSettingsCache {
  final String _userId;

  final CacheBase _cacheService;

  AppSettingsCache(
    this._cacheService, {
    String userId = '',
  }) : _userId = userId;

  AppSettingsCache copyWith({
    String? userId,
  }) =>
      AppSettingsCache(
        _cacheService,
        userId: userId ?? _userId,
      );

  bool isUserSpecialist() => _cacheService.getBool('is_user_specialist');

  Future<void> putUserType({required bool isUserSpecialist}) async =>
      _cacheService.putBool('is_user_specialist', isUserSpecialist);

  AppSettings getAppSettings({String? userId}) => AppSettings.fromMap(
        _cacheService.getMap('${userId ?? _userId}-app_settings'),
      );

  Future<void> putAppSettings(
    AppSettings appSettings, {
    String? userId,
  }) async =>
      await _cacheService.putMap(
        '${userId ?? _userId}-app_settings',
        appSettings.toMap(),
      );

  AppSettings getUserPreferences({String? userId}) => AppSettings.fromMap(
        _cacheService.getMap('${userId ?? _userId}-user_preferences'),
      );

  Future<void> putUserPreferences(
    UserPreferences userPreferences, {
    String? userId,
  }) async =>
      await _cacheService.putMap(
        '${userId ?? _userId}-user_preferences',
        userPreferences.toJson(),
      );

  SwitchAccountSettings? get getSwitchSettings {
    String value = _cacheService.getString('switch_settings');

    return value.isNotEmpty
        ? SwitchAccountSettings.fromJson(jsonDecode(value))
        : null;
  }

  Future<void> putSwitchSettings(
    SwitchAccountSettings switchAccountSettings,
  ) async =>
      await _cacheService.putString(
        'switch_settings',
        jsonEncode(switchAccountSettings.toJson()),
      );

  Future<void> clearSwitchSettings() async =>
      await _cacheService.removeKey('switch_settings');
}
