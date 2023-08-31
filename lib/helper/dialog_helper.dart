import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
                title ?? AppLocalizations.of(context)!.alert,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              children: [Text(message ?? '')],
              // confirmTextColor: Colors.white,
              // textConfirm: LocaleKeys.ok.tr.capitalize!,
              // onConfirm: () {
              //   Get.back();
              // },
            ));
  }

  static void showAlertDialog(BuildContext context,
      {String? title, String? message, List<Widget>? actions}) {
    showDialog(
        context: context,
        builder: (BuildContext context) => AlertDialog(
              title: Text(
                title ?? '',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              content: Text(message ?? ''),
              actions: actions ??
                  [
                    TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(AppLocalizations.of(context)!.ok))
                  ],
            ));
  }

// static void closeDialog(BuildContext context) async {
//   if (Get.isDialogOpen ?? false) Get.back();
// }
}
