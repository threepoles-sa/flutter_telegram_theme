import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/snack_bar/snack_bar.dart';

// enum SnackPosition { TOP, BOTTOM }

class CustomSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    Icon? icon,
    Duration duration = const Duration(seconds: 2),
    SnackPosition snackPosition = SnackPosition.top,
    Color backgroundColor = kPrimaryColorBrighter,
    Color messageColor = kBlackColor,
  }) {
    final ScaffoldMessengerState scaffoldManager =
        ScaffoldMessenger.of(context);
    final bool isBottom = snackPosition == SnackPosition.bottom;
    final EdgeInsets margin = isBottom
        ? EdgeInsets.all(14)
        : EdgeInsets.fromLTRB(
            14,
            14,
            14,
            MediaQuery.of(context).size.height - 100,
          );

    scaffoldManager.showSnackBar(
      SnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: icon,
            ),
            Flexible(
              child: Text(
                message,
                style:
                    context.textTheme.bodyMedium?.copyWith(color: messageColor),
                softWrap: true,
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
        duration: duration,
        dismissDirection:
            isBottom ? DismissDirection.down : DismissDirection.up,
        elevation: 0,

        // borderRadius: kBorderRadius,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: margin,
        // margin: isBottom
        //     ? margin
        //     : margin.copyWith(bottom: scaffoldManager.context.size!.height - 100),
      ),
    );
  }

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
