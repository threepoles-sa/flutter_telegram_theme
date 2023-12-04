import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/IndicatorButton.dart';

class CustomBottomSheet {
  static Future<dynamic> show({
    required BuildContext context,
    required Widget content,
    String? title,
    bool? isDismissible,
    bool enableConfirmButton = false,
    Function()? onConfirm,
    bool? isConfirmButtonLoadin,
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
                      Expanded(child: content),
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
                      isLoading: isConfirmButtonLoadin ?? false,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
