import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class AuthCache {
  // TODO: Implement iOS options
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_CBC_PKCS7Padding,
    ),
  );

  const AuthCache();

  Future<AuthSettings?> get getAuthSettings async {
    try {
      String? value = await _secureStorage.read(key: 'auth_settings');

      return value.isNotBlank
          ? AuthSettings.fromJson(jsonDecode(value ?? ''))
          : null;
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
      return null;
    }
  }

  Future<void> putAuthSettings(AuthSettings authSettings) async {
    try {
      return _secureStorage.write(
        key: 'auth_settings',
        value: jsonEncode(authSettings.toJson()),
      );
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
    }
  }
}
