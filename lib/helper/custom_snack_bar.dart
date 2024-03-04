import 'package:auto_size_text/auto_size_text.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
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
    Widget? icon,
    Duration duration = const Duration(seconds: 3),
    SnackPosition snackPosition = SnackPosition.bottom,
    Color backgroundColor = kPrimaryColorBrighter,
    Color borderColor = kPrimaryColor,
    // Color messageColor = kBlackColor,
    String? actionText,
    Function? onPressed,
    Color actionColor = kPrimaryColor,
  }) {
    GetSnackBar(
      context: context,
      messageText: Row(
        children: <Widget>[
          if (icon != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: icon,
            ),
          Expanded(
            child: AutoSizeText(
              message,
              maxLines: 3,
              style: context.textTheme.titleLarge?.copyWith(
                color: borderColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // Action button
          if (actionText != null) ...<Widget>[
            kHorizontalSpace,
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                onPressed?.call();
              },
              child: Text(
                actionText,
                style: context.textTheme.titleLarge?.copyWith(
                  color: actionColor,
                ),
              ),
            ),
          ],
        ],
      ),
      snackPosition: snackPosition,
      backgroundColor: backgroundColor,
      margin: const EdgeInsets.all(32),
      padding: const EdgeInsets.all(16),
      borderColor: borderColor,
      borderRadius: 12,
      duration: duration,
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
    Duration duration = const Duration(seconds: 3),
    SnackPosition? snackPosition,
  }) =>
      show(
        context: context,
        message: message ?? LocaleKeys.error_happend.tr(),
        backgroundColor: kRed100,
        borderColor: kRedColor,
        duration: duration,
        icon: Image.asset(
          AppStrings.errorImage,
          width: 30,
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
    Duration duration = const Duration(seconds: 3),
    SnackPosition? snackPosition,
  }) =>
      show(
        context: context,
        message: message,
        backgroundColor: kGreenColor100,
        borderColor: kGreenColor,
        duration: duration,
        icon: Image.asset(
          AppStrings.successImage,
          height: 30,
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
    String? actionText,
    Function? onPressed,
    Color actionColor = kPrimaryColor,
  }) =>
      show(
        context: context,
        message: message,
        backgroundColor: kOrangeColor100,
        borderColor: kOrangeColor,
        duration: duration,
        actionText: actionText,
        onPressed: onPressed,
        actionColor: actionColor,
        icon: Image.asset(
          AppStrings.warningImage,
          width: 30,
        ),
      );
}
