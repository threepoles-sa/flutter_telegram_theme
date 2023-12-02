import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class DialogHelper {
  DialogHelper._();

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

// static void closeDialog(BuildContext context) async {
//   if (Get.isDialogOpen ?? false) Get.back();
// }
}
