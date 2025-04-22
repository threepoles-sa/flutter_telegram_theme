import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/sheet_header.dart';
import 'package:url_launcher/url_launcher.dart';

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
  /// - [confirmText] is optional and specifies the text of the confirm button.
  /// - [onCancel] is optional and specifies the function to be called when the cancel button is pressed. It will close the bottom sheet by default.
  /// - [cancelText] is optional and specifies the text of the cancel button.
  /// - [settings] is optional and specifies the route settings for the bottom sheet.
  /// - [backgroundColor] is optional and specifies the background color of the bottom sheet.
  /// - [isScrollControlled] is optional and specifies whether the bottom sheet is scroll controlled.
  /// - [height] is optional and specifies the height of the bottom sheet.
  ///
  /// Returns a [Future] that resolves to the value returned by the [showModalBottomSheet] function.
  static Future<dynamic> show(
    BuildContext context, {
    // required Widget widget,
    required Widget Function(BuildContext) widget,
    String? title,
    bool? isDismissible,
    Function(BuildContext)? onConfirm,
    String? confirmText,
    Function(BuildContext)? onCancel,
    String? cancelText,
    RouteSettings? settings,
    Color? backgroundColor,
    bool? isScrollControlled,
    bool enableDrag = true,
    double? height,
    EdgeInsetsGeometry? margin,
  }) async {
    const EdgeInsets actionPadding = EdgeInsets.symmetric(
      horizontal: 0,
      vertical: 15.0,
    );
    const EdgeInsets sheetPadding =
        EdgeInsets.symmetric(horizontal: 15, vertical: 8);

    return showModalBottomSheet<void>(
      isDismissible: isDismissible ?? true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      useSafeArea: true,
      context: context,
      enableDrag: enableDrag,
      isScrollControlled: isScrollControlled ?? true,
      routeSettings: settings,
      builder: (BuildContext context) => Container(
        margin: EdgeInsets.fromLTRB(
          0,
          8,
          0,
          MediaQuery.of(context).viewInsets.bottom,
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
                            onCancel: () {
                              onCancel?.call(context);
                              Navigator.of(context).pop();
                            },
                            cancelText: cancelText,
                            actionPadding: actionPadding,
                          ),
                        ),
                      Expanded(child: widget.call(context)),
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
                    child: ElevatedButton(
                      onPressed: () => onConfirm.call(context),
                      child: Text(confirmText ?? LocaleKeys.confirm.tr()),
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
    required Widget Function(BuildContext) widget,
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
        builder: (BuildContext context) => widget.call(context),
      );

  /// Shows subscription bottom sheet.
  static Future<dynamic> showDemoBottomSheet(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return show(
      context,
      height: 380,
      confirmText: LocaleKeys.contact_us.tr(),
      onConfirm: (BuildContext context) {
        Navigator.of(context).pop();
        launchUrl(
          Uri.parse(AppStrings.whatsappContactUrl),
          mode: LaunchMode.externalApplication,
        );
      },
      widget: (BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Warning image.
            const Spacer(),
            const Center(
              child: Icon(
                Icons.error_outline,
                size: 80,
                color: kOrangeColor,
              ),
            ),
            const Spacer(),

            // Title
            Text(
              LocaleKeys.you_are_in_demo_mode.tr(),
              maxLines: 3,
              style: textTheme.headlineSmall?.copyWith(
                color: kBlackColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            kVerticalSpace,

            // Description
            Text(
              LocaleKeys.demo_mode_explanation.tr(),
              maxLines: 3,
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),

            // Contact us
            Text(
              LocaleKeys.start_real_mode.tr(),
              maxLines: 3,
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  /// Shows subscription bottom sheet.
  static Future<dynamic> showSubscriptionBottomSheet(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return show(
      context,
      height: 350,
      confirmText: LocaleKeys.contact_us.tr(),
      onConfirm: (BuildContext context) async {
        await launchUrl(
          Uri.parse(AppStrings.whatsappContactUrl),
          mode: LaunchMode.externalApplication,
        );
        if (context.mounted) {
          await Navigator.of(context).maybePop();
        }
      },
      widget: (BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Warning image.
            const Spacer(),
            const Center(
              child: Icon(
                Icons.error_outline,
                size: 80,
                color: kOrangeColor,
              ),
            ),
            const Spacer(),

            // Title
            Text(
              LocaleKeys.the_subscription_has_been_expired.tr(),
              maxLines: 3,
              style: textTheme.headlineSmall?.copyWith(
                color: kBlackColor,
                fontWeight: FontWeight.w500,
              ),
            ),

            // Description
            Text(
              LocaleKeys.please_contact_us_to_renew_your_subscription.tr(),
              maxLines: 3,
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
