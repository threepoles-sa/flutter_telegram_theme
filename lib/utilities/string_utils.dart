/// Returns whether a dynamic value PROBABLY
/// has the isEmpty getter/method by checking
/// standard dart types that contains it.
///
/// This is here to for the 'DRY'
bool? _isEmpty(dynamic value) {
  if (value is String) {
    return value.toString().trim().isEmpty;
  }
  if (value is Iterable || value is Map) {
    return value.isEmpty as bool?;
  }
  return false;
}

final class StringUtils {
  StringUtils._();

  /// Checks if data is null or blank (empty or only contains whitespace).
  static bool? isBlank(dynamic value) => _isEmpty(value);

  /// Capitalize each word inside string
  /// Example: your name => Your Name, your name => Your name
  static String capitalize(String value) =>
      isBlank(value)! ? value : value.split(' ').map(capitalizeFirst).join(' ');

  /// Uppercase first letter inside string and let the others lowercase
  /// Example: your name => Your name
  static String capitalizeFirst(String value) => isBlank(value)!
      ? value
      : value[0].toUpperCase() + value.substring(1).toLowerCase();

  /// Remove all whitespace inside string
  /// Example: your name => yourname
  static String removeAllWhitespace(String value) => value.replaceAll(' ', '');

  static bool hasMatch(String? value, String pattern) =>
      (value == null) ? false : RegExp(pattern).hasMatch(value);
}
