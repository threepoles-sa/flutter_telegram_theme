import 'package:easy_localization/easy_localization.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

extension DateTimeX on DateTime {
  /// Returns date formatted via the user's preferred date format.
  String formatDate({required String dateFormat, String languageCode = 'en'}) {
    try {
      return DateFormat(dateFormat, languageCode).format(this);
    } catch (_) {
      // Fallback to English if the provided locale is unsupported
      try {
        return DateFormat(dateFormat, 'en').format(this);
      } catch (_) {
        // Ultimate fallback: ISO date
        return toUtc().toIso8601String();
      }
    }
  }

  /// Returns date formatted via the user's preferred time format.
  /// If [onlyAr] is `true`, the returned string will be in Arabic.
  /// If [onlyAr] is `false`, the returned string will return value based on current locale.
  String formatDateToTime({
    required String timeFormat,
    bool onlyAr = false,
    String languageCode = 'en',
  }) {
    String formatted;
    try {
      formatted = DateFormat(timeFormat, languageCode).format(this);
    } catch (_) {
      try {
        formatted = DateFormat(timeFormat, 'en').format(this);
      } catch (_) {
        // Manual minimal fallback HH:mm
        final String hh = hour.toString().padLeft(2, '0');
        final String mm = minute.toString().padLeft(2, '0');
        formatted = '$hh:$mm';
      }
    }

    return onlyAr
        ? formatted.replaceFirst('AM', 'ص').replaceFirst('PM', 'م')
        : formatted
              .replaceFirst('AM', LocaleKeys.am.tr())
              .replaceFirst('PM', LocaleKeys.pm.tr());
  }

  /// Formats the [DateTime] to a string with the format of `dd/MM/yyyy`.
  String get formatDateToNumbersType => '$year/$month/$day';

  /// Returns the month name of the current [DateTime].
  String get getMonthName {
    try {
      return DateFormat('MMMM').format(this);
    } catch (_) {
      return DateFormat('MMMM', 'en').format(this);
    }
  }

  /// Returns [int] value of the difference in minutes between two [DateTime] objects.
  int getDifferenceInMinutes(DateTime dateTime) {
    int difference = 0;
    final DateTime firstValue = DateTime(
      2022,
      11,
      DateTimeUtils.isLateNight(hour: hour) ? 30 : 29,
      hour,
      minute,
      second,
    );
    final DateTime secondValue = DateTime(
      2022,
      11,
      DateTimeUtils.isLateNight(hour: dateTime.hour) ? 30 : 29,
      dateTime.hour,
      dateTime.minute,
      dateTime.second,
    );

    difference = firstValue.difference(secondValue).inMinutes;
    return difference;
  }

  /// Check if the current [DateTime] in the same month and year as the given [dateTime].
  bool isInSameMonthAndYear(DateTime dateTime) =>
      year == dateTime.year && month == dateTime.month;

  /// Check if the current [DateTime] in the same day, month, and year as the given [dateTime].
  bool isInSameDayMonthAndYear(DateTime dateTime) =>
      day == dateTime.day && month == dateTime.month && year == dateTime.year;

  /// Check if the current [DateTime] in the same day, month, year, hour, and minute as the given [dateTime].
  bool isInSameDayMonthYearHourAndMinute(DateTime dateTime) =>
      day == dateTime.day &&
      month == dateTime.month &&
      year == dateTime.year &&
      hour == dateTime.hour &&
      minute == dateTime.minute;

  /// Checks if the current [DateTime] is before the second [dateTime] in time.
  bool isAfterInTime(DateTime dateTime) {
    final DateTime firstValue = DateTime(
      2022,
      11,
      DateTimeUtils.isLateNight(hour: hour) ? 30 : 29,
      hour,
      minute,
      second,
    );
    final DateTime secondValue = DateTime(
      2022,
      11,
      DateTimeUtils.isLateNight(hour: dateTime.hour) ? 30 : 29,
      dateTime.hour,
      dateTime.minute,
      dateTime.second,
    );

    return firstValue.isAfter(secondValue);
  }

