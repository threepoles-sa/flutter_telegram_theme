import 'package:easy_localization/easy_localization.dart';
import 'dart:ui' show Locale;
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

  /// for sticky headers
  String formatDateWithRelativeInfo({
    required String dateFormat,
    String languageCode = 'en',
  }) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime dateOnly = DateTime(year, month, day);

    // Calculate difference in days
    final int daysDifference = dateOnly.difference(today).inDays;

    // Check if we have relative information
    String? relativeInfo;

    if (daysDifference == 0) {
      // Today
      relativeInfo = LocaleKeys.today.tr();
    } else if (daysDifference == -1) {
      // Yesterday
      relativeInfo = LocaleKeys.yesterday.tr();
    } else if (daysDifference == 1) {
      // Tomorrow
      relativeInfo = LocaleKeys.tomorrow.tr();
    } else if (daysDifference >= 2 && daysDifference <= 3) {
      // 2-3 days after
      relativeInfo = LocaleKeys.days_after.tr(
        namedArgs: <String, String>{'count': daysDifference.toString()},
      );
    } else if (daysDifference <= -2 && daysDifference >= -3) {
      // 2-3 days before
      relativeInfo = LocaleKeys.days_before.tr(
        namedArgs: <String, String>{'count': daysDifference.abs().toString()},
      );
    }

    // If we have relative info, return it directly
    if (relativeInfo != null) {
      return relativeInfo;
    }

    // Otherwise, format the date normally
    String formattedDate;

    // Check if date is in current year
    if (year == now.year) {
      // Format: day month_name day_name (e.g., "14 Nov Friday")
      final String dayNumber = day.toString();
      String monthName;
      try {
        monthName = DateFormat('MMM', languageCode).format(this);
      } catch (_) {
        // Fallback to English if the provided locale is unsupported
        try {
          monthName = DateFormat('MMM', 'en').format(this);
        } catch (_) {
          // Ultimate fallback: numeric month
          monthName = month.toString();
        }
      }
      final String dayName = getDayName(languageCode);
      formattedDate = '$dayNumber $monthName $dayName';
    } else {
      // For dates not in current year, use full format
      final String dayName = getDayName(languageCode);
      final String dateStr = formatDate(dateFormat: dateFormat);
      formattedDate = '$dateStr $dayName';
    }

    return formattedDate;
  }

  /// for details
  String formatDateWithRelativeInfoForDetails({
    required String dateFormat,
    String languageCode = 'en',
  }) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime dateOnly = DateTime(year, month, day);

    // Calculate difference in days
    final int daysDifference = dateOnly.difference(today).inDays;

    // Format: "Day_Name Date"
    final String dayName = getDayName(languageCode);
    final String dateStr = formatDate(dateFormat: dateFormat);
    String formattedDate = '$dateStr $dayName';

    // Add relative information if within range
    String? relativeInfo;

    if (daysDifference == 0) {
      // Today
      relativeInfo = LocaleKeys.today.tr();
    } else if (daysDifference == -1) {
      // Yesterday
      relativeInfo = LocaleKeys.yesterday.tr();
    } else if (daysDifference == 1) {
      // Tomorrow
      relativeInfo = LocaleKeys.tomorrow.tr();
    } else if (daysDifference >= 2 && daysDifference <= 3) {
      // 2-3 days after
      relativeInfo = LocaleKeys.days_after.tr(
        namedArgs: <String, String>{'count': daysDifference.toString()},
      );
    } else if (daysDifference <= -2 && daysDifference >= -3) {
      // 2-3 days before
      relativeInfo = LocaleKeys.days_before.tr(
        namedArgs: <String, String>{'count': daysDifference.abs().toString()},
      );
    }

    if (relativeInfo != null) {
      formattedDate = '$formattedDate ($relativeInfo)';
    }

    return formattedDate;
  }

  /// Same as [formatDateWithRelativeInfo] but forces Western (0-9) digits
  /// when the provided [languageCode] is Arabic (starts with 'ar').
  String formatDateWithRelativeInfoLatin({
    required String dateFormat,
    String languageCode = 'en',
  }) {
    final String formatted = formatDateWithRelativeInfo(
      dateFormat: dateFormat,
      languageCode: languageCode,
    );
    return languageCode.startsWith('ar')
        ? _replaceEasternArabicDigits(formatted)
        : formatted;
  }

  /// Format with [pattern] using [languageCode] and force Western digits
  /// when [languageCode] starts with 'ar'. This is a lightweight helper
  /// for places that need locale-specific formatting but Western numerals.
  String formatWithLatinDigits(String pattern, [String languageCode = 'en']) {
    final String formatted = formatDate(
      dateFormat: pattern,
      languageCode: languageCode,
    );
    return languageCode.startsWith('ar')
        ? _replaceEasternArabicDigits(formatted)
        : formatted;
  }

  /// Format time using the locale-aware `DateFormat.jm` (e.g. 1:30 PM),
  /// then force Western digits when [locale.languageCode] starts with 'ar'.
  String formatLocalizedTimeWithLatin({
    required Locale locale,
    bool onlyAr = false,
  }) {
    String formatted;
    try {
      formatted = DateFormat.jm(locale.toLanguageTag()).format(this);
    } catch (_) {
      formatted = formatDateToTime(
        timeFormat: 'HH:mm',
        onlyAr: onlyAr,
        languageCode: locale.languageCode,
      );
    }
    return locale.languageCode.startsWith('ar')
        ? _replaceEasternArabicDigits(formatted)
        : formatted;
  }

  /// Same as [formatDateWithRelativeInfoForDetails] but forces Western digits
  /// when the provided [languageCode] is Arabic (starts with 'ar').
  String formatDateWithRelativeInfoForDetailsLatin({
    required String dateFormat,
    String languageCode = 'en',
  }) {
    final String formatted = formatDateWithRelativeInfoForDetails(
      dateFormat: dateFormat,
      languageCode: languageCode,
    );
    return languageCode.startsWith('ar')
        ? _replaceEasternArabicDigits(formatted)
        : formatted;
  }

  /// Formats time similar to [formatDateToTime] but forces Western digits
  /// when the provided [languageCode] is Arabic (starts with 'ar').
  String formatDateToTimeWithLatinDigits({
    required String timeFormat,
    bool onlyAr = false,
    String languageCode = 'en',
  }) {
    final String formatted = formatDateToTime(
      timeFormat: timeFormat,
      onlyAr: onlyAr,
      languageCode: languageCode,
    );
    return languageCode.startsWith('ar')
        ? _replaceEasternArabicDigits(formatted)
        : formatted;
  }
}
