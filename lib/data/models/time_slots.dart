import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/reservation_period.dart';
import 'package:salon_template/data/models/booked_reservation.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class TimeSlots {
  DateTime startTime;
  DateTime? finishTime;
  DateTime closeTime;
  List<BookedReservation> sortedBookedReservations;
  int interval;
  List<String> result = <String>[];
  List<ReservationPeriod> exceptionalResult = <ReservationPeriod>[];
  int ignoreMinutes;

  TimeSlots(
    this.startTime,
    this.closeTime,
    this.sortedBookedReservations,
    this.interval, {
    this.ignoreMinutes = 0,
  });

  List<String> generateSalonTimeSlots() {
    if (closeTime.isBeforeInTime(DateTime.now())) {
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
     * ignore if reservation in past
     * */
    // sortedBookedppointments
    //     .removeWhere((element) => element.finishTime!.isBefore(DateTime.now()));
    bool comparing = true;

    /**
     * updating start and finish time and keep checking each to the reservation,
     * unless it's return false then stop checking (depend on conditions in the method),
     * and move to the next loop to just adding
     * */
    while (comparing && sortedBookedReservations.isNotEmpty) {
      comparing = checkWithReservations();
    }

    /**
     * if there is no reservation or no need to check with reservations,
     *  keep adding until hit the close time
     *  */

    while (closeTime.getDifferenceInMinutes(startTime) > interval) {
      result.add(DateTimeUtilities.formatDateToHoursMinutes(startTime));
      startTime = startTime.add(Duration(minutes: interval));
      finishTime = finishTime!.add(Duration(minutes: interval));
    }

    return result.toSet().toList();
  }

  /// compare time slot to reservations and return if to continue compare next one or not
  ///
  bool checkWithReservations() {
    for (BookedReservation reservation in sortedBookedReservations) {
      /**
       * stop when time reach close time
       * */
      if (closeTime.getDifferenceInMinutes(startTime) > interval) {
        bool isFinishBeforeStart = finishTime!.isBeforeInTime(
          reservation.startTime!,
          ignoreMinutes: ignoreMinutes,
        );
        bool isStartAfterFinish =
            startTime.isAfterInTime(reservation.finishTime!);

        // for exceptionalTimes
        bool isStartBeforeStartAndLessThanEnough =
            startTime.getDifferenceInMinutes(
                  reservation.startTime!,
                ) <
                (interval - ignoreMinutes);

        /**
         * case 1 : starting and finishing before reservation
         * */
        if (isFinishBeforeStart) {
          result.add(DateTimeUtilities.formatDateToHoursMinutes(startTime));
          startTime = startTime.add(Duration(minutes: interval));
          finishTime = finishTime!.add(Duration(minutes: interval));
          return true;
        }

        /**
         * case 2 :  starting and finishing after reservation
         * ( return false to tell there is no need
         * to continue checking with reservations next time)
         * */
        if (isStartAfterFinish &&
            reservation.finishTime!
                .add(const Duration(minutes: 1))
                .isBeforeInTime(
                  closeTime,
                  ignoreMinutes: ignoreMinutes,
                )) {
          result.add(
            DateTimeUtilities.formatDateToHoursMinutes(
              reservation.finishTime!,
            ),
          );
          startTime = reservation.finishTime!;
          finishTime = reservation.finishTime!.add(Duration(minutes: interval));
          return false;
        }

        /**
         * special case : for saving time can be booked, but it is less than interval
         * **/
        if (isStartBeforeStartAndLessThanEnough) {
          int localInterval = reservation.startTime!.getDifferenceInMinutes(
            startTime,
          );
          if (localInterval > 0) {
            exceptionalResult.add(
              ReservationPeriod(
                from: startTime,
                to: startTime.add(Duration(minutes: localInterval)),
                duration: Duration(minutes: localInterval),
              ),
            );
          }
        }

        /**
         * case 3 : if non of before condition meet continue from reservation's finish time
         * */

        startTime = reservation.finishTime!.add(const Duration(minutes: 1));
        finishTime = startTime.add(Duration(minutes: interval));
      } else {
        // stop checking next, it will be close !
        return false;
      }
    }

    return true;
  }
}
