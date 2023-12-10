import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_breakpoints.dart';
import 'package:showcaseview/showcaseview.dart';

extension BuildContextX on BuildContext {
  ThemeData get appTheme => Theme.of(this);

  TextTheme get textTheme => Theme.of(this).textTheme;

  MediaQueryData get mediaQuery => MediaQuery.of(this);

  String get languageCode => Localizations.localeOf(this).languageCode;

  TextDirection get direction => Directionality.of(this);

  /// Returns the [StackRouter] of the current context.
  StackRouter get appRouter => AutoRouter.of(this);

  /// Returns the [ResponsiveBreakpointsData] of the current context.
  ResponsiveBreakpointsData get responsiveBreakpoints =>
      ResponsiveBreakpoints.of(this);

  /// Is the current device a mobile?
  bool get isMobile => ResponsiveBreakpoints.of(this).isMobile;

  /// Is the current device a tablet?
  bool get isTablet => ResponsiveBreakpoints.of(this).isTablet;

  /// Is the current device a desktop?
  bool get isDesktop => ResponsiveBreakpoints.of(this).isDesktop;

  /// Start [ShowCaseWidget] with [ShowCaseWidget.of(context).startShowCase] method, the parameter is a list of [GlobalKey]s, of the widgets you want to showcase.
  void startShowCase(List<GlobalKey> widgetKeys) =>
      ShowCaseWidget.of(this).startShowCase(widgetKeys);

  /// Show next [ShowCaseWidget] with [ShowCaseWidget.of(context).next] method.
  void nextShowCase() => ShowCaseWidget.of(this).next();

  /// Show previous [ShowCaseWidget] with [ShowCaseWidget.of(context).previous] method.
  void previousShowCase() => ShowCaseWidget.of(this).previous();

  /// Dismiss all current [ShowCaseWidget]s with [ShowCaseWidget.of(context).dismiss] method.
  void dismissAllShowCase() => ShowCaseWidget.of(this).dismiss();

  /// Returns [bool] if the current theme app is in dark mode.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Returns [bool] if the current theme app is in light mode.
  bool get isLightMode => Theme.of(this).brightness == Brightness.light;
}
