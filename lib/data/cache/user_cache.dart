import 'dart:convert';

import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/user.dart';

class UserDataCache {
  final CacheBase _cacheService;

  UserDataCache(this._cacheService);

  User getSpecialist() => User.fromJson(
        jsonDecode(_cacheService.getString('user')),
      );

  Future<void> putSpecialist(User user) async =>
      _cacheService.putString(
        'user',
        jsonEncode(user.toJson()),
      );
}
