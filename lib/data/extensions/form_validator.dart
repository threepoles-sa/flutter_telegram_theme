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
  static String? email(String? value, String message) =>
      !value.isBlank && (value?.isEmail ?? false) ? message : null;
}
