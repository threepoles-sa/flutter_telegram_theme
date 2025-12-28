import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:three_poles_core_app/global.dart';


class DevModeHelper {
  static const MethodChannel _channel = MethodChannel(
    'threepoles.com/dev_mode',
  );

  /// Returns true if developer mode is enabled on Android or emulator on iOS.
  static Future<bool> isDeveloperModeEnabled() async {
    try {
      if(kDebugMode) {
        logger.i('Developer mode is enabled (debug mode)');
        return false;
      }
      final bool? result = await _channel.invokeMethod<bool>('isDevMode');
      logger.i('Developer mode check result: $result');
      return result ?? false;
    } on PlatformException catch (e) {
      logger.e('Error checking developer mode', error: e);
      return false;
    }
  }
}
