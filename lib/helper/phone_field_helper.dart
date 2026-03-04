import 'package:flutter/services.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:salon_template/global.dart';

/// Central helper for phone number formatting and validation.
///
/// Uses the [phone_numbers_parser] package (backed by Google's libphonenumber)
/// to provide country-aware formatting and strict validation for all phone
/// number fields in the app.
class PhoneFieldHelper {
  static final bool _isValidationEnabled = flavor.isProduction;
  PhoneFieldHelper._();

  /// Maximum character length for a phone number [TextField].
  ///
  /// Set generously to 20 to accommodate formatted output with spaces, dashes,
  /// and parentheses (e.g. "(202) 555-0119" = 14 chars, "56 612 3456" = 11 chars).
  static const int maxLength = 20;

  /// Returns [TextInputFormatter]s for a phone number field.
  ///
  /// Strips non-digit characters and formats the national significant number
  /// (NSN) as the user types using country-aware formatting via
  /// [phone_numbers_parser].
  ///
  /// [isoCode] — ISO 3166-1 alpha-2 country code (e.g. `'SA'`, `'US'`).
  static List<TextInputFormatter> getFormatters(String isoCode) => [
    PhoneNsnInputFormatter(isoCode: isoCode),
  ];

  /// Validates a phone number value for the given [isoCode].
  ///
  /// [value] may contain formatting characters (spaces, dashes, parentheses)
  /// — they are stripped before validation.
  ///
  /// Returns [errorMessage] when the value is invalid or empty; `null` when valid.
  static String? validate({
    required String? value,
    required String isoCode,
    required String errorMessage,
  }) {
    // skip checks in non-production flavors so QA can type whatever they like
    if (!_isValidationEnabled) return null;

    return isValid(digitsOnly(value ?? '', isoCode), isoCode)
        ? null
        : errorMessage;
  }

  /// Returns `true` if [digits] is a valid phone number for [isoCode].
  ///
  /// [digits] should contain only numeric characters (i.e. already stripped
  /// of any formatting characters).
  static bool isValid(String digits, String isoCode) {
    // in dev/staging we bypass strict checks for easier testing
    if (!_isValidationEnabled) return true;

    // (optional) debug logging could be added here if needed
    if (digits.isEmpty) return false;
    try {
      final IsoCode iso = IsoCode.values.byName(isoCode.toUpperCase());
      return PhoneNumber.parse(digits, destinationCountry: iso).isValid();
    } catch (_) {
      return false;
    }
  }

  /// Extracts only numeric digits from [value], stripping spaces,
  /// dashes, parentheses and any other non-digit characters.
  ///
  /// When [isoCode] is provided we also perform any locale-specific
  /// normalization.  For example Saudi Arabia numbers should not start with
  /// a leading `0` so it is removed here.  Callers in cubits and helpers pass
  /// the current country code so the value stored in state is already cleaned.
  static String digitsOnly(String value, [String? isoCode]) {
    String digits = value.replaceAll(RegExp(r'\D'), '');
    if (isoCode != null && isoCode.toUpperCase() == 'SA') {
      if (digits.startsWith('0')) {
        digits = digits.substring(1);
      }
    }
    return digits;
  }

  /// Parses a full phone number string (possibly with a country code prefix)
  /// and returns the national significant number (NSN) for the given [isoCode].
  ///
  /// Falls back to the stripped digits of [fullPhoneNumber] if parsing fails.
  ///
  /// Useful when importing contacts where the full E.164 number needs to be
  /// trimmed to the local NSN before filling a phone field.
  static String extractNsn(String fullPhoneNumber, String isoCode) {
    final String digits = digitsOnly(fullPhoneNumber);
    if (digits.isEmpty) return digits;
    try {
      final IsoCode iso = IsoCode.values.byName(isoCode.toUpperCase());
      return PhoneNumber.parse(digits, destinationCountry: iso).nsn;
    } catch (_) {
      return digits;
    }
  }
}

/// A [TextInputFormatter] that formats a phone number NSN as the user types.
///
/// Non-digit characters are stripped from the raw input, then the resulting
/// digit string is formatted using [phone_numbers_parser]'s country-aware
/// `formatNsn()`. If formatting fails (e.g. while the number is still partial
/// and unrecognisable), the raw digits are kept as-is.
///
/// The cursor is always placed at the end of the formatted text, which is the
/// standard UX expectation for forward-only phone number entry.
class PhoneNsnInputFormatter extends TextInputFormatter {
  /// ISO 3166-1 alpha-2 country code (e.g. `'SA'`, `'US'`).
  final String isoCode;

  const PhoneNsnInputFormatter({required this.isoCode});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    // Saudi Arabia local numbers are not written with a leading zero; if the
    // user types one we drop it transparently as they type.
    if (isoCode.toUpperCase() == 'SA' && digits.startsWith('0')) {
      digits = digits.substring(1);
    }

    if (digits.isEmpty) {
      return newValue.copyWith(text: '');
    }

    try {
      final IsoCode iso = IsoCode.values.byName(isoCode.toUpperCase());
      final String formatted = PhoneNumber.parse(
        digits,
        destinationCountry: iso,
      ).formatNsn();

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    } catch (_) {
      // Formatting failed (e.g. partial number not yet recognisable).
      // Fall back to raw digits so the user can keep typing.
      return TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }
  }
}

class PhoneLengthLimiter extends TextInputFormatter {
  final int maxDigits;

  PhoneLengthLimiter({required this.maxDigits});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Count only the numeric digits in the new input
    int digitCount = newValue.text.replaceAll(RegExp(r'\D'), '').length;

    // If the user exceeded the max digits, reject the keystroke
    if (digitCount > maxDigits) {
      return oldValue;
    }

    return newValue;
  }
}
