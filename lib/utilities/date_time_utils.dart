/// Dart code for date and time utilities
library;

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:salon_template/data/models/appointment_period.dart';
import 'package:salon_template/data/models/booked_appointment.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/l10n/l10n_extension.dart';

class DateTimeUtilities {
  /// Class for handling date and time related operations

  static const UserPreferences userPreferences = UserPreferences();
  static DateFormat timeFormat = DateFormat(userPreferences.timeFormat);
  static DateFormat dateFormat = DateFormat(userPreferences.dateFormat);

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

  /// Calculates the difference in minutes between two DateTime objects
  static int getDifferenceInMinutes(DateTime firstDate, DateTime secondDate) {
    int difference = 0;
    firstDate = DateTime(
      2022,
      11,
      isLateNight(hour: firstDate.hour) ? 30 : 29,
      firstDate.hour,
      firstDate.minute,
      firstDate.second,
    );
    secondDate = DateTime(
      2022,
      11,
      isLateNight(hour: secondDate.hour) ? 30 : 29,
      secondDate.hour,
      secondDate.minute,
      secondDate.second,
    );
    difference = firstDate.difference(secondDate).inMinutes;
    return difference;
  }

  /// Checks if the given hour is considered as late night (before 5 AM)
  static bool isLateNight({required int hour}) {
    if (hour < 5) {
      return true;
    } else {
      return false;
    }
  }

  /// Checks if the first DateTime is before the second DateTime in time
  static bool isBeforeInTime(
    DateTime firstDate,
    DateTime secondDate, {
    int ignoreMinutes = 0,
  }) {
    bool isBefore = false;
    firstDate = DateTime(
      2022,
      11,
      isLateNight(hour: firstDate.hour) ? 30 : 29,
      firstDate.hour,
      firstDate.minute - ignoreMinutes,
      firstDate.second,
    );
    secondDate = DateTime(
      2022,
      11,
      isLateNight(hour: secondDate.hour) ? 30 : 29,
      secondDate.hour,
      secondDate.minute,
      secondDate.second,
    );
    isBefore = firstDate.isBefore(secondDate);
    return isBefore;
  }

  /// Checks if the first DateTime is after the second DateTime in time
  static bool isAfterInTime(DateTime firstDate, DateTime secondDate) {
    bool isAfter = false;
    firstDate = DateTime(
      2022,
      11,
      isLateNight(hour: firstDate.hour) ? 30 : 29,
      firstDate.hour,
      firstDate.minute,
      firstDate.second,
    );
    secondDate = DateTime(
      2022,
      11,
      isLateNight(hour: secondDate.hour) ? 30 : 29,
      secondDate.hour,
      secondDate.minute,
      secondDate.second,
    );
    isAfter = firstDate.isAfter(secondDate);
    return isAfter;
  }

  /// Formats DateTime to numbers type (yyyy/MM/dd)
  static String formatDateToNumbersType(DateTime date) =>
      '${date.year}/${date.month}/${date.day}';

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

  /// Generates booked timeslots based on the given appointments and interval
  static List<String> generateBookedTimeslots(
    List<BookedAppointment> appointments,
    int interval,
  ) {
    List<String> timeslots = <String>[];
    for (int i = 0; i < appointments.length; i++) {
      if (i < appointments.length - 1) {
        if (getDifferenceInMinutes(
              appointments[i + 1].startTime!,
              appointments[i].finishTime!,
            ) <
            interval) {
          timeslots.add(formatDateToHoursMinutes(appointments[i].finishTime!));
          timeslots
              .add(formatDateToHoursMinutes(appointments[i + 1].startTime!));
        }
      } else {
        timeslots.add(formatDateToHoursMinutes(appointments.last.startTime!));
      }
    }
    return timeslots;
  }

  /// Generates AppointmentPeriod objects based on the given timeSlots
  static List<AppointmentPeriod> getSpacesPeriods(List<String> timeSlots) {
    List<AppointmentPeriod> periods = <AppointmentPeriod>[];
    for (int i = 0; i < timeSlots.length; i++) {
      if (i < timeSlots.length - 1) {
        periods.add(
          AppointmentPeriod(
            from: convertStringToDate(timeSlots[i]),
            to: convertStringToDate(timeSlots[i + 1]),
          ),
        );
      }
    }
    return periods;
  }

  /// Returns the month name from a DateTime object
  static String getMonthNameFromDT(DateTime dateTime) =>
      DateFormat('MMMM').format(dateTime);

  /// Sorts the list of booked appointments by date
  static List<BookedAppointment> sortBookedAppointmentsByDate(
    List<BookedAppointment> booked,
  ) {
    booked.sort(
      (BookedAppointment a, BookedAppointment b) =>
          a.startTime!.compareTo(b.startTime!),
    );
    return booked;
  }

  /// Checks if two DateTime objects are in the same month and year
  static bool areTheyInSameMonth(
    DateTime firstDate,
    DateTime secondDate,
  ) =>
      firstDate.year == secondDate.year && firstDate.month == secondDate.month;

  /// Checks if two DateTime objects are in the same day, month, and year
  static bool areTheyInSameDay(
    DateTime firstDate,
    DateTime secondDate,
  ) =>
      firstDate.day == secondDate.day &&
      firstDate.month == secondDate.month &&
      firstDate.year == secondDate.year;

  /// Checks if two DateTime objects are in the same moment (minute, hour, day, month, and year)
  static bool areTheyInSameMoment(
    DateTime firstDate,
    DateTime secondDate,
  ) =>
      firstDate.minute == secondDate.minute &&
      firstDate.hour == secondDate.hour &&
      firstDate.day == secondDate.day &&
      firstDate.month == secondDate.month &&
      firstDate.year == secondDate.year;

  /// Converts a string to TimeOfDay
  static TimeOfDay convertStringToTimeofDay(String value) {
    final List<String> hoursAndMinutes = value.split(':');
    return TimeOfDay(
      hour:
          int.parse(hoursAndMinutes[0].substring(0, hoursAndMinutes[0].length)),
      minute: int.parse(hoursAndMinutes[1].substring(0, 2)),
    );
  }

  /// Formats TimeOfDay to string
  static String formatTimeofDay(BuildContext context, TimeOfDay value) =>
      value.format(context);

  /// Formats DateTime to string
  static String formatDate(DateTime date) => dateFormat.format(date);

  /// Formats DateTime to time string with AM/PM translated based on the given locale
  static String formatDateToTime(
          {required AppLocalizations l10n,
          required DateTime date,
          bool onlyAr = false,}) =>
      onlyAr
          ? timeFormat
              .format(date)
              .replaceFirst('AM', 'ص')
              .replaceFirst('PM', 'م')
          : timeFormat
              .format(date)
              .replaceFirst('AM', l10n.am)
              .replaceFirst('PM', l10n.pm);

  /// Translates AM and PM in the given time string based on the given context
  static String? translateAMandPM(
    AppLocalizations l10n,
    String time,
  ) =>
      time.replaceFirst('AM', l10n.am).replaceFirst('PM', l10n.pm);

  /// Returns the month name based on the given locale and month string
  static String? getMonthName({required String local, required String month}) =>
      local == 'ar' ? arMonths[month] : enMonths[month];

  static String? getMonthNameFromIndex({
    required String local,
    required int month,
  }) {
    final int monthIndex = month++;
    return local == 'ar'
        ? arMonths.values.toList()[monthIndex]
        : enMonths.values.toList()[monthIndex];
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
}
