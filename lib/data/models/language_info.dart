import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

/// Model to hold information about a language
class LanguageInfo {
  final String code;
  final String name;
  final String countryCode;

  const LanguageInfo({
    required this.code,
    required this.name,
    required this.countryCode,
  });

  Locale get locale => Locale(code);
  String get flagEmoji => Country.parse(countryCode).flagEmoji;

  // Language configuration: Add new languages here
  static const Map<String, Map<String, dynamic>> _config =
      <String, Map<String, dynamic>>{
        'ar': <String, dynamic>{'name': 'العربية', 'country': 'SA'},
        'en': <String, dynamic>{'name': 'English', 'country': 'US'},
        'fr': <String, dynamic>{'name': 'Français', 'country': 'FR'},
        'ur': <String, dynamic>{'name': 'اردو', 'country': 'PK'},
        'tr': <String, dynamic>{'name': 'Türkçe', 'country': 'TR'},
        'tl': <String, dynamic>{'name': 'Tagalog', 'country': 'PH'},
        'ceb': <String, dynamic>{'name': 'Cebuano', 'country': 'PH'},
      };

  /// Auto-generates language list from kSupportedLocales
  static List<LanguageInfo> get availableLanguages =>
      kSupportedLocales.map((Locale locale) {
        final String code = locale.languageCode;
        final Map<String, dynamic>? config = _config[code];

        return LanguageInfo(
          code: code,
          name: config?['name'] ?? code.toUpperCase(),
          countryCode: config?['country'] ?? 'US',
        );
      }).toList();

  /// Get language info by language code
  static LanguageInfo? getByCode(String code) {
    try {
      return availableLanguages.firstWhere(
        (LanguageInfo lang) => lang.code == code,
      );
    } catch (_) {
      return null;
    }
  }

  /// Get language info for the current locale or default to Arabic
  static LanguageInfo getByCodeOrDefault(String? code) {
    if (code == null) return availableLanguages[0]; // Default to Arabic
    return getByCode(code) ?? availableLanguages[0];
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LanguageInfo &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => '$name ($code)';
}
