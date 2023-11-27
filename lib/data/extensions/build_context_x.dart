import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_breakpoints.dart';
import 'package:salon_template/data/base/api_base.dart';

extension BuildContextX on BuildContext {
  ThemeData get appTheme => Theme.of(this);

  TextTheme get textTheme => Theme.of(this).textTheme;

  MediaQueryData get mediaQuery => MediaQuery.of(this);

  Locale get locale => Localizations.localeOf(this);

  String get languageCode => Localizations.localeOf(this).languageCode;

  TextDirection get direction => Directionality.of(this);

  StackRouter get appRouter => AutoRouter.of(this);

  ResponsiveBreakpointsData get responsiveBreakpoints =>
      ResponsiveBreakpoints.of(this);

  /// Is the current device a mobile?
  bool get isMobile => ResponsiveBreakpoints.of(this).isMobile;

  /// Is the current device a tablet?
  bool get isTablet => ResponsiveBreakpoints.of(this).isTablet;

  /// Is the current device a desktop?
  bool get isDesktop => ResponsiveBreakpoints.of(this).isDesktop;
}
