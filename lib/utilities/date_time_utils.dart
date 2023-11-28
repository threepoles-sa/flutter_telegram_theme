import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:salon_template/data/models/appointment_period.dart';
import 'package:salon_template/data/models/booked_appointment.dart';
import 'package:salon_template/data/models/user_preferences.dart';

class DateTimeUtilities {
  static const UserPreferences userPreferences = UserPreferences();
  static DateFormat timeFormat = DateFormat(userPreferences.timeFormat);
  static DateFormat dateFormat = DateFormat(userPreferences.dateFormat);

  static DateTime dateTimeAsIs(DateTime? dateTime) => dateTime as DateTime;

  /// Sunday = 0, Monday = 1, Tuesday = 2 ...
  static int getCurrentWeekDayIndex() {
    int currentWeekIndex = DateTime.now().weekday;
    if (currentWeekIndex == 7) {
      currentWeekIndex = 0;
    }

    return currentWeekIndex;
  }

  static String formatDateToHoursMinutes(DateTime date) =>
      timeFormat.format(date);

  DateTime nearestValue(DateTime val, int roundValue) => DateTime(
        val.year,
        val.month,
        val.day,
        val.hour,
        <int>[0, 30, 60][(val.minute / roundValue).round()],
      );

  /// Used to compare time regardless of the date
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

  static bool isLateNight({required int hour}) {
    if (hour < 5) {
      return true;
    } else {
      return false;
    }
  }

  /// Used to compare time regardless of the date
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

  /// Used to compare time regardless of the date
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

  static String formatDateToNumbersType(DateTime date) =>
      '${date.year}/${date.month}/${date.day}';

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

  /// Returns month name from DateTime object
  static String getMonthNameFromDT(DateTime dateTime) =>
      DateFormat('MMMM').format(dateTime);

  static List<BookedAppointment> sortBookedAppointmentsByDate(
    List<BookedAppointment> booked,
  ) {
    booked.sort(
      (BookedAppointment a, BookedAppointment b) =>
          a.startTime!.compareTo(b.startTime!),
    );

    return booked;
  }

  /// Compares two DateTime objects by month, and year
  static bool areTheyInSameMonth(
    DateTime firstDate,
    DateTime secondDate,
  ) =>
      firstDate.year == secondDate.year && firstDate.month == secondDate.month;

  /// Compares two DateTime objects by hour, day, month, and year
  static bool areTheyInSameDay(
    DateTime firstDate,
    DateTime secondDate,
  ) =>
      firstDate.day == secondDate.day &&
      firstDate.month == secondDate.month &&
      firstDate.year == secondDate.year;

  /// Compares two DateTime objects by minute, hour, day, month, and year
  static bool areTheyInSameMoment(
    DateTime firstDate,
    DateTime secondDate,
  ) =>
      firstDate.minute == secondDate.minute &&
      firstDate.hour == secondDate.hour &&
      firstDate.day == secondDate.day &&
      firstDate.month == secondDate.month &&
      firstDate.year == secondDate.year;

  static TimeOfDay convertStringToTimeofDay(String value) {
    final List<String> hoursAndMinutes = value.split(":");
    return TimeOfDay(
      hour:
          int.parse(hoursAndMinutes[0].substring(0, hoursAndMinutes[0].length)),
      minute: int.parse(hoursAndMinutes[1].substring(0, 2)),
    );
  }

  static String formatTimeofDay(BuildContext context, TimeOfDay value) =>
      value.format(context);

  static String formatDate(DateTime date) => dateFormat.format(date);

  static String formatDateToTime(AppLocalizations locale, DateTime date) =>
      timeFormat
          .format(date)
          .replaceFirst('AM', locale.am)
          .replaceFirst('PM', locale.pm);

  static String translateAMandPM(String time, context) => time
      .replaceFirst('AM', AppLocalizations.of(context)!.am)
      .replaceFirst('PM', AppLocalizations.of(context)!.pm);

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
    "January": "يناير",
    "February": "فبراير",
    "March": "مارس",
    "April": "أبريل",
    "May": "مايو",
    "June": "يونيو",
    "July": "يوليو",
    "August": "أغسطس",
    "September": "سبتمبر",
    "October": "أكتوبر",
    "November": "نوفمبر",
    "December": "ديسمبر",
  };

  static final Map<String, String> enMonths = <String, String>{
    "January": "January",
    "February": "February",
    "March": "March",
    "April": "April",
    "May": "May",
    "June": "June",
    "July": "July",
    "August": "August",
    "September": "September",
    "October": "October",
    "November": "November",
    "December": "December",
  };
}
