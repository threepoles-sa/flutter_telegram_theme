import 'package:flutter/material.dart';

extension BuildContextX on BuildContext {
  ThemeData get appTheme => Theme.of(this);

  MediaQueryData get mediaQuery => MediaQuery.of(this);

  Locale get locale => Localizations.localeOf(this);

  TextDirection get direction => Directionality.of(this);
}
