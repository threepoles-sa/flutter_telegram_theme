import 'dart:ui';

import 'package:salon_template/constants/app_constants.dart';

extension LocaleX on Locale{
  /// Check if this locale is Arabic or not.
  bool get isArabic => languageCode == 'ar';

  /// Check if this locale is English or not.
  bool get isEnglish => languageCode == 'en';

  /// Get the reversed locale.
  /// if the current locale is English, it will return Arabic locale otherwise it will return English locale.
  Locale get reversedLocale => isEnglish ?   kArLocale : kEnLocale;
}