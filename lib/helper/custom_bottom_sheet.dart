import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/sheet_header.dart';

/// A custom bottom sheet widget that can be shown as a modal bottom sheet.
///
/// This widget provides a customizable bottom sheet with various options such as title,
/// content, confirm button, cancel button, and more. It can be used to display
/// additional information or gather user input in a modal bottom sheet.
class CustomBottomSheet {
  CustomBottomSheet._();

  /// Shows the custom bottom sheet.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [widget] is required and specifies the widget to be displayed in the bottom sheet.
  /// - [title] is optional and specifies the title of the bottom sheet.
  /// - [isDismissible] is optional and specifies whether the bottom sheet can be dismissed by tapping outside.
  /// - [onConfirm] is optional and specifies the function to be called when the confirm button is pressed. if null, the confirm button will not be displayed.
  /// - [isConfirmButtonLoading] is optional and specifies whether the confirm button is loading. if true, the confirm button will be disabled.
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
    Function()? onConfirm,
    bool? isConfirmButtonLoading,
    String? confirmText,
    Function()? onCancel,
    String? cancelText,
    RouteSettings? settings,
    Color? backgroundColor,
    bool? isScrollControlled,
    double? height,
    EdgeInsetsGeometry? margin,
  }) async {
    const EdgeInsets actionPadding = EdgeInsets.symmetric(
      horizontal: 0,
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
        margin: margin ??
            EdgeInsets.fromLTRB(
              0,
              8,
              0,
              mediaQuery.viewInsets.bottom,
            ),
        padding: sheetPadding,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
        ),
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            height: height,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (title != null)
                        Container(
                          color: kWhiteColor,
                          child: SheetHeader(
                            title: title,
                            onCancel: onCancel,
                            cancelText: cancelText,
                            actionPadding: actionPadding,
                          ),
                        ),
                      Expanded(child: widget),
                    ],
                  ),
                ),

                // * Dialog option
                // */
                // */
                // if (enableConfirmButton) const Spacer(),
                if (onConfirm != null)
                  Padding(
                    padding: actionPadding,
                    child: IndicatorButton(
                      onPressed: onConfirm,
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
