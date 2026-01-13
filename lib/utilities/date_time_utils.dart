import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/reservation_period.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:timezone/timezone.dart' as tz;

/// Class for handling date and time related operations
final class DateTimeUtils {
  DateTimeUtils._();

  static const UserPreferences userPreferences = UserPreferences();

  static DateFormat? _timeFormat;
  static DateFormat get timeFormat {
    if (_timeFormat != null) return _timeFormat!;
    try {
      // Always use English locale for time format to avoid unsupported locale errors
      _timeFormat = DateFormat(userPreferences.timeFormat, 'en');
      return _timeFormat!;
    } catch (e) {
      // Ultimate fallback
      _timeFormat = DateFormat('h:mm a', 'en');
      return _timeFormat!;
    }
  }

  static DateFormat? _dateFormat;
  static DateFormat get dateFormat {
    if (_dateFormat != null) return _dateFormat!;
    try {
      // Always use English locale for date format to avoid unsupported locale errors
      _dateFormat = DateFormat(userPreferences.dateFormat, 'en');
      return _dateFormat!;
    } catch (e) {
      // Ultimate fallback
      _dateFormat = DateFormat('yyyy-MM-dd', 'en');
      return _dateFormat!;
    }
  }

  /// Reset cached date formats when locale changes
  static void resetFormats() {
    _timeFormat = null;
    _dateFormat = null;
  }

  /// Convert any Arabic-Indic or Extended Arabic-Indic digits to ASCII Latin digits.
  static String toLatinDigits(String input) {
    const List<String> arabicIndic = <String>[
      '\u0660',
      '\u0661',
      '\u0662',
      '\u0663',
      '\u0664',
      '\u0665',
      '\u0666',
      '\u0667',
      '\u0668',
      '\u0669',
    ];
    const List<String> extendedArabicIndic = <String>[
      '\u06F0',
      '\u06F1',
      '\u06F2',
      '\u06F3',
      '\u06F4',
      '\u06F5',
      '\u06F6',
      '\u06F7',
      '\u06F8',
      '\u06F9',
    ];
    String out = input;
    for (int i = 0; i < 10; i++) {
      out = out.replaceAll(arabicIndic[i], i.toString());
      out = out.replaceAll(extendedArabicIndic[i], i.toString());
    }
    return out;
  }

  /// Converts nullable DateTime to non-nullable DateTime
  static DateTime dateTimeAsIs(DateTime? dateTime) => dateTime as DateTime;

  /// Returns the index of the current day in the week (Sunday = 0, Monday = 1, Tuesday = 2, ...)
  static int getCurrentWeekDayIndex() {
    int currentWeekIndex = DateTime.now().weekday;
    if (currentWeekIndex == 7) {
      currentWeekIndex = 0;
    }
    return currentWeekIndex;
  }

  /// Formats DateTime to hours and minutes
  static String formatDateToHoursMinutes(DateTime date) =>
      timeFormat.format(date);

  /// Rounds DateTime to the nearest value based on the given roundValue
  DateTime nearestValue(DateTime val, int roundValue) => DateTime(
    val.year,
    val.month,
    val.day,
    val.hour,
    <int>[0, 30, 60][(val.minute / roundValue).round()],
  );

  /// Checks if the given hour is considered as late night (before 5 AM)
  static bool isLateNight({required int hour}) {
    if (hour < 5) {
      return true;
    } else {
      return false;
    }
  }

