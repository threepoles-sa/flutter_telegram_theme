import 'dart:convert';

import 'package:salon_template/data/extensions/list_extension.dart';

enum PaymentMethod {
  credit,
  cash,
  cash_and_credit;

  bool get isCash => this == PaymentMethod.cash;

  bool get isCredit => this == PaymentMethod.credit;

  bool get isCashAndCredit => this == PaymentMethod.cash_and_credit;
}

enum SortBy {
  date,
  price,
  rating;

  bool get isDate => this == SortBy.date;

  bool get isPrice => this == SortBy.price;

  bool get isRating => this == SortBy.rating;
}

class FilterData {
  final String name;
  final List<PaymentMethod> paymentMethods;
  final List<String> specialistsIds;
  final List<String> servicesIds;
  final List<String> servicesPackageIds;
  final DateTime? startDate;
  final DateTime? endDate;
  final SortBy sortBy;
  final bool isSortAscending;

  const FilterData({
    this.name = '',
    this.paymentMethods = const <PaymentMethod>[],
    this.specialistsIds = const <String>[],
    this.servicesIds = const <String>[],
    this.servicesPackageIds = const <String>[],
    this.startDate,
    this.endDate,
    this.sortBy = SortBy.date,
    this.isSortAscending = true,
  });

  FilterData copyWith({
    String? name,
    List<PaymentMethod>? paymentMethods,
    List<String>? specialistsIds,
    List<String>? servicesIds,
    List<String>? servicesPackageIds,
    DateTime? startDate,
    DateTime? endDate,
    SortBy? sortBy,
    bool? isSortAscending,
  }) =>
      FilterData(
        name: name ?? this.name,
        paymentMethods: paymentMethods ?? this.paymentMethods,
        specialistsIds: specialistsIds ?? this.specialistsIds,
        servicesIds: servicesIds ?? this.servicesIds,
        servicesPackageIds: servicesPackageIds ?? this.servicesPackageIds,
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy ?? this.sortBy,
        isSortAscending: isSortAscending ?? this.isSortAscending,
      );

  FilterData clone() => FilterData(
        name: name.toString(),
        paymentMethods: paymentMethods.toList(),
        specialistsIds: specialistsIds.toList(),
        servicesIds: servicesIds.toList(),
        servicesPackageIds: servicesPackageIds.toList(),
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy,
        isSortAscending: isSortAscending,
      );

  void onSelectPaymentMethod(PaymentMethod paymentMethod) =>
      paymentMethods.onSelect(paymentMethod);

  void onSelectSpecialist(String specialistId) =>
      specialistsIds.onSelect(specialistId);

  void onSelectService(String serviceId) => servicesIds.onSelect(serviceId);

  void onSelectServicesGroup(String servicesPackageId) =>
      servicesPackageIds.onSelect(servicesPackageId);

  // Checking if the filter empty or not
  bool isEmpty() =>
      paymentMethods.isEmpty &&
      specialistsIds.isEmpty &&
      servicesIds.isEmpty &&
      servicesPackageIds.isEmpty &&
      startDate == null &&
      endDate == null;

  bool isNotEmpty() =>
      paymentMethods.isNotEmpty ||
      specialistsIds.isNotEmpty ||
      servicesIds.isNotEmpty ||
      servicesPackageIds.isNotEmpty ||
      startDate != null ||
      endDate != null;

  // Clear all filters
  void clearAll() {
    paymentMethods.clear();
    specialistsIds.clear();
    servicesIds.clear();
    servicesPackageIds.clear();
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'name': name,
        'paymentMethods': paymentMethods,
        'specialistsIds': specialistsIds,
        'servicesIds': servicesIds,
        'servicesPackageIds': servicesPackageIds,
        'startDate': startDate,
        'endDate': endDate,
        'sortBy': sortBy.toString(),
        'isSortAscending': isSortAscending,
      };

  factory FilterData.fromMap(Map<String, dynamic> map) => FilterData(
        name: map['name'] as String,
        paymentMethods: map['paymentMethods'] as List<PaymentMethod>,
        specialistsIds: map['specialistsIds'] as List<String>,
        servicesIds: map['servicesIds'] as List<String>,
        servicesPackageIds: map['servicesPackageIds'] as List<String>,
        startDate: map['startDate'] as DateTime,
        endDate: map['endDate'] as DateTime,
        sortBy: SortBy.values.firstWhere(
          (SortBy e) => e.toString() == map['sortBy'],
        ),
        isSortAscending: map['isSortAscending'] as bool,
      );

  String toJson() => json.encode(toMap());
}
