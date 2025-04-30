import 'package:sharik_app_core/data/models/filter_data.dart';

import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/helper/date_time_utils.dart';

extension ReservationListX on List<Reservation> {
  /// This method responsible to return list separated based on their start time.
  /// Key => String of day.
  /// Value => reservation starts in this day.
  ///
  Map<String, List<Reservation>> groupIntoDays({SortBy? sortBy}) {
    Map<String, List<Reservation>> daysGroups = <String, List<Reservation>>{};

    for (int index = 0; index < length; index++) {
      final Reservation currentReservation = this[index];
      final String currentDay =
          DateTimeUtils.formatDate(currentReservation.startTime);

      // Insert reservation to their start time
      if (daysGroups.containsKey(currentDay)) {
        daysGroups[currentDay]?.add(currentReservation);
      } else {
        daysGroups[currentDay] = <Reservation>[currentReservation];
      }
    }

    // Sort map values based on the [sortBy] type.
    if (sortBy != null) {
      daysGroups = daysGroups
        ..forEach(
          (String key, List<Reservation> value) =>
              value.sortReservations(sortBy),
        );
    }

    // Sort map entries based on the [sortBy] type.
    if (sortBy != null) {
      daysGroups = Map<String, List<Reservation>>.fromEntries(
        daysGroups.entries.toList()
          ..sort(
            (
              MapEntry<String, List<Reservation>> a,
              MapEntry<String, List<Reservation>> b,
            ) =>
                sortBy.isNewest
                    ? b.value.first.startTime.compareTo(a.value.first.startTime)
                    : a.value.first.startTime
                        .compareTo(b.value.first.startTime),
          ),
      );
    }

    return daysGroups;
  }

  /// Filter list based on payment method.
  /// It returns list of reservations that their payment method is in the [paymentMethods] list.
  List<Reservation> paymentMethodsFilter(
    List<PaymentMethod> paymentMethods,
  ) =>
      where(
        (Reservation reservation) => paymentMethods
            .where(
              (PaymentMethod paymentMethod) =>
                  paymentMethod == reservation.paymentMethod,
            )
            .isNotEmpty,
      ).toList();

  /// Filter list based on specialist IDs.
  /// It returns list of reservations that their specialist ID is in the [specialistsIds] list.
  List<Reservation> specialistFilter(List<String> specialistsIds) => where(
        (Reservation reservation) =>
            specialistsIds.any((String id) => id == reservation.specialistId),
      ).toList();

  /// Filter list based on services.
  /// It returns list of reservations that their services is in the [servicesIds] list.
  List<Reservation>? servicesFilter(List<String> servicesIds) => where(
        (Reservation reservation) => reservation.services
            .any((Service element) => servicesIds.contains(element.id)),
      ).toList();

  /// Filter list based on services packages.
  /// It returns list of reservations that their services packages is in the [servicesGroupIds] list.
  List<Reservation> servicesGroupsFilter(List<String> servicesGroupIds) =>
      where(
        (Reservation reservation) => reservation.servicesPackage.any(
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
  Map<User, Map<String, double>> getUsersIncomeDetails({
    required List<User> specialistList,
  }) {
    Map<User, Map<String, double>> specialistDetails =
        <User, Map<String, double>>{};

    // If the reservation filter is empty, will insert all specialist with 0 income
    for (final User specialist in specialistList) {
      specialistDetails[specialist] = <String, double>{
        'total': 0,
        'credit': 0,
        'cash': 0,
      };
    }

    // If the reservation filter is not empty, will insert the specialist with their income
    if (isNotEmpty) {
      forEach((Reservation reservation) {
        // Check if the reservation is accepted, if accepted means the reservation is done.
        if (reservation.status.isCompleted) {
          // Get the specialist of the reservation
          User specialist = specialistList
              .where(
                (User specialist) => specialist.id == reservation.specialistId,
              )
              .first;

          // Add income based on the type of payment either is via credit card, cash or both of them.
          // Add total income.
          specialistDetails[specialist]?['total'] =
              specialistDetails[specialist]!['total']! + reservation.totalPrice;

          // Add total income from credit
          specialistDetails[specialist]!['credit'] =
              specialistDetails[specialist]!['credit']! +
                  reservation.totalPriceCredit;

          // Add total income from credit
          specialistDetails[specialist]!['cash'] =
              specialistDetails[specialist]!['cash']! +
                  reservation.totalPriceCash;
        }
      });
    }

    return specialistDetails;
  }

  /// Filter reservation list by [filterData].
  /// It returns list of reservations that match the filter data.
  /// The relation between the filters is AND.
  ///
  List<Reservation> filterReservation(FilterData filterData) {
    List<Reservation> filteredReservations = this;

    if (filterData.isNotEmpty) {
      // Filter by payment methods
      if (filterData.paymentMethods.isNotEmpty) {
        filteredReservations = filteredReservations
            .paymentMethodsFilter(filterData.paymentMethods);
      }

      // Filter by statuses
      if (filterData.statuses.isNotEmpty) {
        filteredReservations = filteredReservations
            .where(
              (Reservation reservation) =>
                  filterData.statuses.contains(reservation.status),
            )
            .toList();
      }

      // Filter by date
      if (filterData.startDate != null && filterData.endDate != null) {
        filteredReservations = filteredReservations
            .where(
              (Reservation reservation) =>
                  reservation.startTime.isAfter(filterData.startDate!) &&
                  reservation.startTime.isBefore(
                    filterData.endDate!.add(const Duration(days: 1)),
                  ),
            )
            .toList();
      }

      // Filter by specialists
      if (filterData.specialistsIds.isNotEmpty) {
        filteredReservations =
            filteredReservations.specialistFilter(filterData.specialistsIds);
      }

      // Filter by services
      if (filterData.servicesIds.isNotEmpty) {
        filteredReservations =
            filteredReservations.servicesFilter(filterData.servicesIds)!;
      }

      // Filter by services packages
      if (filterData.servicesPackageIds.isNotEmpty) {
        filteredReservations = filteredReservations
            .servicesGroupsFilter(filterData.servicesPackageIds);
      }
    }

    return filteredReservations;
  }

  /// Sort the reservations based on the [SortBy] type.
  void sortReservations(SortBy sortBy) {
    switch (sortBy) {
      case SortBy.newest:
        sort(
          (Reservation a, Reservation b) => b.startTime.compareTo(a.startTime),
        );
        break;
      case SortBy.oldest:
        sort(
          (Reservation a, Reservation b) => a.startTime.compareTo(b.startTime),
        );
        break;
      case SortBy.highest:
        sort(
          (Reservation a, Reservation b) =>
              b.totalPrice.compareTo(a.totalPrice),
        );
        break;
      case SortBy.lowest:
        sort(
          (Reservation a, Reservation b) =>
              a.totalPrice.compareTo(b.totalPrice),
        );
        break;
    }
  }
}