  /// Converts a string to DateTime
  static DateTime convertStringToDate(String dateString) {
    final String hoursString = dateString.split(':')[0];
    final String minutesString = dateString.split(':')[1];
    DateTime date = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      int.parse(hoursString),
      int.parse(minutesString),
    );
    return date;
  }

  // /// Generates booked timeslots based on the given reservations and interval
  // static List<String> generateBookedTimeslots(
  //   List<BookedReservation> reservations,
  //   int interval,
  // ) {
  //   List<String> timeslots = <String>[];
  //   for (int i = 0; i < reservations.length; i++) {
  //     if (i < reservations.length - 1) {
  //       if (reservations[i + 1].startTime!.getDifferenceInMinutes(
  //                 reservations[i].finishTime!,
  //               ) <
  //           interval) {
  //         timeslots.add(formatDateToHoursMinutes(reservations[i].finishTime!));
  //         timeslots
  //             .add(formatDateToHoursMinutes(reservations[i + 1].startTime!));
  //       }
  //     } else {
  //       timeslots.add(formatDateToHoursMinutes(reservations.last.startTime!));
  //     }
  //   }
  //   return timeslots;
  // }

  /// Generates ReservationPeriod objects based on the given timeSlots
  static List<ReservationPeriod> getSpacesPeriods(List<String> timeSlots) {
    List<ReservationPeriod> periods = <ReservationPeriod>[];
    for (int i = 0; i < timeSlots.length; i++) {
      if (i < timeSlots.length - 1) {
        periods.add(
          ReservationPeriod(
            from: convertStringToDate(timeSlots[i]),
            to: convertStringToDate(timeSlots[i + 1]),
          ),
        );
      }
    }
    return periods;
  }

  // /// Sorts the list of booked reservations by date
  // static List<BookedReservation> sortBookedReservationsByDate(
  //   List<BookedReservation> booked,
  // ) {
  //   booked.sort(
  //     (BookedReservation a, BookedReservation b) =>
  //         a.startTime!.compareTo(b.startTime!),
  //   );
  //   return booked;
  // }

  /// Converts a string to TimeOfDay
  static TimeOfDay convertStringToTimeofDay(String value) {
    final List<String> hoursAndMinutes = value.split(':');
    return TimeOfDay(
      hour: int.parse(
        hoursAndMinutes[0].substring(0, hoursAndMinutes[0].length),
      ),
      minute: int.parse(hoursAndMinutes[1].substring(0, 2)),
    );
  }

  /// Formats TimeOfDay to string
  static String formatTimeofDay(BuildContext context, TimeOfDay value) =>
      value.format(context);

  /// Formats DateTime to string
  static String formatDate(DateTime date) {
    try {
      return dateFormat.format(date);
    } catch (e) {
      // Fallback to English if locale is not supported
      try {
        return DateFormat(userPreferences.dateFormat, 'en').format(date);
      } catch (e) {
        // Ultimate fallback to ISO format
        return date.toString().split(' ')[0];
      }
    }
  }

  /// Formats DateTime to time string with AM/PM translated based on the given locale.
  /// - [onlyAr] if true, it will return the time with AM/PM translated to Arabic only.
  static String formatDateToTime({
    required DateTime date,
    bool onlyAr = false,
  }) => onlyAr
      ? timeFormat.format(date).replaceFirst('AM', 'ص').replaceFirst('PM', 'م')
      : timeFormat
            .format(date)
            .replaceFirst('AM', LocaleKeys.am.tr())
            .replaceFirst('PM', LocaleKeys.pm.tr());

  /// Formats DateTime to time string with AM/PM translated based on the given locale with date.
  /// - [onlyAr] if true, it will return the time with AM/PM translated to Arabic only.
  static String formatDateWithTime({
    required DateTime date,
    bool onlyAr = false,
  }) => onlyAr
      ? '${timeFormat.format(date).replaceFirst('AM', 'ص').replaceFirst('PM', 'م')} | ${formatDate(date)}'
      : '${timeFormat.format(date).replaceFirst('AM', LocaleKeys.am.tr()).replaceFirst('PM', LocaleKeys.pm.tr())} | ${formatDate(date)}';

  /// Translates AM and PM in the given time string based on the given context
  static String translateAMandPM(String time) => time
      .replaceFirst('AM', LocaleKeys.am.tr())
      .replaceFirst('PM', LocaleKeys.pm.tr());

  /// Formats DateTime to time string with AM/PM translated based on the given locale with date.
  /// param:
  /// - [value] the value of the time HHmm, example: 2200
  static DateTime parseGoogleMapsPeriod(String value) =>
      DateTime.now().copyWith(
        hour: int.parse(value.substring(0, 2)),
        minute: int.parse(value.substring(2)),
      );

  /// Returns seconds from the given seconds as an [int]
  /// - [seconds] the seconds to convert
  ///
  /// Example:
  /// 100 => 1:40
  ///
  static String formatIntToTime(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remainingSeconds = seconds % 60;

    final String minutesStr = minutes.toString().padLeft(2, '0');
    final String secondsStr = remainingSeconds.toString().padLeft(2, '0');

    return '$minutesStr:$secondsStr';
  }

  /// Get [Period] from the given [String] day.
  /// example: '09:00-13:00' => [DateTime] 09:00, [DateTime] 13:00
  ///
  static Period getPeriodFromString(String day) {
    final List<String> periods = day.split('-');
    return Period(
      from: convertStringToDate(periods[0]),
      to: convertStringToDate(periods[1]),
    );
  }

  /// Returns the month name based on the given locale and month string
  static String? getMonthName({
    required String languageCode,
    required String month,
  }) => languageCode == 'ar' ? arMonths[month] : enMonths[month];

  static String? getMonthNameFromIndex({
    required int month,
    String? languageCode,
  }) {
    final int monthIndex = month++;
    return languageCode == null
        ? enMonths.values.toList()[monthIndex].tr()
        : languageCode == 'ar'
        ? arMonths.values.toList()[monthIndex]
        : enMonths.values.toList()[monthIndex];
  }

  /// Parsing date time from server.
  /// It converts the given date time string to a [DateTime] object, then converts it to local time.
  ///
  /// - [dateTimeString] the date time string to parse
  ///
  static DateTime parseServerDateTime(String dateTimeString) {
    // Try parsing as provided first (handles cases with fractional seconds and/or timezone)
    DateTime? parsed = DateTime.tryParse(dateTimeString);
    if (parsed != null) return parsed.toLocal();

    // Detect if string already contains timezone information (Z or +hh:mm / -hh:mm)
    final String trimmed = dateTimeString.trim();
    final bool hasZ = trimmed.toUpperCase().endsWith('Z');
    final bool hasOffset = RegExp(r'[\+\-]\d{2}:?\d{2}\$').hasMatch(trimmed);

    // Only append fractional seconds + Z when there is no timezone info
    final String candidate = (hasZ || hasOffset) ? trimmed : '$trimmed.000000Z';

    parsed = DateTime.tryParse(candidate);
    return parsed?.toLocal() ?? DateTime.now();
  }

  static final Map<String, String> arMonths = <String, String>{
    'January': 'يناير',
    'February': 'فبراير',
    'March': 'مارس',
    'April': 'أبريل',
    'May': 'مايو',
    'June': 'يونيو',
    'July': 'يوليو',
    'August': 'أغسطس',
    'September': 'سبتمبر',
    'October': 'أكتوبر',
    'November': 'نوفمبر',
    'December': 'ديسمبر',
  };

  static final Map<String, String> enMonths = <String, String>{
    'January': 'January',
    'February': 'February',
    'March': 'March',
    'April': 'April',
    'May': 'May',
    'June': 'June',
    'July': 'July',
    'August': 'August',
    'September': 'September',
    'October': 'October',
    'November': 'November',
    'December': 'December',
  };

  static const List<String> months = <String>[
    'january',
    'february',
    'march',
    'april',
    'may',
    'june',
    'july',
    'august',
    'september',
    'october',
    'november',
    'december',
  ];

  static String? getWeekDayName({
    required String languageCode,
    required String weekDay,
  }) => languageCode == 'ar' ? arWeekDays[weekDay] : enWeekDays[weekDay];

  /// Returns the week day name based on the given locale and week day string
  /// - [languageCode] the language code to use for translation
  /// - [weekDay] the index of the week day, Sunday = 0, Monday = 1, Tuesday = 2, ...
  static String? getWeekDayNameFromIndex({
    required int weekDay,
    String? languageCode,
  }) => weekDay > 6
      ? enWeekDays.keys.last.tr()
      : languageCode == null
      ? enWeekDays.values.toList()[weekDay].tr()
      : languageCode == 'ar'
      ? arWeekDays.values.toList()[weekDay]
      : enWeekDays.values.toList()[weekDay];

  static const Map<String, String> enWeekDays = <String, String>{
    'Sunday': 'Sunday',
    'Monday': 'Monday',
    'Tuesday': 'Tuesday',
    'Wednesday': 'Wednesday',
    'Thursday': 'Thursday',
    'Friday': 'Friday',
    'Saturday': 'Saturday',
  };

  static const List<String> weekDays = <String>[
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
  ];

  static const Map<String, String> arWeekDays = <String, String>{
    'Sunday': 'الأحد',
    'Monday': 'الإثنين',
    'Tuesday': 'الثلاثاء',
    'Wednesday': 'الأربعاء',
    'Thursday': 'الخميس',
    'Friday': 'الجمعة',
    'Saturday': 'السبت',
  };

  static ITimezoneService get _timezoneService => GetIt.I<ITimezoneService>();

  /// Returns the index of the current day in the week based on salon timezone
  /// (Sunday = 0, Monday = 1, Tuesday = 2, ...)
  static int getCurrentWeekDayIndexInSalonTime() {
    try {
      final String? countryCode = GetIt.I<AppServices>().salon?.countryCode;
      // Use timezone service's nowInTimezone to get the salon-local weekday
      final tz.TZDateTime now = _timezoneService.nowInTimezone(countryCode);
      return now.weekday % 7;
    } catch (_) {
      // Fallback to device local time if salon info or service is unavailable
      int currentWeekIndex = DateTime.now().weekday;
      if (currentWeekIndex == 7) {
        currentWeekIndex = 0;
      }
      return currentWeekIndex;
    }
  }

  /// Returns the current DateTime in salon timezone
  static DateTime getCurrentTimeInSalonTimezone() {
    try {
      final String? countryCode = GetIt.I<AppServices>().salon?.countryCode;
      // Return the timezone-aware TZDateTime so its offset represents the salon timezone
      final tz.TZDateTime salonTime = _timezoneService.nowInTimezone(
        countryCode,
      );
      logger.d(
        'Current salon time: ${salonTime.isUtc} (countryCode: $countryCode)',
      );
      return salonTime;
    } catch (_) {
      // Fallback to device local time if salon info or service is unavailable
      return DateTime.now();
    }
  }
}
