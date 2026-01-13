import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/widgets/salon_timezone_notice.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class DateTimeHelper {
  DateTimeHelper._();

  /// Show dialog to pick date.
  static Future<DateTime?> timeDialogPicker({
    required BuildContext context,
    DateTime? initialTime,
    String? title,
  }) async {
    final TextTheme textTheme = context.textTheme;
    DateTime pickedDateTime = initialTime ?? DateTime.now();
    bool enableSaveButton = true;
    return await CustomBottomSheet.show(
      context,
      height: 420,
      title: title ?? LocaleKeys.select_time.tr(),
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext context, stater) => Column(
          children: <Widget>[
            const SizedBox(height: 8),
            const SalonTimezoneNotice(),
            const SizedBox(height: 8),
            Theme(
              data: ThemeData(
                cupertinoOverrideTheme: CupertinoThemeData(
                  primaryColor: kPrimaryColor,
                  brightness: Brightness.light,
                  textTheme: CupertinoTextThemeData(
                    textStyle: textTheme.titleLarge?.copyWith(color: kRedColor),
                    dateTimePickerTextStyle: textTheme.titleLarge?.copyWith(
                      color: kPrimaryColor,
                      decorationColor: kPrimaryColor,
                    ),
                  ),
                ),
              ),
              child: Localizations(
                locale: kEnLocale,
                delegates: const <LocalizationsDelegate<dynamic>>[
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                child: SizedBox(
                  height: 300,
                  child: ScrollConfiguration(
                    behavior: kIsWeb
                        ? const ScrollBehavior().copyWith(
                            dragDevices: <PointerDeviceKind>{
                              PointerDeviceKind.mouse,
                            },
                          )
                        : const ScrollBehavior(),
                    child: NotificationListener<ScrollNotification>(
                      child: CupertinoDatePicker(
                        initialDateTime: initialTime ?? DateTime.now(),
                        use24hFormat: false,
                        mode: CupertinoDatePickerMode.time,
                        onDateTimeChanged: (DateTime dateTime) {
                          pickedDateTime = dateTime;
                        },
                      ),
                      onNotification: (ScrollNotification value) {
                        stater(() {
                          enableSaveButton =
                              value is ScrollUpdateNotification ||
                                  value is ScrollStartNotification ||
                                  value is OverscrollNotification
                              ? false
                              : true;
                        });
                        return false;
                      },
                    ),
                  ),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => enableSaveButton
                  ? Navigator.of(context).pop(pickedDateTime)
                  : null,
              child: Text(LocaleKeys.confirm.tr()),
            ),
          ],
        ),
      ),
    );
  }

  static Future<DateTime?> datePicker({
    required BuildContext context,
    String? title,
    DateTime? initialDate,
    DateTime? maxDate,
  }) async {
    final TextTheme textTheme = context.textTheme;
    final Size size = MediaQuery.of(context).size;
    DateTime? pickedDateTime = initialDate;
    return await CustomBottomSheet.show(
      context,
      height: 430,
      title: title ?? LocaleKeys.select_time.tr(),
      widget: (BuildContext sheetContext) => Column(
        children: <Widget>[
          SizedBox(
            width: size.width - 20,
            child: SfDateRangePicker(
              selectionMode: DateRangePickerSelectionMode.single,
              view: DateRangePickerView.month,
              headerStyle: const DateRangePickerHeaderStyle(
                backgroundColor: kTransparent,
              ),
              backgroundColor: kTransparent,
              todayHighlightColor: kTransparent,
              initialDisplayDate: initialDate,
              initialSelectedDate: initialDate,
              confirmText: LocaleKeys.choose.tr().capitalize,
              cancelText: LocaleKeys.cancel.tr().capitalize,
              showActionButtons: false,
              allowViewNavigation: false,
              rangeTextStyle: textTheme.bodyMedium,
              onSelectionChanged: (DateRangePickerSelectionChangedArgs args) {
                pickedDateTime = args.value;
              },
              maxDate: maxDate,
            ),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: () => sheetContext.router.pop(pickedDateTime),
            child: Text(LocaleKeys.confirm.tr()),
          ),
        ],
      ),
    );
  }
}
