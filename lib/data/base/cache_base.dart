import 'dart:convert';

import 'package:salon_template/constants/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// This is a cache base class that provides methods for storing and retrieving data using SharedPreferences.
final class CacheBase {
  SharedPreferences? _prefs;

  /// Private constructor for the singleton instance.
  CacheBase._();

  /// Returns the singleton instance of CacheBase.
  static Future<CacheBase> getInstance() async {
    final CacheBase instance = CacheBase._();
    await instance._load();
    return instance;
  }

  /// Initializes the SharedPreferences instance.
  Future<void> _load() async => _prefs = await SharedPreferences.getInstance();

  /// Retrieves a string value from the cache using the specified [key]. Returns an empty string if the key is not found.
  String getString(String key) =>
      _prefs?.getString(AppStrings.scopedPreferenceKey(key)) ?? '';

  /// Stores a string [value] in the cache with the specified [key].
  Future<void> putString(String key, String value) async =>
      await _prefs?.setString(AppStrings.scopedPreferenceKey(key), value);

  /// Retrieves an integer value from the cache using the specified [key]. Returns 0 if the key is not found.
  int getInt(String key) =>
      _prefs?.getInt(AppStrings.scopedPreferenceKey(key)) ?? 0;

  /// Stores an integer [value] in the cache with the specified [key].
  Future<void> putInt(String key, int value) async =>
      await _prefs?.setInt(AppStrings.scopedPreferenceKey(key), value);

  /// Retrieves a double value from the cache using the specified [key]. Returns 0.0 if the key is not found.
  double getDouble(String key) =>
      _prefs?.getDouble(AppStrings.scopedPreferenceKey(key)) ?? 0.0;

  /// Stores a double [value] in the cache with the specified [key].
  Future<void> putDouble(String key, double value) async =>
      await _prefs?.setDouble(AppStrings.scopedPreferenceKey(key), value);

  /// Retrieves a boolean value from the cache using the specified [key]. Returns false if the key is not found.
  bool getBool(String key) =>
      _prefs?.getBool(AppStrings.scopedPreferenceKey(key)) ?? false;

  /// Stores a boolean [value] in the cache with the specified [key].
  Future<void> putBool(String key, bool value) async =>
      await _prefs?.setBool(AppStrings.scopedPreferenceKey(key), value);

  /// Retrieves a map value from the cache using the specified [key]. Returns an empty map if the key is not found.
  Map<String, dynamic> getMap(String key) => json.decode(
    _prefs?.getString(AppStrings.scopedPreferenceKey(key)) ?? '{}',
  );

  /// Stores a map [value] in the cache with the specified [key].
  Future<void> putMap(String key, Map<String, dynamic> value) async =>
      await _prefs?.setString(
        AppStrings.scopedPreferenceKey(key),
        json.encode(value),
      );

  /// Checks if the cache contains the specified [key].
  bool isKeyExist(String key) =>
      _prefs?.containsKey(AppStrings.scopedPreferenceKey(key)) ?? false;

  /// Removes the specified [key] from the cache.
  Future<void> removeKey(String key) async =>
      await _prefs?.remove(AppStrings.scopedPreferenceKey(key));

  /// Save list of string to cache.
  /// [key] is the key to save the list.
  /// [list] is the list of string to save.
  Future<bool?> putStringList(String key, List<String> list) async =>
      await _prefs?.setStringList(AppStrings.scopedPreferenceKey(key), list);

  /// Retrieves a list of string from the cache using the specified [key]. Returns an empty list if the key is not found.
  /// [key] is the key to get the list.
  /// Returns a list of string.
  List<String> getStringList(String key) =>
      _prefs?.getStringList(AppStrings.scopedPreferenceKey(key)) ?? <String>[];

  /// Clear all key.
  /// Expect quick_login_settings.
  /// This method is used when the user logs out.
  ///
  Future<void> removeAllCacheData() async {
    /*
    * Except key:
    * deviceIdKey
    * */
    final String deviceId = getString(AppStrings.deviceIdKey);

    // Clear all key
    await _prefs?.clear();

    // Put back quick_login_settings and deviceIdKey
    await putString(AppStrings.deviceIdKey, deviceId);
  }
}
