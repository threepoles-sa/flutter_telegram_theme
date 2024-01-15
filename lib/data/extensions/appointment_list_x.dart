import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/appointment.dart';
import 'package:salon_template/data/models/order_filter.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

extension AppointmentListX on List<Appointment> {
  /// This method responsible to return list separated based on their start time.
  /// Key => String of day.
  /// Value => appointment starts in this day.
  ///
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

  /// Filter list based on payment method.
  /// It returns list of appointments that their payment method is in the [paymentMethods] list.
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

  /// Filter list based on specialist IDs.
  /// It returns list of appointments that their specialist ID is in the [specialistsIds] list.
  List<Appointment> specialistFilter(List<String> specialistsIds) => where(
        (Appointment appointment) =>
            specialistsIds.any((String id) => id == appointment.specialistId),
      ).toList();

  /// Filter list based on services.
  /// It returns list of appointments that their services is in the [servicesIds] list.
  List<Appointment> servicesFilter(List<String> servicesIds) => where(
        (Appointment appointment) => appointment.services
            .any((Service element) => servicesIds.contains(element.id)),
      ).toList();

  /// Filter list based on services packages.
  /// It returns list of appointments that their services packages is in the [servicesGroupIds] list.
  List<Appointment> servicesGroupsFilter(List<String> servicesGroupIds) =>
      where(
        (Appointment appointment) => appointment.servicesPackage.any(
          (ServicesPackage element) => servicesGroupIds.contains(element.id),
        ),
      ).toList();

  /// Get details of total income of specialists.
  /// Key is the specialist.
  /// In the inner map the key is the type of payment and the value is the total paid via this type.
  /// The inner map contains 3 keys:
  /// 1. total => total income of the specialist.
  /// 2. credit => total income of the specialist via credit card.
  /// 3. cash => total income of the specialist via cash.
  Map<Specialist, Map<String, double>> getSpecialistsIncomeDetails({
    required List<Specialist> specialistList,
  }) {
    Map<Specialist, Map<String, double>> specialistDetails =
        <Specialist, Map<String, double>>{};

    // If the appointment filter is empty, will insert all specialist with 0 income
    for (final Specialist specialist in specialistList) {
      specialistDetails[specialist] = <String, double>{
        'total': 0,
        'credit': 0,
        'cash': 0,
      };
    }

    // If the appointment filter is not empty, will insert the specialist with their income
    if (isNotEmpty) {
      forEach((Appointment appointment) {
        // Check if the appointment is accepted, if accepted means the appointment is done.
        if (appointment.isAccepted) {
          // Get the specialist of the appointment
          Specialist specialist = specialistList
              .where(
                (Specialist specialist) =>
                    specialist.id == appointment.specialistId,
              )
              .first;

          // Add income based on the type of payment either is via credit card, cash or both of them.
          // Add total income.
          specialistDetails[specialist]?['total'] =
              specialistDetails[specialist]!['total']! + appointment.totalPrice;

          // Add total income from credit
          specialistDetails[specialist]!['credit'] =
              specialistDetails[specialist]!['credit']! +
                  appointment.totalPriceCredit;

          // Add total income from credit
          specialistDetails[specialist]!['cash'] =
              specialistDetails[specialist]!['cash']! +
                  appointment.totalPriceCash;
        }
      });
    }

    return specialistDetails;
  }
}
