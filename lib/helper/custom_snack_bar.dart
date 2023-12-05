import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/snack_bar/app_snack_bar.dart';

final class CustomSnackBar {
  CustomSnackBar._();

  /// Shows a custom snack bar.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [message] is required and specifies the message to be displayed in the snack bar.
  /// - [icon] is optional and specifies the icon to be displayed in the snack bar.
  /// - [duration] is optional and specifies the duration for which the snack bar is displayed.
  /// - [snackPosition] is optional and specifies the position of the snack bar, either is [SnackPosition.top] or [SnackPosition.bottom].
  /// - [backgroundColor] is optional and specifies the background color of the snack bar.
  /// - [messageColor] is optional and specifies the color of the message [Text] in the snack bar.
  ///
  static void show({
    required BuildContext context,
    required String message,
    Icon? icon,
    Duration duration = const Duration(seconds: 2),
    SnackPosition snackPosition = SnackPosition.top,
    Color backgroundColor = kPrimaryColorBrighter,
    Color messageColor = kBlackColor,
  }) {
    GetSnackBar(
      context: context,
      messageText: Text(
        message,
        style: context.textTheme.bodyMedium?.copyWith(color: messageColor),
      ),
      icon: icon,
      snackPosition: snackPosition,
      backgroundColor: backgroundColor,
      margin: const EdgeInsets.all(14),
      borderRadius: 14,
      duration: const Duration(seconds: 3),
    ).show();
  }

  /// Shows an error snack bar.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [message] is optional and specifies the message to be displayed in the snack bar.
  /// - [duration] is optional and specifies the duration for which the snack bar is displayed.
  /// - [snackPosition] is optional and specifies the position of the snack bar, either is [SnackPosition.top] or [SnackPosition.bottom].
  ///
  static void error(
    BuildContext context, {
    String? message,
    Duration duration = const Duration(seconds: 6),
    SnackPosition? snackPosition,
  }) =>
      show(
        context: context,
        message: message ?? LocaleKeys.error_happend.tr(),
        backgroundColor: const Color(0xFFFAEFEB),
        duration: duration,
        icon: const Icon(
          FontAwesomeIcons.xmark,
          color: kRedColor,
        ),
      );

  /// Shows a successful snack bar.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [message] is required and specifies the message to be displayed in the snack bar.
  /// - [duration] is optional and specifies the duration for which the snack bar is displayed.
  /// - [snackPosition] is optional and specifies the position of the snack bar, either is [SnackPosition.top] or [SnackPosition.bottom].
  ///
  static void successful(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 6),
    SnackPosition? snackPosition,
  }) =>
      show(
        context: context,
        message: message,
        backgroundColor: const Color(0xFFF1F9F4),
        duration: duration,
        icon: const Icon(
          FontAwesomeIcons.check,
          color: kGreenColor,
        ),
      );

  /// Shows a warning snack bar.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [message] is required and specifies the message to be displayed in the snack bar.
  /// - [duration] is optional and specifies the duration for which the snack bar is displayed.
  /// - [snackPosition] is optional and specifies the position of the snack bar, either is [SnackPosition.top] or [SnackPosition.bottom].
  ///
  static void warning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
    SnackPosition? snackPosition,
  }) =>
      show(
        context: context,
        message: message,
        backgroundColor: const Color(0xFFFEF7EA),
        duration: duration,
        icon: const Icon(
          FontAwesomeIcons.triangleExclamation,
          color: kYellow,
        ),
      );
}
