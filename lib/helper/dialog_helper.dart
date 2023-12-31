import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/hero_dialog_route.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';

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

  /// Show dialog with custom widget and Hero animation.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [tag] is required and specifies the tag of the Hero animation.
  /// - [child] is required and specifies the child widget to be displayed in the alert dialog.
  /// - [title] is optional and specifies the title of the alert dialog.
  /// - [actions] is optional and specifies the list of actions to be displayed in the alert dialog.
  ///
  static void showHeroDialog(
    BuildContext context, {
    required String tag,
    required Widget child,
    String? title,
    List<Widget>? actions,
  }) {
    Navigator.of(context).push(
      HeroDialogRoute<void>(
        builder: (BuildContext context) => Center(
          child: Padding(
            padding: EdgeInsets.only(
              left: kDefaultPadding,
              right: kDefaultPadding,
              bottom: context.mediaQuery.viewInsets.bottom / 2.5,
            ),
            child: Hero(
              tag: tag,
              createRectTween: (Rect? begin, Rect? end) =>
                  CustomRectTween(begin: begin, end: end),
              child: Material(
                type: MaterialType.transparency,
                color: kGreenColor,
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (title != null)
                            Text(
                              title,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          const SizedBox(height: 24),
                          child,
                          const SizedBox(height: 24),
                          if (actions != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: actions,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
