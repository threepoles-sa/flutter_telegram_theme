import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';

enum PaymentMethod {
  credit,
  cash,
  cash_and_credit;

  bool get isCash => this == PaymentMethod.cash;

  bool get isCredit => this == PaymentMethod.credit;

  bool get isCashAndCredit => this == PaymentMethod.cash_and_credit;

  bool get hasCash =>
      this == PaymentMethod.cash || this == PaymentMethod.cash_and_credit;
    
  bool get hasCredit =>
      this == PaymentMethod.credit || this == PaymentMethod.cash_and_credit;

  factory PaymentMethod.fromString(String paymentMethod) {
    switch (paymentMethod) {
      case 'credit':
        return PaymentMethod.credit;
      case 'cash':
        return PaymentMethod.cash;
      case 'cash_and_credit':
        return PaymentMethod.cash_and_credit;
      default:
        return PaymentMethod.cash;
    }
  }
}

enum SortBy {
  newest,
  oldest,
  highest,
  lowest;

  bool get isNewest => this == SortBy.newest;

  bool get isOldest => this == SortBy.oldest;

  bool get isHighest => this == SortBy.highest;

  bool get isLowest => this == SortBy.lowest;
}

class FilterData extends Equatable {
  final String name;
  final List<PaymentMethod> paymentMethods;
  final List<String> specialistsIds;
  final List<String> servicesIds;
  final List<String> servicesPackageIds;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isDateFilterFixed;
  final bool isAllMonthsSelected;
  final SortBy? sortBy;
  final bool isSortAscending;
  final List<ElementStatus> statuses;

  bool get isDateFilterNotEmpty => startDate != null && endDate != null;

  const FilterData({
    this.name = '',
    this.paymentMethods = const <PaymentMethod>[],
    this.specialistsIds = const <String>[],
    this.servicesIds = const <String>[],
    this.servicesPackageIds = const <String>[],
    this.statuses = const <ElementStatus>[],
    this.startDate,
    this.endDate,
    this.sortBy,
    this.isSortAscending = true,
    this.isDateFilterFixed = false,
    this.isAllMonthsSelected = true,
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
    List<ElementStatus>? statuses,
    bool? isSortAscending,
    bool? isDateFilterFixed,
    bool? isAllMonthsSelected,
    bool removeSortBy = false,
  }) =>
      FilterData(
        name: name ?? this.name,
        paymentMethods: paymentMethods ?? this.paymentMethods,
        specialistsIds: specialistsIds ?? this.specialistsIds,
        servicesIds: servicesIds ?? this.servicesIds,
        servicesPackageIds: servicesPackageIds ?? this.servicesPackageIds,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        sortBy: removeSortBy ? null : sortBy ?? this.sortBy,
        statuses: statuses ?? this.statuses,
        isSortAscending: isSortAscending ?? this.isSortAscending,
        isAllMonthsSelected: isAllMonthsSelected ?? this.isAllMonthsSelected,
        isDateFilterFixed: isDateFilterFixed ?? this.isDateFilterFixed,
      );

  FilterData clone() => FilterData(
        name: name.toString(),
        paymentMethods: paymentMethods.toList(),
        specialistsIds: specialistsIds.toList(),
        servicesIds: servicesIds.toList(),
        servicesPackageIds: servicesPackageIds.toList(),
        statuses: statuses.toList(),
        startDate: startDate,
        endDate: endDate,
        sortBy: sortBy,
        isSortAscending: isSortAscending,
        isAllMonthsSelected: isAllMonthsSelected,
        isDateFilterFixed: isDateFilterFixed,
      );

  void onSelectPaymentMethod(PaymentMethod paymentMethod) =>
      paymentMethods.onSelect(paymentMethod);

  void onSelectSpecialist(String specialistId) =>
      specialistsIds.onSelect(specialistId);

  void onSelectService(String serviceId) => servicesIds.onSelect(serviceId);

  void onSelectServicesGroup(String servicesPackageId) =>
      servicesPackageIds.onSelect(servicesPackageId);

  void onSelectStatus(ElementStatus status) => statuses.onSelect(status);

// Checking if the filter empty or not
  bool get isEmpty =>
      paymentMethods.isEmpty &&
      specialistsIds.isEmpty &&
      servicesIds.isEmpty &&
      servicesPackageIds.isEmpty &&
      statuses.isEmpty &&
      sortBy == null &&
      startDate == null &&
      endDate == null;

  bool get isNotEmpty =>
      paymentMethods.isNotEmpty ||
      specialistsIds.isNotEmpty ||
      servicesIds.isNotEmpty ||
      servicesPackageIds.isNotEmpty ||
      statuses.isNotEmpty ||
      startDate != null ||
      endDate != null;

// Clear all filters
  void clearAll() {
    paymentMethods.clear();
    specialistsIds.clear();
    servicesIds.clear();
    servicesPackageIds.clear();
    statuses.clear();
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'name': name,
        'paymentMethods': paymentMethods,
        'specialistsIds': specialistsIds,
        'servicesIds': servicesIds,
        'servicesPackageIds': servicesPackageIds,
        'statuses': statuses,
        'startDate': startDate,
        'endDate': endDate,
        'sortBy': sortBy.toString(),
        'isSortAscending': isSortAscending,
        'isDateFilterFixed': isDateFilterFixed,
        'isAllMonthsSelected': isAllMonthsSelected,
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
        statuses: ElementStatus.values
            .where((ElementStatus e) => map['statuses'].contains(e.toString()))
            .toList(),
        isSortAscending: map['isSortAscending'] as bool,
        isDateFilterFixed: map['isDateFilterFixed'] as bool,
        isAllMonthsSelected: map['isAllMonthsSelected'] as bool,
      );

  String toJson() => json.encode(toMap());

  @override
  List<Object?> get props => <Object?>[
        name,
        paymentMethods,
        specialistsIds,
        servicesIds,
        servicesPackageIds,
        statuses,
        startDate,
        endDate,
        sortBy,
        isSortAscending,
        isDateFilterFixed,
        isAllMonthsSelected,
      ];
}
