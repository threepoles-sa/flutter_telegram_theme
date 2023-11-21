import 'dart:convert';

import '../base/cache_base.dart';
import '../models/quick_login_settings.dart';

class QuickLoginCache {
  late CacheBase _cacheService;

  QuickLoginCache._();

  static Future<QuickLoginCache> instance() async {
    final instance = QuickLoginCache._();
    instance._cacheService = await CacheBase.instance();
    return instance;
  }

  QuickLoginSettings? get getQuickLoginSettings => QuickLoginSettings.fromJson(
      jsonDecode(_cacheService.getString('quick_login_settings')));

  Future<void> putQuickLoginSettings(
          QuickLoginSettings quickLoginSettings) async =>
      await _cacheService.putString(
          'quick_login_settings', jsonEncode(quickLoginSettings.toJson()));

  Future<void> removeQuickLoginSettings() async =>
      await _cacheService.removeKey('quick_login_settings');

  bool isQuickLoginSettingsExist() =>
      _cacheService.isKeyExist('quick_login_settings');
}
