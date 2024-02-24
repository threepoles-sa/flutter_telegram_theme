import 'package:salon_template/data/extensions/string_extension.dart';

class FormValidator {
  FormValidator._();

  /// Check if field is empty.
  ///
  /// - [message] Error message.
  static String? required(String? value, String message) =>
      value.isBlank ? message : null;

  /// Check if email is valid.
  ///
  /// - [message] Error message.
  static String? email(
    String? value,
    String message,
  ) =>
      (value ?? '').isEmail ? null : message;

  /// Check if phone number is valid.
  ///
  /// - [message] Error message.
  static String? phoneNumber(String? value, String message) =>
      value.isBlank || value?.length != 9 ? message : null;

  /// Check if password is valid.
  ///
  /// - [message] Error message.
  static String? password(String? value, String message) =>
      !value.isBlank && value!.length >= 6 && !value.contains(RegExp(r'\s'))
          ? message
          : null;
}
