import 'package:easy_localization/easy_localization.dart';

extension StringExtension on String {
  /// Checks if data is null or blank (empty or only contains whitespace).
  bool get isBlank => _isEmpty(this);

  /// Checks if data is not null or blank (empty or only contains whitespace).
  bool get isNotBlank => !isBlank;

  /// Capitalize each word inside string
  /// Example: your name => Your Name, your name => Your name
  String get capitalize => isBlank
      ? this
      : split(' ')
          .map(
            (String value) => value.capitalizeFirst,
          )
          .join(' ');

  /// Uppercase first letter inside string and let the others lowercase
  /// Example: your name => Your name
  String get capitalizeFirst =>
      isBlank ? this : this[0].toUpperCase() + substring(1).toLowerCase();

  /// Remove all whitespace inside string
  /// Example: your name => yourname
  String get removeAllWhitespace => replaceAll(' ', '');

  bool hasMatch(String pattern) => RegExp(pattern).hasMatch(this);

  /// Checks if the string is a valid email address.
  /// Example: yourname@gmail => false
  bool get isEmail =>
      hasMatch(r'^.+@[a-zA-Z]+\.{1}[a-zA-Z]+(\.{0,1}[a-zA-Z]+)$');

  /// Checks if [String] value is a [DateTime].
  bool get isDateTime => DateTime.tryParse(this) != null;

  /// Checks if [String] value is MD5 hash.
  bool get isMD5 => hasMatch(r'^[a-f0-9]{32}$');

  /// Checks if [String] value is SHA1 hash.
  bool get isSHA1 => hasMatch(r'^[a-f0-9]{40}$');

  /// Checks if [String] value is SHA256 hash.
  bool get isSHA256 => hasMatch(r'^[a-f0-9]{64}$');

  /// Checks if [String] value is SHA512 hash.
  bool get isSHA512 => hasMatch(r'^[a-f0-9]{128}$');

  /// Checks if [String] value is a phone number.
  bool get isPhoneNumber => hasMatch(r'^[0-9]{10,11}$');

  /// Checks if [String] value is image file.
  /// Example: image.jpg => true
  /// Example: image => false
  bool get isImage => hasMatch(r'\.(?:jpg|jpeg|png|gif|bmp|webp)$');

  /// Checks if [String] value is video file.
  /// Example: video.mp4 => true
  /// Example: video => false
  bool get isVideo => hasMatch(r'\.(?:mp4|avi|mov|wmv|flv|mkv|mpeg|mpg|3gp)$');

  String get formatPhoneNumber {
    int removeExtra = 0;

    if (length == 13) {
      // With '+'
      removeExtra++;
    } else if (length != 12) {
      // Handle invalid input length
      return this;
    }

    final String countryCode = substring(0 + removeExtra, 3 + removeExtra);
    final String areaCode = substring(3 + removeExtra, 5 + removeExtra);
    final String firstPart = substring(5 + removeExtra, 8 + removeExtra);
    final String secondPart = substring(8 + removeExtra);

    return '+$countryCode $areaCode $firstPart $secondPart';
  }

  /// Checks if [String] value is a valid [int].
  bool get isInt => hasMatch(r'^-?[0-9]+$');

  /// Converts [String] value to [int].
  int? toInt() => isInt ? int.parse(this) : null;

  /// Checks if [String] value is a valid [double].
  bool get isDouble => hasMatch(r'^-?[0-9]+(.[0-9]+)?$');

  /// Converts [String] value to [double].
  double? toDouble() => isDouble ? double.parse(this) : null;

  /// Get file name from url
  /// Example: https://www.google.com/image.jpg => image.jpg
  String get getFileNameFromUrl {
    final List<String> paths = split('/');
    return paths.last;
  }
}

extension NullStringX on String? {
  /// Checks if data is null or blank (empty or only contains whitespace).
  bool get isBlank => _isEmpty(this);

  /// Checks if data is not null or blank (empty or only contains whitespace).
  bool get isNotBlank => !isBlank;
}

/// Checks if data is null or blank (empty or only contains whitespace).
bool _isEmpty(value) {
  if (value is String) {
    return value.toString().trim().isEmpty;
  }
  if (value == null) {
    return true;
  }
  if (value is Iterable || value is Map) {
    return value.isEmpty ?? true;
  }
  return false;
}
