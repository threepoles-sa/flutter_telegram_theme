import 'dart:ui';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/language_info.dart';

extension LocaleX on Locale {
  /// Check if this locale is Arabic or not.
  bool get isArabic => languageCode == 'ar';

  /// Check if this locale is English or not.
  bool get isEnglish => languageCode == 'en';

  /// Check if this locale is French or not.
  bool get isFrench => languageCode == 'fr';

  /// Check if this locale is Urdu or not.
  bool get isUrdu => languageCode == 'ur';

  /// Check if this locale is Turkish or not.
  bool get isTurkish => languageCode == 'tr';

  /// Check if this locale is Tagalog or not.
  bool get isTagalog => languageCode == 'tl';

  /// Check if this locale is Cebuano or not.
  bool get isCebuano => languageCode == 'ceb';


  /// Get the reversed locale (for backward compatibility).
  /// if the current locale is English, it will return Arabic locale otherwise it will return English locale.
  @Deprecated('Use language picker instead of toggling between two languages')
  Locale get reversedLocale => isEnglish ? kArLocale : kEnLocale;

  /// Get the LanguageInfo for this locale
  LanguageInfo? get languageInfo => LanguageInfo.getByCode(languageCode);
}
