import 'package:salon_template/utilities/string_utils.dart';

extension StringExtension on String {
  /// capitalize the String
  String get capitalize => StringUtils.capitalize(this);

  /// Capitalize the first letter of the String
  String get capitalizeFirst => StringUtils.capitalizeFirst(this);

  /// remove all whitespace from the String
  String get removeAllWhitespace => StringUtils.removeAllWhitespace(this);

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
}
