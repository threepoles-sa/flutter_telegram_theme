import 'dart:convert';

import '../models/salon.dart';
import '../models/base/cache_base.dart';

class SalonDataCache {
  late CacheBase _cacheService;

  /// Class keys
  final String salonKey = 'salon';
  final String idKey = 'salon_id';

  SalonDataCache._();

  static Future<SalonDataCache> instance() async {
    final instance = SalonDataCache._();
    instance._cacheService = await CacheBase.instance();
    return instance;
  }

  Salon getSalon() {
    return Salon.fromJson(jsonDecode(_cacheService.getString(salonKey)));
  }

  Future<void> putSalon(Salon salon) async {
    putSalonId(salon.id ?? '');

    return _cacheService.putString(
        salonKey,
        jsonEncode(
          salon.toJson(),
        ));
  }

  bool isSalonExist() {
    return _cacheService.isKeyExist(salonKey);
  }

  bool isSalonIdExist() {
    return _cacheService.isKeyExist(idKey);
  }

  String getSalonId() {
    return _cacheService.getString(idKey);
  }

  Future<void> putSalonId(String id) async {
    return _cacheService.putString(idKey, id);
  }
}
