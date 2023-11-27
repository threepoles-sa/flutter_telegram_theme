import 'dart:convert';

import '../base/cache_base.dart';
import '../models/specialist.dart';

class SpecialistDataCache {
  final CacheBase _cacheService;

  SpecialistDataCache(this._cacheService);

  Specialist getSpecialist() {
    return Specialist.fromJson(
        jsonDecode(_cacheService.getString('specialist')));
  }

  Future<void> putSpecialist(Specialist specialist) async {
    return _cacheService.putString(
        'specialist', jsonEncode(specialist.toJson()));
  }
}
