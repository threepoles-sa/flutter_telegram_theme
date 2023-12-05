import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/IndicatorButton.dart';

/// A custom bottom sheet widget that can be shown as a modal bottom sheet.
///
/// This widget provides a customizable bottom sheet with various options such as title,
/// content, confirm button, cancel button, and more. It can be used to display
/// additional information or gather user input in a modal bottom sheet.
class CustomBottomSheet {
  /// Shows the custom bottom sheet.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [widget] is required and specifies the widget to be displayed in the bottom sheet.
  /// - [title] is optional and specifies the title of the bottom sheet.
  /// - [isDismissible] is optional and specifies whether the bottom sheet can be dismissed by tapping outside.
  /// - [enableConfirmButton] is optional and specifies whether the confirm button is enabled.
  /// - [onConfirm] is optional and specifies the function to be called when the confirm button is pressed.
  /// - [isConfirmButtonLoading] is optional and specifies whether the confirm button is loading.
  /// - [confirmText] is optional and specifies the text of the confirm button.
  /// - [onCancel] is optional and specifies the function to be called when the cancel button is pressed.
  /// - [cancelText] is optional and specifies the text of the cancel button.
  /// - [settings] is optional and specifies the route settings for the bottom sheet.
  /// - [backgroundColor] is optional and specifies the background color of the bottom sheet.
  /// - [isScrollControlled] is optional and specifies whether the bottom sheet is scroll controlled.
  /// - [height] is optional and specifies the height of the bottom sheet.
  ///
  /// Returns a [Future] that resolves to the value returned by the [showModalBottomSheet] function.
  static Future<dynamic> show(
    BuildContext context, {
    required Widget widget,
    String? title,
    bool? isDismissible,
    bool enableConfirmButton = false,
    Function()? onConfirm,
    bool? isConfirmButtonLoading,
    String? confirmText,
    Function()? onCancel,
    String? cancelText,
    RouteSettings? settings,
    Color? backgroundColor,
    bool? isScrollControlled,
    double? height,
  }) async {
    const EdgeInsets actionPadding = EdgeInsets.symmetric(
      horizontal: 8,
      vertical: 15.0,
    );
    const EdgeInsets sheetPadding =
        EdgeInsets.symmetric(horizontal: 15, vertical: 8);
    final MediaQueryData mediaQuery = MediaQuery.of(context);

    return showModalBottomSheet(
      isDismissible: isDismissible ?? true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      useSafeArea: true,
      context: context,
      enableDrag: true,
      isScrollControlled: true,
      routeSettings: settings,
      builder: (BuildContext context) => Container(
        margin: EdgeInsets.fromLTRB(
          15,
          8,
          15,
          mediaQuery.viewInsets.bottom + 8,
        ),
        padding: sheetPadding,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: kDefaultRadius,
        ),
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            height: height,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                kBottomSheetTopLine,

                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (title != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                title,
                                softWrap: false,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                            ),
                            const Spacer(),
                            Padding(
                              padding: actionPadding,
                              child: GestureDetector(
                                onTap: onCancel ??
                                    () {
                                      Navigator.pop(context);
                                    },
                                child: Text(
                                  cancelText ?? LocaleKeys.cancel.tr(),
                                  softWrap: false,
                                  style: kTextButtonStyle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      Expanded(child: widget),
                    ],
                  ),
                ),

                // * Dialog option
                // */
                // */
                // if (enableConfirmButton) const Spacer(),
                if (enableConfirmButton)
                  Padding(
                    padding: actionPadding,
                    child: IndicatorButton(
                      onPressed: onConfirm ?? () {},
                      text: confirmText ?? LocaleKeys.confirm.tr(),
                      isLoading: isConfirmButtonLoading ?? false,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Shows the custom bottom sheet with full customization.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [widget] is required and specifies the widget to be displayed in the bottom sheet.
  /// - [isDismissible] is optional and specifies whether the bottom sheet can be dismissed by tapping outside.
  /// - [settings] is optional and specifies the route settings for the bottom sheet.
  /// - [backgroundColor] is optional and specifies the background color of the bottom sheet.
  /// - [isScrollControlled] is optional and specifies whether the bottom sheet is scroll controlled.
  ///
  /// Returns a [Future] that resolves to the value returned by the [showModalBottomSheet] function.
  static Future<dynamic> showFullCustomize(
    BuildContext context, {
    required Widget widget,
    bool isDismissible = true,
    RouteSettings? settings,
    Color? backgroundColor,
    bool isScrollControlled = true,
  }) async =>
      showModalBottomSheet(
        isDismissible: isDismissible,
        backgroundColor: Colors.transparent,
        elevation: 0,
        useSafeArea: true,
        context: context,
        enableDrag: true,
        isScrollControlled: isScrollControlled,
        routeSettings: settings,
        builder: (BuildContext context) => widget,
      );
}
