import 'package:platform_device_id_v3/platform_device_id.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

final class DeviceHelper {
  /// Returns device id.
  Future<String?> get getDeviceId async {
    final String? deviceId = await PlatformDeviceId.getDeviceId;

    if (deviceId != null && deviceId.isNotEmpty) {
      return deviceId;
    } else {
      // If device id is null or empty, generate a new one and save it to shared preferences.
      return generateDeviceId();
    }
  }

  /// Returns device id, from shared preferences.
  Future<String?> get getDeviceIdFromCache async {
    final CacheBase cache = await CacheBase.getInstance();

    if (cache.isKeyExist(AppStrings.deviceIdKey)) {
      return cache.getString(AppStrings.deviceIdKey);
    } else {
      // If device id is null or empty, generate a new one and save it to shared preferences.
      return generateDeviceId();
    }
  }

  /// Generates a new device id via [Uuid.v4()] and saves it to shared preferences.
  Future<String> generateDeviceId() async {
    final String deviceId = const Uuid().v4();
    final CacheBase cache = await CacheBase.getInstance();
    await cache.putString(AppStrings.deviceIdKey, deviceId);

    return deviceId;
  }
}