  /// Checks if the current [DateTime] is before the second [dateTime] in time.
  /// [ignoreMinutes] is the number of minutes to ignore when comparing the two [DateTime]s.
  /// This is useful when you want to compare two [DateTime]s but ignore the minutes.
  /// For example, if you want to check if the current [DateTime] is before the second [dateTime] in time but ignore the minutes,
  /// you can use this method like this: `isBeforeInTime(dateTime, ignoreMinutes: 5)`.
  /// This will ignore the minutes of the current [DateTime] and the [dateTime] by 5 minutes.
  /// So, if the current [DateTime] is `12:00 PM` and the [dateTime] is `12:04 PM`, the method will return `true`.
  /// But if the current [DateTime] is `12:00 PM` and the [dateTime] is `12:06 PM`, the method will return `false`.
  ///
  bool isBeforeInTime(DateTime dateTime, {int ignoreMinutes = 0}) {
    final DateTime firstValue = DateTime(
      2022,
      11,
      DateTimeUtils.isLateNight(hour: hour) ? 30 : 29,
      hour,
      minute - ignoreMinutes,
      second,
    );
    final DateTime secondValue = DateTime(
      2022,
      11,
      DateTimeUtils.isLateNight(hour: dateTime.hour) ? 30 : 29,
      dateTime.hour,
      dateTime.minute,
      dateTime.second,
    );

    return firstValue.isBefore(secondValue);
  }

  /// Returns day name of the current [DateTime].
  String getDayName(String? languageCode) {
    try {
      return DateFormat('EEEE', languageCode).format(this);
    } catch (_) {
      return DateFormat('EEEE', 'en').format(this);
    }
  }

  /// Helper to convert Eastern Arabic numerals to Western Arabic numerals.
  String _replaceEasternArabicDigits(String input) {
    const List<String> easternArabicDigits = <String>[
      '٠',
      '١',
      '٢',
      '٣',
      '٤',
      '٥',
      '٦',
      '٧',
      '٨',
      '٩',
    ];
    String formattedInput = input;
    for (int i = 0; i < easternArabicDigits.length; i++) {
      formattedInput = formattedInput.replaceAll(
        easternArabicDigits[i],
        i.toString(),
      );
    }
    return formattedInput;
  }

  /// Format the current [DateTime] to Hijri date format 'yyyy dd MMMM'.
  String getHijriDate({required String dateFormat, String? languageCode}) {
    try {
      final String format = dateFormat.replaceAll('MM', 'mm');

      // First set the locale before creating HijriCalendar
      try {
        HijriCalendar.setLocal(languageCode ?? 'ar');
      } catch (e) {
        // If locale is not supported, fallback to Arabic
        HijriCalendar.setLocal('ar');
      }

      final HijriCalendar date = HijriCalendar.fromDate(this);
      final String formatted = date.format(
        date.hYear,
        date.hMonth,
        date.hDay,
        format,
      );
      // Force Western digits for display consistency in headers
      return _replaceEasternArabicDigits(formatted);
    } catch (e) {
      // Ultimate fallback: return Gregorian date if Hijri conversion fails
      try {
        return DateFormat(dateFormat, 'ar').format(this);
      } catch (e) {
        return DateFormat(dateFormat, 'en').format(this);
      }
    }
  }

  /// Returns `true` if the current [DateTime] is in the past.
  bool get isPast => isBefore(DateTime.now());

  /// Get the time in hours and minutes.
  /// For example, if the current [DateTime] is `12:00 PM`, the method will return `12:00`.
  String get toHoursMinutes =>
      DateFormat('HH:mm', kEnLocale.languageCode).format(toUtc());

  /// Returns the date in the format of `yyyy-MM-dd`.
  /// For example, if the current [DateTime] is `2022-11-29 12:00:00`, the method will return `2022-11-29`.
  String get toServerDateOnlyFormat =>
      DateFormat('yyyy-MM-dd', kEnLocale.languageCode).format(toUtc());

  /// Returns the date in the format of `yyyy-MM-dd`. local time.
  /// For example, if the current [DateTime] is `2022-11-29 12:00:00`, the method will return `2022-11-29`.
  String get toLocalServerDateOnlyFormat =>
      DateFormat('yyyy-MM-dd', kEnLocale.languageCode).format(this);

  /// Returns the date in the format of `yyyy-MM-dd HH:mm:ss`.
  /// For example, if the current [DateTime] is `2022-11-29 12:00:00`, the method will return `2022-11-29 12:00:00`.
  String get toServerDateTimeOnlyFormat =>
      DateFormat('yyyy-MM-dd HH:mm:ss', kEnLocale.languageCode).format(toUtc());
}
