import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../cache/app_settings_cache.dart';
import '../models/app_settings.dart';

class CacheBase {
  SharedPreferences? _prefs;

  CacheBase._();

  static Future<CacheBase> instance() async {
    final CacheBase instance = CacheBase._();
    await instance._load();
    return instance;
  }

  Future<void> _load() async => _prefs = await SharedPreferences.getInstance();

  String getString(String key) => _prefs?.getString(key) ?? '';

  Future<void> putString(String key, String value) async =>
      await _prefs?.setString(key, value);

  int getInt(String key) => _prefs?.getInt(key) ?? 0;

  Future<void> putInt(String key, int value) async =>
      await _prefs?.setInt(key, value);

  double getDouble(String key) => _prefs?.getDouble(key) ?? 0.0;

  Future<void> putDouble(String key, double value) async =>
      await _prefs?.setDouble(key, value);

  bool getBool(String key) => _prefs?.getBool(key) ?? false;

  Future<void> putBool(String key, bool value) async =>
      await _prefs?.setBool(key, value);

  Map<String, dynamic> getMap(String key) =>
      jsonDecode(_prefs?.getString(key) ?? '{}');

  Future<void> putMap(String key, Map<String, dynamic> value) async =>
      await _prefs?.setString(key, value.toString());

  bool isKeyExist(String key) => _prefs?.containsKey(key) ?? false;

  Future<void> removeKey(String key) async => await _prefs?.remove(key);

  /// Clear all key
  /// Expect quick_login_settings
  Future<void> removeAllCacheData() async {
    /*
    * Expect
    * quick_login_settings
    * */
    final String quickLoginSettings = getString('quick_login_settings');

    // Clear all key
    await _prefs?.clear();

    await putString('quick_login_settings', quickLoginSettings);
  }
}
