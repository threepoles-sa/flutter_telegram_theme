import 'dart:convert';

import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/switch_account_settings.dart';
import 'package:salon_template/data/models/user_preferences.dart';

class AppSettingsCache {
  final BigInt _userId;

  final CacheBase _cacheBase;

  AppSettingsCache(
    this._cacheBase, {
    BigInt? userId,
  }) : _userId = userId ?? BigInt.zero;

  AppSettingsCache copyWith({
    BigInt? userId,
  }) =>
      AppSettingsCache(
        _cacheBase,
        userId: userId ?? _userId,
      );

  bool isUserSpecialist() => _cacheBase.getBool('is_user_specialist');

  Future<void> putUserType({required bool isUserSpecialist}) async =>
      _cacheBase.putBool('is_user_specialist', isUserSpecialist);

  AppSettings getAppSettings({String? userId}) => AppSettings.fromMap(
        _cacheBase.getMap('${userId ?? _userId}-app_settings'),
      );

  Future<void> putAppSettings(
    AppSettings appSettings, {
    String? userId,
  }) async =>
      _cacheBase.putMap(
        '${userId ?? _userId}-app_settings',
        appSettings.toMap(),
      );

  AppSettings getUserPreferences({String? userId}) => AppSettings.fromMap(
        _cacheBase.getMap('${userId ?? _userId}-user_preferences'),
      );

  Future<void> putUserPreferences(
    UserPreferences userPreferences, {
    String? userId,
  }) async =>
      _cacheBase.putMap(
        '${userId ?? _userId}-user_preferences',
        userPreferences.toJson(),
      );

  SwitchAccountSettings? get getSwitchSettings {
    String value = _cacheBase.getString('switch_settings');

    return value.isNotEmpty
        ? SwitchAccountSettings.fromJson(jsonDecode(value))
        : null;
  }

  Future<void> putSwitchSettings(
    SwitchAccountSettings switchAccountSettings,
  ) async =>
      _cacheBase.putString(
        'switch_settings',
        jsonEncode(switchAccountSettings.toJson()),
      );

  Future<void> clearSwitchSettings() async =>
      _cacheBase.removeKey('switch_settings');
}
