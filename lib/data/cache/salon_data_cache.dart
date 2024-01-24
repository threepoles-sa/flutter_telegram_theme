import 'dart:convert';

import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/salon.dart';

class SalonDataCache {
  final CacheBase _cacheService;

  /// Class keys
  final String _salonKey = 'salon';
  final String _idKey = 'salon_id';

  const SalonDataCache(this._cacheService);

  Salon getSalon() =>
      Salon.fromJson(jsonDecode(_cacheService.getString(_salonKey)));

  Future<void> putSalon(Salon salon) async {
    putSalonId(salon.id ?? BigInt.zero);

    return _cacheService.putString(
      _salonKey,
      jsonEncode(
        salon.toJson(),
      ),
    );
  }

  bool isSalonExist() => _cacheService.isKeyExist(_salonKey);

  bool isSalonIdExist() => _cacheService.isKeyExist(_idKey);

  BigInt getSalonId() => BigInt.parse(_cacheService.getString(_idKey));

  Future<void> putSalonId(BigInt id) async =>
      _cacheService.putString(_idKey, id.toString());
}
