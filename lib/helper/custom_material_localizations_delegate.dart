import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// A custom Material localizations delegate that provides fallback support
/// for locales that don't have official Flutter Material translations.
///
/// This delegate allows unsupported locales like Cebuano (ceb) and Tagalog (tl)
/// to fall back to English Material localizations instead of throwing errors.
class FallbackMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Only handle locales that are NOT supported by GlobalMaterialLocalizations
    // Check if the locale is one of the unsupported ones
    const List<String> unsupportedLocales = <String>['ceb'];
    return unsupportedLocales.contains(locale.languageCode);
  }

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    // Fallback to English for unsupported locales
    return GlobalMaterialLocalizations.delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(FallbackMaterialLocalizationsDelegate old) => false;
}

/// A custom Cupertino localizations delegate that provides fallback support
/// for locales that don't have official Flutter Cupertino translations.
class FallbackCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Only handle locales that are NOT supported by GlobalCupertinoLocalizations
    const List<String> unsupportedLocales = <String>['ceb'];
    return unsupportedLocales.contains(locale.languageCode);
  }

  @override
  Future<CupertinoLocalizations> load(Locale locale) async {
    // Fallback to English for unsupported locales
    return GlobalCupertinoLocalizations.delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(FallbackCupertinoLocalizationsDelegate old) => false;
}

/// A custom Widgets localizations delegate that provides fallback support
/// for locales that don't have official Flutter Widget translations.
class FallbackWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const FallbackWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Only handle locales that are NOT supported by GlobalWidgetsLocalizations
    const List<String> unsupportedLocales = <String>['ceb'];
    return unsupportedLocales.contains(locale.languageCode);
  }

  @override
  Future<WidgetsLocalizations> load(Locale locale) async {
    // Fallback to English for unsupported locales
    return GlobalWidgetsLocalizations.delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(FallbackWidgetsLocalizationsDelegate old) => false;
}
