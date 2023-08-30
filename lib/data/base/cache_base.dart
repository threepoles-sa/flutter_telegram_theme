import 'package:shared_preferences/shared_preferences.dart';

import '../cache/app_settings_cache.dart';
import '../models/app_settings.dart';

class CacheBase {
  SharedPreferences? _prefs;

  CacheBase._();

  static Future<CacheBase> instance() async {
    var instance = CacheBase._();
    await instance._load();
    return instance;
  }

  Future<void> _load() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String getString(String key) {
    return _prefs?.getString(key) ?? '';
  }

  Future<void> putString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  int getInt(String key) {
    return _prefs?.getInt(key) ?? 0;
  }

  Future<void> putInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }

  double getDouble(String key) {
    return _prefs?.getDouble(key) ?? 0.0;
  }

  Future<void> putDouble(String key, double value) async {
    await _prefs?.setDouble(key, value);
  }

  bool getBool(String key) {
    return _prefs?.getBool(key) ?? false;
  }

  Future<void> putBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  bool isKeyExist(String key) {
    return _prefs?.containsKey(key) ?? false;
  }

  Future<void> removeKey(String key) async {
    await _prefs?.remove(key);
  }

  Future<void> removeCacheData(AppSettings appSettings) async {
    // Clear all key
    await _prefs?.clear();

    // Save app settings
    await AppSettingsCache.instance()
        .then((value) => value.updateAppSettings(appSettings));
  }
}
