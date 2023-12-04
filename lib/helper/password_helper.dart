import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

class PasswordHelper {
  PasswordHelper._();

  static String encryptPasswordSha256(String password) {
    List<int> bytes = utf8.encode(password);
    Digest encryptedText = sha256.convert(bytes);
    return encryptedText.toString();
  }

  static bool isPasswordMatch({
    required String encryptedPassword,
    required String password,
  }) {
    List<int> bytes = utf8.encode(password);
    Digest encryptedText = sha256.convert(bytes);
    return encryptedPassword == encryptedText.toString();
  }

  static String generateUniqueTextIdentifier() {
    const Uuid uuid = Uuid();
    String uniqueId = uuid.v4();
    int timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$uniqueId-$timestamp';
  }
}
