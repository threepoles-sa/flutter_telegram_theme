import 'package:salon_template/data/models/appointment.dart';
import 'package:salon_template/data/models/order_filter.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

extension AppointmentListX on List<Appointment> {
  /// This method responsible to return list separated based on their start time.
  /// Key => String of day
  /// Value => appointment starts in this day
  Map<String, List<Appointment>> groupIntoDays() {
    Map<String, List<Appointment>> daysGroups = <String, List<Appointment>>{};

    for (int index = 0; index < length; index++) {
      final Appointment currentAppointment = this[(length - 1) - index];
      final String currentDay =
          DateTimeUtilities.formatDate(currentAppointment.startTime);

      // Insert appointment to their start time
      if (daysGroups.containsKey(currentDay)) {
        daysGroups[currentDay]?.add(currentAppointment);
      } else {
        daysGroups[currentDay] = <Appointment>[currentAppointment];
      }
    }

    // Returning map sorted by start date
    return Map<String, List<Appointment>>.fromEntries(
      daysGroups.entries.toList()
        ..sort(
          (
            MapEntry<String, List<Appointment>> appointment1,
            MapEntry<String, List<Appointment>> appointment2,
          ) =>
              appointment2.key.compareTo(appointment1.key),
        ),
    );
  }

  /// Filter list based on payment method
  List<Appointment> paymentMethodsFilter(
    List<OrderFilterPaymentMethod> paymentMethods,
  ) =>
      where(
        (Appointment appointment) => paymentMethods
            .where(
              (OrderFilterPaymentMethod paymentMethod) =>
                  paymentMethod.name == appointment.paymentMethod,
            )
            .isNotEmpty,
      ).toList();

  /// Filter list based on specialist IDs
  List<Appointment> specialistFilter(List<String> specialistsIds) => where(
        (Appointment appointment) =>
            specialistsIds.any((String id) => id == appointment.specialistId),
      ).toList();

  /// Filter list based on services
  List<Appointment> servicesFilter(List<String> servicesIds) => where(
        (Appointment appointment) => appointment.services
            .any((Service element) => servicesIds.contains(element.id)),
      ).toList();

  /// Filter list based on services packages
  List<Appointment> servicesGroupsFilter(List<String> servicesGroupIds) =>
      where(
        (Appointment appointment) => appointment.servicesPackage.any(
          (ServicesPackage element) => servicesGroupIds.contains(element.id),
        ),
      ).toList();

  /// Get details of total income of specialists
  /// Key is the specialist
  /// In the inner map the key is the type of income either cash or credit, and the total of them
  Map<Specialist, Map<String, double>> getSpecialistsIncomeDetails({
    required List<Specialist> specialistList,
  }) {
    Map<Specialist, Map<String, double>> specialistDetails =
        <Specialist, Map<String, double>>{};
    isNotEmpty
        ? forEach((Appointment appointment) {
            if (appointment.isAccepted) {
              // Get the specialist of the appointment
              Specialist specialist = specialistList
                  .where(
                    (Specialist specialist) =>
                        specialist.id == appointment.specialistId,
                  )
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
                  'cash': appointment.totalPriceCash,
                };
              }
            }
          })
        : specialistList.forEach(
            (Specialist specialist) =>
                //If the appointment filter is empty, will insert all specialist with 0 income
                specialistDetails[specialist] = <String, double>{
              'total': 0,
              'credit': 0,
              'cash': 0,
            },
          );

    return specialistDetails;
  }
}
