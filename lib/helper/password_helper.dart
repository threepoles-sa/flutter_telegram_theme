import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

final class PasswordHelper {
  PasswordHelper._();

  /// Encrypts the password using SHA256 algorithm.
  ///
  static String encryptPasswordSha256(String password) {
    List<int> bytes = utf8.encode(password);
    Digest encryptedText = sha256.convert(bytes);
    return encryptedText.toString();
  }

  /// Checks if the password matches the encrypted password.
  ///
  /// parameters:
  /// - [encryptedPassword] is required and specifies the encrypted password.
  /// - [password] is required and specifies the password to be checked.
  ///
  static bool isPasswordMatch({
    required String encryptedPassword,
    required String password,
  }) {
    List<int> bytes = utf8.encode(password);
    Digest encryptedText = sha256.convert(bytes);
    return encryptedPassword == encryptedText.toString();
  }

  /// Generates a unique text identifier, via UUID v4 and timestamp.
  ///
  static String generateUniqueTextIdentifier() {
    const Uuid uuid = Uuid();
    String uniqueId = uuid.v4();
    int timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$uniqueId-$timestamp';
  }
}
