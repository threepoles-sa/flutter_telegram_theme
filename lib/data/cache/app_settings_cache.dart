import 'dart:convert';

import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/user_preferences.dart';

class AppSettingsCache {
  final String _userId;

  final CacheBase _cacheBase;

  AppSettingsCache(
    this._cacheBase, {
    String? userId,
  }) : _userId = userId ?? '';

  AppSettingsCache copyWith({
    String? userId,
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

  UserPreferences getUserPreferences({String? userId}) =>
      UserPreferences.fromMap(
        _cacheBase.getMap('${userId ?? _userId}-user_preferences'),
      );

  Future<void> putUserPreferences(
    UserPreferences userPreferences, {
    String? userId,
  }) async =>
      _cacheBase.putMap(
        '${userId ?? _userId}-user_preferences',
        userPreferences.toMap(),
      );

  AuthSettings? get getAuthSettings {
    String value = _cacheBase.getString('auth_settings');

    return value.isNotEmpty ? AuthSettings.fromJson(jsonDecode(value)) : null;
  }

  Future<void> putAuthSettings(
    AuthSettings authSettings,
  ) async =>
      _cacheBase.putString(
        'auth_settings',
        jsonEncode(authSettings.toJson()),
      );

  Future<Map<String, dynamic>> getUsersTokens() async =>
      _cacheBase.getMap('users_tokens');

  Future<void> putUsersTokens(Map<String, dynamic> tokens) async =>
      _cacheBase.putMap('users_tokens', tokens);

  Future<void> clearSwitchSettings() async =>
      _cacheBase.removeKey('switch_settings');
}
