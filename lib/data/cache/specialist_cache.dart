import 'dart:convert';

import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/specialist.dart';

class SpecialistDataCache {
  final CacheBase _cacheService;

  SpecialistDataCache(this._cacheService);

  Specialist getSpecialist() => Specialist.fromJson(
        jsonDecode(_cacheService.getString('specialist')),
      );

  Future<void> putSpecialist(Specialist specialist) async =>
      _cacheService.putString(
        'specialist',
        jsonEncode(specialist.toJson()),
      );
}
