import 'package:salon_template/data/models/appointment_period.dart';
import 'package:salon_template/data/models/booked_appointment.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class TimeSlots {
  DateTime startTime;
  DateTime? finishTime;
  DateTime closeTime;
  List<BookedAppointment> sortedBookedAppointments;
  int interval;
  List<String> result = <String>[];
  List<AppointmentPeriod> exceptionalResult = <AppointmentPeriod>[];
  int ignoreMinutes;

  TimeSlots(
    this.startTime,
    this.closeTime,
    this.sortedBookedAppointments,
    this.interval, {
    this.ignoreMinutes = 0,
  });

  List<String> generateSalonTimeSlots() {
    if (DateTimeUtilities.isBeforeInTime(closeTime, DateTime.now())) {
      return result;
    }

    // if (isBeforeInTime(startTime, DateTime.now())) {
    //   startTime = DateTime.now();
    // }

    finishTime = startTime.add(Duration(minutes: interval));
    /**
     * for minutes difference
     * */
    int ignoreMinutes = 3;
    closeTime = closeTime.add(Duration(minutes: ignoreMinutes));

    /**
     * ignore if appointment in past
     * */
    // sortedBookedppointments
    //     .removeWhere((element) => element.finishTime!.isBefore(DateTime.now()));
    bool comparing = true;

    /**
     * updating start and finish time and keep checking each to the appointment,
     * unless it's return false then stop checking (depend on conditions in the method),
     * and move to the next loop to just adding
     * */
    while (comparing && sortedBookedAppointments.isNotEmpty) {
      comparing = checkWithAppointments();
    }

    /**
     * if there is no appointment or no need to check with appointments,
     *  keep adding until hit the close time
     *  */

    while (DateTimeUtilities.getDifferenceInMinutes(closeTime, startTime) >
        interval) {
      result.add(DateTimeUtilities.formatDateToHoursMinutes(startTime));
      startTime = startTime.add(Duration(minutes: interval));
      finishTime = finishTime!.add(Duration(minutes: interval));
    }

    return result.toSet().toList();
  }

  /// compare time slot to appointments and return if to continue compare next one or not
  ///
  bool checkWithAppointments() {
    for (BookedAppointment appointment in sortedBookedAppointments) {
      /**
       * stop when time reach close time
       * */
      if (DateTimeUtilities.getDifferenceInMinutes(closeTime, startTime) >
          interval) {
        bool isFinishBeforeStart = DateTimeUtilities.isBeforeInTime(
          finishTime!,
          appointment.startTime!,
          ignoreMinutes: ignoreMinutes,
        );
        bool isStartAfterFinish =
            DateTimeUtilities.isAfterInTime(startTime, appointment.finishTime!);

        // for exceptionalTimes
        bool isStartBeforeStartAndLessThanEnough =
            DateTimeUtilities.getDifferenceInMinutes(
                  startTime,
                  appointment.startTime!,
                ) <
                (interval - ignoreMinutes);

        /**
         * case 1 : starting and finishing before appointment
         * */
        if (isFinishBeforeStart) {
          result.add(DateTimeUtilities.formatDateToHoursMinutes(startTime));
          startTime = startTime.add(Duration(minutes: interval));
          finishTime = finishTime!.add(Duration(minutes: interval));
          return true;
        }

        /**
         * case 2 :  starting and finishing after appointment
         * ( return false to tell there is no need
         * to continue checking with appointments next time)
         * */
        if (isStartAfterFinish &&
            DateTimeUtilities.isBeforeInTime(
              appointment.finishTime!.add(const Duration(minutes: 1)),
              closeTime,
              ignoreMinutes: ignoreMinutes,
            )) {
          result.add(
            DateTimeUtilities.formatDateToHoursMinutes(
              appointment.finishTime!,
            ),
          );
          startTime = appointment.finishTime!;
          finishTime = appointment.finishTime!.add(Duration(minutes: interval));
          return false;
        }

        /**
         * special case : for saving time can be booked, but it is less than interval
         * **/
        if (isStartBeforeStartAndLessThanEnough) {
          int localInterval = DateTimeUtilities.getDifferenceInMinutes(
            appointment.startTime!,
            startTime,
          );
          if (localInterval > 0) {
            exceptionalResult.add(
              AppointmentPeriod(
                from: startTime,
                to: startTime.add(Duration(minutes: localInterval)),
                duration: Duration(minutes: localInterval),
              ),
            );
          }
        }

        /**
         * case 3 : if non of before condition meet continue from appointment's finish time
         * */

        startTime = appointment.finishTime!.add(const Duration(minutes: 1));
        finishTime = startTime.add(Duration(minutes: interval));
      } else {
        // stop checking next, it will be close !
        return false;
      }
    }

    return true;
  }
}
