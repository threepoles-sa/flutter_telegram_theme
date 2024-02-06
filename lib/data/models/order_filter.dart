import 'package:salon_template/data/extensions/list_extension.dart';

enum OrderFilterPaymentMethod {
  cash,
  credit_card,
  cash_and_credit,
}

/// The [OrderFilter] class holds the data related to the salon reservations filter.
class OrderFilter {
  late String name;
  late List<OrderFilterPaymentMethod> orderFilterPaymentMethods;
  late List<String> specialistsIds;
  late List<String> servicesIds;
  late List<String> servicesPackageIds;

  bool isSalonSelected;

  OrderFilter({
    String? name,
    List<OrderFilterPaymentMethod>? orderFilterPaymentMethods,
    List<String>? specialistsIds,
    List<String>? servicesIds,
    List<String>? servicesPackageIds,
    this.isSalonSelected = false,
  }) {
    this.name = name ?? '';
    this.orderFilterPaymentMethods =
        orderFilterPaymentMethods ?? <OrderFilterPaymentMethod>[];
    this.specialistsIds = specialistsIds ?? <String>[];
    this.servicesIds = servicesIds ?? <String>[];
    this.servicesPackageIds = servicesPackageIds ?? <String>[];
  }

  OrderFilter copyWith({
    String? name,
    List<OrderFilterPaymentMethod>? orderFilterPaymentMethods,
    List<String>? specialistsIds,
    List<String>? servicesIds,
    List<String>? servicesPackageIds,
    bool? isSalonSelected,
  }) =>
      OrderFilter(
        name: name ?? this.name,
        orderFilterPaymentMethods:
            orderFilterPaymentMethods ?? this.orderFilterPaymentMethods,
        specialistsIds: specialistsIds ?? this.specialistsIds,
        servicesIds: servicesIds ?? this.servicesIds,
        servicesPackageIds: servicesPackageIds ?? this.servicesPackageIds,
        isSalonSelected: isSalonSelected ?? this.isSalonSelected,
      );

  OrderFilter clone() => OrderFilter(
        name: name.toString(),
        orderFilterPaymentMethods: orderFilterPaymentMethods.toList(),
        specialistsIds: specialistsIds.toList(),
        servicesIds: servicesIds.toList(),
        servicesPackageIds: servicesPackageIds.toList(),
        isSalonSelected: isSalonSelected,
      );

  void onSelectPaymentMethod(
    OrderFilterPaymentMethod orderFilterPaymentMethod,
  ) =>
      orderFilterPaymentMethods.onSelect(orderFilterPaymentMethod);

  void onSelectSpecialist(String specialistId) =>
      specialistsIds.onSelect(specialistId);

  void onSelectService(String serviceId) => servicesIds.onSelect(serviceId);

  void onSelectServicesPackage(String servicesPackageId) =>
      servicesPackageIds.onSelect(servicesPackageId);

  // Checking if the filter empty or not
  bool isEmpty() =>
      orderFilterPaymentMethods.isEmpty &&
      specialistsIds.isEmpty &&
      servicesIds.isEmpty &&
      servicesPackageIds.isEmpty &&
      !isSalonSelected;

  bool isNotEmpty() =>
      orderFilterPaymentMethods.isNotEmpty ||
      specialistsIds.isNotEmpty ||
      servicesIds.isNotEmpty ||
      servicesPackageIds.isNotEmpty ||
      isSalonSelected;

  // Clear all filters
  void clearAll() {
    orderFilterPaymentMethods.clear();
    specialistsIds.clear();
    servicesIds.clear();
    servicesPackageIds.clear();
    isSalonSelected = false;
  }
}
