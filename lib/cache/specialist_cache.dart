import '../models/specialist.dart';
import '../models/base/cache_base.dart';

class SpecialistDataCache {
  late CacheBase _cacheService;

  SpecialistDataCache._();

  static Future<SpecialistDataCache> instance() async {
    final instance = SpecialistDataCache._();
    instance._cacheService = await CacheBase.instance();
    return instance;
  }

  Specialist getSpecialist() {
    return Specialist.fromJson(_cacheService.getString('specialist'));
  }

  Future<void> putSpecialist(Specialist specialist) async {
    return _cacheService.putString('specialist', specialist.toJson());
  }
}
