import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:module_config/module_config.dart';
import 'package:salon_template/constants/app_strings.dart';

/// ShareekMobile implementation of [StoreDataService]
/// Uses Hive for persistent storage
class ShareekStoreDataService extends StoreDataService {
  static const String _boxName = AppStrings.moduleConfigStorageBoxName;
  Box? _box;

  Future<Box> _getBox() async {
    if (_box != null && _box!.isOpen) {
      return _box!;
    }

    if (!Hive.isBoxOpen(_boxName)) {
      _box = await Hive.openBox(_boxName);
    } else {
      _box = Hive.box(_boxName);
    }

    return _box!;
  }

  @override
  Future<void> save(String key, dynamic value) async {
    final box = await _getBox();
    await box.put(key, value);
  }

  @override
  Future<T?> get<T>(String key) async {
    final box = await _getBox();
    final value = box.get(key);
    return value as T?;
  }

  @override
  Future<void> delete(String key) async {
    final box = await _getBox();
    await box.delete(key);
  }

  @override
  Future<void> clear() async {
    final box = await _getBox();
    await box.clear();
  }
}
