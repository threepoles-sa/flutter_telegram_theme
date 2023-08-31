import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../constants/app_constants.dart';

class CustomSnackBar {
  static void show({
    required BuildContext context,
    String? title,
    required String message,
    Duration? duration,
  }) {
    final locale = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: ListTile(
          title: Text(
            title ?? locale!.error,
            style: const TextStyle(color: kPrimaryColor),
          ),
          subtitle: Text(message)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: kPrimaryColorBrighter,
      duration: duration ?? const Duration(seconds: 2),
      // borderRadius: kBorderRadius,
      shape: const CircleBorder(),
      margin: const EdgeInsets.all(8),
    ));
  }
}
