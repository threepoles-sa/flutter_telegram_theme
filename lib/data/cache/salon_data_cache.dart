import 'dart:convert';

import '../base/cache_base.dart';
import '../models/salon.dart';

class SalonDataCache {
  late CacheBase _cacheService;

  /// Class keys
  final String _salonKey = 'salon';
  final String _idKey = 'salon_id';

  SalonDataCache._();

  static Future<SalonDataCache> instance() async {
    final instance = SalonDataCache._();
    instance._cacheService = await CacheBase.instance();
    return instance;
  }

  Salon getSalon() {
    return Salon.fromJson(jsonDecode(_cacheService.getString(_salonKey)));
  }

  Future<void> putSalon(Salon salon) async {
    putSalonId(salon.id ?? '');

    return _cacheService.putString(
        _salonKey,
        jsonEncode(
          salon.toJson(),
        ));
  }

  bool isSalonExist() {
    return _cacheService.isKeyExist(_salonKey);
  }

  bool isSalonIdExist() {
    return _cacheService.isKeyExist(_idKey);
  }

  String getSalonId() {
    return _cacheService.getString(_idKey);
  }

  Future<void> putSalonId(String id) async {
    return _cacheService.putString(_idKey, id);
  }
}
