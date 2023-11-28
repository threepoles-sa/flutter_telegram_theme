import 'dart:convert';

import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/quick_login_settings.dart';

class QuickLoginCache {
  final CacheBase _cacheService;

  const QuickLoginCache(this._cacheService);

  QuickLoginSettings? get getQuickLoginSettings => QuickLoginSettings.fromJson(
        jsonDecode(_cacheService.getString('quick_login_settings')),
      );

  Future<void> putQuickLoginSettings(
    QuickLoginSettings quickLoginSettings,
  ) async =>
      await _cacheService.putString(
        'quick_login_settings',
        jsonEncode(quickLoginSettings.toJson()),
      );

  Future<void> removeQuickLoginSettings() async =>
      await _cacheService.removeKey('quick_login_settings');

  bool isQuickLoginSettingsExist() =>
      _cacheService.isKeyExist('quick_login_settings');
}
