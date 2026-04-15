import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/text_direction_x.dart';
 import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';

extension BuildContextX on BuildContext {
  ThemeData get appTheme => Theme.of(this);

  TextTheme get textTheme => Theme.of(this).textTheme;

  MediaQueryData get mediaQuery => MediaQuery.of(this);

  AppColors get appColors => Theme.of(this).extension<AppColors>()!;

  AppTextStyles get appTextStyles => Theme.of(this).extension<AppTextStyles>()!;

  String get languageCode => Localizations.localeOf(this).languageCode;

  TextDirection get direction => Directionality.of(this);

  bool get isRtl => direction.isRtl;

  bool get isLtr => direction.isLtr;

  /// Returns the [StackRouter] of the current context.
  StackRouter get appRouter => AutoRouter.of(this);

  // /// Start [ShowCaseWidget] with [ShowCaseWidget.of(context).startShowCase] method, the parameter is a list of [GlobalKey]s, of the widgets you want to showcase.
  // void startShowCase(List<GlobalKey> widgetKeys) =>
  //     ShowCaseWidget.of(this).startShowCase(widgetKeys);
  //
  // /// Get [ShowCaseWidgetState] of the current context.
  // ShowCaseWidgetState? getShowCaseState() => ShowCaseWidget.of(this);
  //
  // /// Show next [ShowCaseWidget] with [ShowCaseWidget.of(context).next] method.
  // void nextShowCase() => ShowCaseWidget.of(this).next();
  //
  // /// Show previous [ShowCaseWidget] with [ShowCaseWidget.of(context).previous] method.
  // void previousShowCase() => ShowCaseWidget.of(this).previous();
  //
  // /// Dismiss all current [ShowCaseWidget]s with [ShowCaseWidget.of(context).dismiss] method.
  // void dismissAllShowCase() => ShowCaseWidget.of(this).dismiss();

  /// Returns [bool] if the current theme app is in dark mode.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Returns [bool] if the current theme app is in light mode.
  bool get isLightMode => Theme.of(this).brightness == Brightness.light;

  /// Show success [CustomSnackBar].
  void showSuccessSnackBar({
    required String message,
    Duration duration = const Duration(seconds: 3),
    ToastificationCallbacks callbacks = const ToastificationCallbacks(),
  }) =>
      CustomSnackBar.successful(
        this,
        message: message,
        duration: duration,
        callbacks: callbacks,
      );

  /// Show error [CustomSnackBar].
  void showErrorSnackBar({
    required String message,
    Duration duration = const Duration(seconds: 3),
    ToastificationCallbacks callbacks = const ToastificationCallbacks(),
  }) =>
      CustomSnackBar.error(
        this,
        message: message,
        duration: duration,
        callbacks: callbacks,
      );

  /// Show warning [CustomSnackBar].
  void showWarningSnackBar({
    required String message,
    Duration duration = const Duration(seconds: 3),
    ToastificationCallbacks callbacks = const ToastificationCallbacks(),
  }) =>
      CustomSnackBar.warning(
        this,
        message: message,
        duration: duration,
        callbacks: callbacks,
      );
}
