import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:salon_template/constants/app_strings.dart';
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

  String get _storageKey => AppStrings.scopedPreferenceKey('auth_settings');

  Future<AuthSettings?> get getAuthSettings async {
    try {
      String? value = await _secureStorage.read(key: _storageKey);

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
        key: _storageKey,
        value: jsonEncode(authSettings.toJson()),
      );
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
    }
  }

  Future<void> clearAuthSettings() async {
    try {
      await _secureStorage.delete(key: _storageKey);
    } catch (e, stackTrace) {
      Sentry.captureException(e, stackTrace: stackTrace);
    }
  }
}
