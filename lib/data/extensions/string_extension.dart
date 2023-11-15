extension StringExtension on String {
  String get formatPhoneNumber {
    int removeExtra = 0;

    if (length == 13) {
      // With '+'
      removeExtra++;
    } else if (length != 12) {
      // Handle invalid input length
      return this;
    }

    final countryCode = substring(0 + removeExtra, 3 + removeExtra);
    final areaCode = substring(3 + removeExtra, 5 + removeExtra);
    final firstPart = substring(5 + removeExtra, 8 + removeExtra);
    final secondPart = substring(8 + removeExtra);

    return '+$countryCode $areaCode $firstPart $secondPart';
  }
}
