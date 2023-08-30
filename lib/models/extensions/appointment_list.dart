import '../../utilities/date_time_utils.dart';
import '../appointment.dart';
import '../appointment_filter.dart';
import '../specialist.dart';

extension AppointmentList on List<Appointment> {
  /// This method responsible to return list separated based on their start time.
  /// Key => String of day
  /// Value => appointment starts in this day
  Map<String, List<Appointment>> groupIntoDays() {
    Map<String, List<Appointment>> daysGroups = {};

    for (int index = 0; index < length; index++) {
      final currentAppointment = this[(length - 1) - index];
      final String currentDay =
          DateTimeUtilities.formatDate(currentAppointment.startTime);

      // Insert appointment to their start time
      if (daysGroups.containsKey(currentDay)) {
        daysGroups[currentDay]?.add(currentAppointment);
      } else {
        daysGroups[currentDay] = [currentAppointment];
      }
    }

    // Returning map sorted by start date
    return Map.fromEntries(daysGroups.entries.toList()
      ..sort((appointment1, appointment2) =>
          appointment2.key.compareTo(appointment1.key)));
  }

  /// Filter list based on payment method
  List<Appointment> paymentMethodsFilter(List<PaymentMethod> paymentMethods) {
    return where((appointment) => paymentMethods
        .where(
            (paymentMethod) => paymentMethod.name == appointment.paymentMethod)
        .isNotEmpty).toList();
  }

  /// Filter list based on specialist IDs
  List<Appointment> specialistFilter(List<String> specialistsIds) {
    return where((appointment) =>
        specialistsIds.any((id) => id == appointment.specialistId)).toList();
  }

  /// Filter list based on services
  List<Appointment> servicesFilter(List<String> servicesIds) {
    return where((appointment) => appointment.services
        .any((element) => servicesIds.contains(element.serviceId))).toList();
  }

  /// Filter list based on services packages
  List<Appointment> servicesGroupsFilter(List<String> servicesGroupIds) {
    return where((appointment) => appointment.servicesGroup
        .any((element) => servicesGroupIds.contains(element.id))).toList();
  }

  /// Get details of total income of specialists
  /// Key is the specialist
  /// In the inner map the key is the type of income either cash or credit, and the total of them
  Map<Specialist, Map<String, double>> getSpecialistsIncomeDetails(
      {required List<Specialist> specialistList}) {
    Map<Specialist, Map<String, double>> specialistDetails = {};
    isNotEmpty
        ? forEach((appointment) {
            if (appointment.isAccepted) {
              // Get the specialist of the appointment
              Specialist specialist = specialistList
                  .where(
                      (specialist) => specialist.id == appointment.specialistId)
                  .first;

              // Insert the specialist into the map variable with their income
              if (specialistDetails.containsKey(specialist)) {
                // Add income based on the type of payment either is via credit card, cash or both of them

                // Add total income
                specialistDetails[specialist]?['total'] =
                    specialistDetails[specialist]!['total']! +
                        appointment.totalPrice;

                // Add total income from credit
                specialistDetails[specialist]!['credit'] =
                    specialistDetails[specialist]!['credit']! +
                        appointment.totalPriceCredit;

                // Add total income from credit
                specialistDetails[specialist]!['cash'] =
                    specialistDetails[specialist]!['cash']! +
                        appointment.totalPriceCash;
              } else {
                // Assign values in first time
                specialistDetails[specialist] = <String, double>{
                  'total': appointment.totalPrice,
                  'credit': appointment.totalPriceCredit,
                  'cash': appointment.totalPriceCash
                };
              }
            }
          })
        : specialistList.forEach((specialist) =>
            //If the appointment filter is empty, will insert all specialist with 0 income
            specialistDetails[specialist] = <String, double>{
              'total': 0,
              'credit': 0,
              'cash': 0
            });

    return specialistDetails;
  }

  List<Appointment> applyDateFilter(DateTime startDate, DateTime endDate) =>
      where((appointment) {
        return appointment.startTime.isAfter(startDate) &&
            appointment.startTime
                .isBefore(endDate.add(const Duration(days: 1)));
      }).toList();

  void sortByStartTime({bool startFromNewer = true}) {
    startFromNewer
        ? sort((appointment1, appointment2) =>
            appointment2.startTime.compareTo(appointment1.startTime))
        : sort((appointment1, appointment2) =>
            appointment1.startTime.compareTo(appointment2.startTime));
  }

  List<Appointment> getInactiveAppointments() =>
      where((appointment) => !appointment.active).toList();


  List<Appointment> getActiveAppointments() =>
      where((appointment) => appointment.active).toList();

}
