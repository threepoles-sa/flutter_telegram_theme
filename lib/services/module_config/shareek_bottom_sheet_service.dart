import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:module_config/module_config.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/widgets/sheet_header.dart';

/// ShareekMobile implementation of [BottomSheetService]
/// Uses CustomBottomSheet helper
class ShareekBottomSheetService extends BottomSheetService {
  final BuildContext _context;

  ShareekBottomSheetService(this._context);

  @override
  Future<T?> show<T extends Object?>(dynamic widget) async {
    if (widget is! Widget) {
      throw ArgumentError('widget must be a Flutter Widget');
    }

    final result = await _show(
      _context,
      title: '',
      widget: (context) => widget,
    );

    return result as T?;
  }

  Future<dynamic> _show(
    BuildContext context, {
    required Widget Function(BuildContext) widget,
    String? title,
    Widget? prefixWidget,
    bool? isDismissible,
    Function(BuildContext)? onConfirm,
    String? confirmText,
    Function(BuildContext)? onCancel,
    String? cancelText,
    RouteSettings? settings,
    Color? backgroundColor,
    bool? isScrollControlled,
    bool enableDrag = true,
    double? height, // if provided => fixed/max height
    EdgeInsetsGeometry? margin,
    bool useRootNavigator = false,
  }) async {
    const EdgeInsets actionPadding = EdgeInsets.symmetric(
      horizontal: 0,
      vertical: 15.0,
    );
    const EdgeInsets sheetPadding = EdgeInsets.symmetric(
      horizontal: 15,
      vertical: 8,
    );

    return showModalBottomSheet<void>(
      isDismissible: isDismissible ?? true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      useRootNavigator: useRootNavigator,
      useSafeArea: true,
      context: context,
      enableDrag: enableDrag,
      isScrollControlled:
          isScrollControlled ??
          true, // needed for full height behavior [web:39][web:54]
      routeSettings: settings,
      builder: (BuildContext context) {
        final mediaQuery = MediaQuery.of(context);
        final keyboard = mediaQuery.viewInsets.bottom;

        // Leave a little space at the top so it never becomes fully fullscreen.
        final maxSheetHeight = (mediaQuery.size.height - keyboard) * 0.92;

        return Padding(
          // Move with keyboard without manually changing Container margin.
          padding: EdgeInsets.only(bottom: keyboard),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: margin ?? const EdgeInsets.fromLTRB(0, 8, 0, 0),
              padding: sheetPadding,
              decoration: BoxDecoration(
                color: backgroundColor ?? context.appColors.surfaceSheet,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(kRadius),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Material(
                  color: Colors.transparent,
                  child: ConstrainedBox(
                    // If `height` is null => wrap content up to maxSheetHeight.
                    constraints: BoxConstraints(
                      maxHeight: height ?? maxSheetHeight,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize
                          .min, // enables wrap-content behavior [web:39]
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        if (title != null)
                          Container(
                            color: context.appColors.surfaceSheet,
                            child: SheetHeader(
                              title: title,
                              prefixWidget: prefixWidget,
                              onCancel: () {
                                onCancel?.call(context);
                                Navigator.of(context).pop();
                              },
                              cancelText: cancelText,
                              actionPadding: actionPadding,
                            ),
                          ),

                        // KEY CHANGE:
                        // - Replace Expanded with Flexible(loose) so the sheet can shrink/grow with content.
                        // - Add scrolling only when content exceeds maxHeight.
                        Flexible(
                          fit: FlexFit.loose,
                          child: SingleChildScrollView(
                            // If your `widget(context)` is already a scrollable (ListView),
                            // you can remove this SingleChildScrollView and keep only Flexible.
                            child: widget.call(context),
                          ),
                        ),

                        if (onConfirm != null)
                          SafeArea(
                            top: false,
                            child: Padding(
                              padding: actionPadding,
                              child: ElevatedButton(
                                onPressed: () => onConfirm.call(context),
                                child: Text(
                                  confirmText ?? LocaleKeys.confirm.tr(),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
