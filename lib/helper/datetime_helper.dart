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

  static DateTime durationToDateTime(
    Duration? duration, {
    Duration defaultDuration = const Duration(minutes: 30),
  }) {
    final int totalMinutes = (duration ?? defaultDuration).inMinutes;
    final int safeMinutes = totalMinutes < 0
        ? defaultDuration.inMinutes
        : totalMinutes;
    final int normalizedMinutes =
        safeMinutes % (Duration.hoursPerDay * Duration.minutesPerHour);

    return DateTime(
      2000,
      1,
      1,
      normalizedMinutes ~/ Duration.minutesPerHour,
      normalizedMinutes % Duration.minutesPerHour,
    );
  }

  static Duration dateTimeToDuration(DateTime dateTime) =>
      Duration(hours: dateTime.hour, minutes: dateTime.minute);

  static String formatDuration({
    required Duration? duration,
    Duration defaultDuration = const Duration(minutes: 30),
  }) {
    final Duration effectiveDuration = duration ?? defaultDuration;
    final int totalMinutes = effectiveDuration.inMinutes < 0
        ? defaultDuration.inMinutes
        : effectiveDuration.inMinutes;
    final int normalizedMinutes =
        totalMinutes % (Duration.hoursPerDay * Duration.minutesPerHour);
    final int hours = normalizedMinutes ~/ Duration.minutesPerHour;
    final int minutes = normalizedMinutes % Duration.minutesPerHour;

    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
  }

  static Future<Duration?> durationDialogPicker({
    required BuildContext context,
    Duration minimumDuration = const Duration(minutes: 1),
    Duration? initialDuration,
    String? title,
  }) async {
    final TextTheme textTheme = context.textTheme;
    Duration pickedDuration = initialDuration ?? const Duration(minutes: 30);
    bool enableSaveButton = true;

    return await CustomBottomSheet.show(
      context,
      height: 430,
      title: title ?? LocaleKeys.duration.tr(),
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext context, StateSetter stater) => Column(
          children: <Widget>[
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
                        initialDateTime: durationToDateTime(initialDuration),
                        use24hFormat: true,
                        mode: CupertinoDatePickerMode.time,
                        onDateTimeChanged: (DateTime dateTime) {
                          pickedDuration = dateTimeToDuration(dateTime);
                        },
                      ),
                      onNotification: (ScrollNotification value) {
                        stater(() {
                          enableSaveButton =
                              value is! ScrollUpdateNotification &&
                              value is! ScrollStartNotification &&
                              value is! OverscrollNotification;
                        });
                        return false;
                      },
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            
            ElevatedButton(
              onPressed: () {
                if(pickedDuration.inMinutes < minimumDuration.inMinutes) {
                  context.showWarningSnackBar(message: LocaleKeys.duration_must_be_at_least_1_minute.tr());
                  return;
                }
                enableSaveButton
                  ? Navigator.of(context).pop(pickedDuration)
                  : null;
              },
              child: Text(LocaleKeys.confirm.tr()),
            ),
          ],
        ),
      ),
    );
  }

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
      height: 440,
      title: title ?? LocaleKeys.select_time.tr(),
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (BuildContext context, stater) => Column(
          children: <Widget>[
            const SalonTimezoneNotice(
              padding: EdgeInsets.symmetric(vertical: 8),
            ),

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
