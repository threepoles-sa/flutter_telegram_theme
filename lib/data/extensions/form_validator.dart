import 'package:intl_phone_field/countries.dart';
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
  static String? phoneNumber(
    String? value,
    Country country,
    String message,
  ) =>
      value.isBlank || value?.length != country.maxLength ? message : null;

  /// Check if password is valid.
  ///
  /// - [message] Error message.
  static String? password(String? value, String message) =>
      !value.isBlank && value!.length >= 6 && !value.contains(RegExp(r'\s'))
          ? null
          : message;

  /// Check if value is equal to another value.
  ///
  /// - [message] Error message.
  /// - [otherValue] The other value to compare with.
  /// - [value] The value to compare.
  static String? equalTo(
    String? value,
    String? otherValue,
    String message,
  ) =>
      value != otherValue ? message : null;

  /// Check if value is not equal to another value.
  ///
  /// - [message] Error message.
  /// - [otherValue] The other value to compare with.
  /// - [value] The value to compare.
  static String? notEqualTo(
    String? value,
    String? otherValue,
    String message,
  ) =>
      value == otherValue ? message : null;

  /// Check if value is less than the minimum length.
  ///
  /// - [message] Error message.
  /// - [options] Validator options.
  /// - [value] The value to compare.
  static String? minLength(
    String? value,
    ValidatorOptions options,
    String message,
  ) =>
      value.isBlank || value!.length < options.minLength! ? message : null;

  /// Check if value is greater than the maximum length.
  ///
  /// - [message] Error message.
  /// - [options] Validator options.
  /// - [value] The value to compare.
  static String? maxLength(
    String? value,
    ValidatorOptions options,
    String message,
  ) =>
      value.isBlank || value!.length > options.maxLength! ? message : null;
}

/// Validator options for the validation of the form.
///
class ValidatorOptions {
  final int? minLength;
  final int? maxLength;

  ValidatorOptions({
    this.minLength,
    this.maxLength,
  });
}
