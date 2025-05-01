import 'package:collection/collection.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/purchase_data_filter.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/helper/date_time_utils.dart';

extension PurchasesInvoiceListX on List<Purchase> {
  /// This method responsible to return list separated based on their start time.
  /// Key => String of day
  /// Value => purchase starts in this day
  Map<String, List<Purchase>> groupIntoDays({SortBy? sortBy}) {
    Map<String, List<Purchase>> daysGroups = <String, List<Purchase>>{};

    for (int index = 0; index < length; index++) {
      final Purchase currentPurchase = this[index];
      final String currentDay =
          DateTimeUtils.formatDate(currentPurchase.boughtAt);

      // Insert purchase to their start time
      if (daysGroups.containsKey(currentDay)) {
        daysGroups[currentDay]?.add(currentPurchase);
      } else {
        daysGroups[currentDay] = <Purchase>[currentPurchase];
      }
    }

    if (sortBy != null) {
      // Sort map values based on the [sortBy] type.
      daysGroups = daysGroups
        ..forEach(
          (String key, List<Purchase> value) => value.sortPurchases(sortBy),
        );

      // Sort map entries based on the [sortBy] type.
      daysGroups = Map<String, List<Purchase>>.fromEntries(
        daysGroups.entries.toList()
          ..sort(
            (
              MapEntry<String, List<Purchase>> a,
              MapEntry<String, List<Purchase>> b,
            ) =>
                sortBy.isNewest
                    ? b.value.first.createdAt.compareTo(a.value.first.createdAt)
                    : a.value.first.createdAt
                        .compareTo(b.value.first.createdAt),
          ),
      );
    }

    return daysGroups;
  }

  /// Filter list based on payment method
  List<Purchase> paymentMethodsFilter(
    List<PaymentMethod> paymentMethods,
  ) =>
      where(
        (Purchase purchase) => paymentMethods
            .where(
              (PaymentMethod paymentMethod) =>
                  paymentMethod.name == purchase.paymentMethod.name,
            )
            .isNotEmpty,
      ).toList();

  /// Filter list based on specialist IDs
  List<Purchase> userFilter({
    required List<String> specialistsIds,
    String? salonId = '',
  }) =>
      where(
        (Purchase purchase) =>
            specialistsIds
                .any((String id) => id == purchase.beneficiariesIds) ||
            purchase.beneficiariesIds == salonId,
      ).toList();

  /// Get details of total income of specialists
  /// Key is the specialist
  /// In the inner map the key is the type of income either cash or credit, and the total of them
  Map<dynamic, Map<String, double>> getSpecialistsSpendsDetails({
    required List<User> specialistList,
    required Salon salon,
  }) {
    Map<dynamic, Map<String, double>> specialistDetails =
        <dynamic, Map<String, double>>{};

    isNotEmpty
        ? forEach((Purchase purchase) {
            if (!purchase.status.isCanceled) {
              // Get the specialist of the purchase
              final dynamic user = specialistList.firstWhereOrNull(
                    (User specialist) =>
                        specialist.id == purchase.beneficiariesIds,
                  ) ??
                  salon;

              // Insert the specialist into the map variable with their income
              if (specialistDetails.containsKey(user)) {
                // Add income based on the type of payment either is via credit card, cash or both of them

                // Add total income
                specialistDetails[user]?['total'] =
                    specialistDetails[user]!['total']! + purchase.totalPrice;

                // Add total income from credit
                specialistDetails[user]!['credit'] =
                    specialistDetails[user]!['credit']! +
                        purchase.totalPriceCredit;

                // Add total income from credit
                specialistDetails[user]!['cash'] =
                    specialistDetails[user]!['cash']! + purchase.totalPriceCash;
              } else {
                // Assign values in first time
                specialistDetails[user] = <String, double>{
                  'total': purchase.totalPrice,
                  'credit': purchase.totalPriceCredit,
                  'cash': purchase.totalPriceCash,
                };
              }
            }
          })
        : specialistList.forEach(
            (User specialist) =>
                //If the purchase filter is empty, will insert all specialist with 0 income
                specialistDetails[specialist] = <String, double>{
              'total': 0,
              'credit': 0,
              'cash': 0,
            },
          );

    // Add specialists who didn't have any purchases in the purchase list
    specialistList
        .where((User element) => !specialistDetails.containsKey(element))
        .forEach(
          (User specialist) => specialistDetails[specialist] = <String, double>{
            'total': 0,
            'credit': 0,
            'cash': 0,
          },
        );

    /*
    * Sort details lit based on total income
    * */
    final List<MapEntry<dynamic, Map<String, double>>> values =
        specialistDetails.entries.toList();
    values.sort(
      (
        MapEntry<dynamic, Map<String, double>> a,
        MapEntry<dynamic, Map<String, double>> b,
      ) =>
          (b.value['total']?.toInt() ?? 0) - (a.value['total']?.toInt() ?? 1),
    );

    return Map<dynamic, Map<String, double>>.fromEntries(values);
  }

  /// Filter purchases list by [filterData].
  /// It returns list of purchases that match the filter data.
  /// The relation between the filters is AND.
  ///
  List<Purchase> filterBy({
    required PurchaseDataFilter filterData,
  }) =>
      where(
        (Purchase purchase) =>
            (filterData.statuses.isEmpty ||
                filterData.statuses.contains(purchase.status)) &&
            (filterData.paymentMethods.isEmpty ||
                filterData.paymentMethods.contains(purchase.paymentMethod)) &&
            (filterData.specialistsIds.isEmpty ||
                filterData.specialistsIds.any(
                  (String id) => purchase.beneficiariesIds.contains(id),
                )) &&
            (filterData.categories.isEmpty ||
                filterData.categories.contains(purchase.category)) &&
            (filterData.startDate == null && filterData.endDate == null ||
                purchase.boughtAt.isAfter(
                      filterData.startDate!.subtract(const Duration(days: 1)),
                    ) &&
                    purchase.boughtAt.isBefore(
                      filterData.endDate!.add(const Duration(days: 1)),
                    )),
      ).toList();

  /// Sort the purchases based on the [SortBy] type.
  void sortPurchases(SortBy sortBy) {
    switch (sortBy) {
      case SortBy.newest:
        sort(
          (Purchase a, Purchase b) => b.createdAt.compareTo(a.createdAt),
        );
        break;
      case SortBy.oldest:
        sort(
          (Purchase a, Purchase b) => a.createdAt.compareTo(b.createdAt),
        );
        break;
      case SortBy.highest:
        sort(
          (Purchase a, Purchase b) => b.totalPrice.compareTo(a.totalPrice),
        );
        break;
      case SortBy.lowest:
        sort(
          (Purchase a, Purchase b) => a.totalPrice.compareTo(b.totalPrice),
        );
        break;

      default:
        break;
    }
  }
}
