import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

final class DialogHelper {
  DialogHelper._();

  /// Shows a custom dialog.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [title] is optional and specifies the title of the dialog.
  /// - [message] is optional and specifies the message to be displayed in the dialog.
  ///
  static void showCustomDialog(
    BuildContext context, {
    String? title,
    String? message,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) => SimpleDialog(
        // middleText: message ?? '',
        title: Text(
          title ?? LocaleKeys.alert.tr(),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        children: <Widget>[Text(message ?? '')],
        // confirmTextColor: Colors.white,
        // textConfirm: LocaleKeys.ok.tr.capitalize!,
        // onConfirm: () {
        //   Get.back();
        // },
      ),
    );
  }

  /// Shows an alert dialog.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [title] is optional and specifies the title of the alert dialog.
  /// - [message] is optional and specifies the message to be displayed in the alert dialog.
  /// - [actions] is optional and specifies the list of actions to be displayed in the alert dialog.
  ///
  static void showAlertDialog(
    BuildContext context, {
    String? title,
    String? message,
    List<Widget>? actions,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(
          title ?? '',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        content: Text(message ?? ''),
        actions: actions ??
            <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(LocaleKeys.ok.tr()),
              ),
            ],
      ),
    );
  }

  /// Shows a loading dialog.
  /// It is used to show a loading indicator while waiting for an operation to complete.
  ///
  static void showLoadingDialog(BuildContext context) {
    final Size size = context.mediaQuery.size;
    showDialog(
      context: context,
      builder: (BuildContext context) => SimpleDialog(
        children: <Widget>[
          SizedBox(
            height: size.height,
            width: size.width,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
        ],
      ),
    );
  }
}
