enum OrderFilterPaymentMethod {
  cash,
  credit_card,
  cash_and_credit,
}

class OrderFilter {
  late String name;
  late List<OrderFilterPaymentMethod> orderFilterPaymentMethods;
  late List<String> specialistsIds;
  late List<String> servicesIds;
  late List<String> servicesGroupIds;

  bool isSalonSelected;

  OrderFilter({
    String? name,
    List<OrderFilterPaymentMethod>? orderFilterPaymentMethods,
    List<String>? specialistsIds,
    List<String>? servicesIds,
    List<String>? servicesGroupIds,
    this.isSalonSelected = false,
  }) {
    this.name = name ?? '';
    this.orderFilterPaymentMethods = orderFilterPaymentMethods ?? [];
    this.specialistsIds = specialistsIds ?? [];
    this.servicesIds = servicesIds ?? [];
    this.servicesGroupIds = servicesGroupIds ?? [];
  }

  OrderFilter copyWith(
          {String? name,
          List<OrderFilterPaymentMethod>? orderFilterPaymentMethods,
          List<String>? specialistsIds,
          List<String>? servicesIds,
          List<String>? servicesGroupIds,
          bool? isSalonSelected}) =>
      OrderFilter(
        name: name ?? this.name,
        orderFilterPaymentMethods:
            orderFilterPaymentMethods ?? this.orderFilterPaymentMethods,
        specialistsIds: specialistsIds ?? this.specialistsIds,
        servicesIds: servicesIds ?? this.servicesIds,
        servicesGroupIds: servicesGroupIds ?? this.servicesGroupIds,
        isSalonSelected: isSalonSelected ?? this.isSalonSelected,
      );

  OrderFilter clone() => OrderFilter(
        name: name.toString(),
        orderFilterPaymentMethods: orderFilterPaymentMethods.toList(),
        specialistsIds: specialistsIds.toList(),
        servicesIds: servicesIds.toList(),
        servicesGroupIds: servicesGroupIds.toList(),
        isSalonSelected: isSalonSelected,
      );

  void onSelectPaymentMethod(
      OrderFilterPaymentMethod orderFilterPaymentMethod) {
    orderFilterPaymentMethods.contains(orderFilterPaymentMethod)
        ? orderFilterPaymentMethods.remove(orderFilterPaymentMethod)
        : orderFilterPaymentMethods.add(orderFilterPaymentMethod);
  }

  void onSelectSpecialist(String specialistId) {
    specialistsIds.contains(specialistId)
        ? specialistsIds.remove(specialistId)
        : specialistsIds.add(specialistId);
  }

  void onSelectService(String serviceId) {
    servicesIds.contains(serviceId)
        ? servicesIds.remove(serviceId)
        : servicesIds.add(serviceId);
  }

  void onSelectServicesGroup(String servicesGroupId) {
    servicesGroupIds.contains(servicesGroupId)
        ? servicesGroupIds.remove(servicesGroupId)
        : servicesGroupIds.add(servicesGroupId);
  }

  // Checking if the filter empty or not
  bool isEmpty() {
    return orderFilterPaymentMethods.isEmpty &&
        specialistsIds.isEmpty &&
        servicesIds.isEmpty &&
        servicesGroupIds.isEmpty &&
        !isSalonSelected;
  }

  bool isNotEmpty() {
    return orderFilterPaymentMethods.isNotEmpty ||
        specialistsIds.isNotEmpty ||
        servicesIds.isNotEmpty ||
        servicesGroupIds.isNotEmpty ||
        isSalonSelected;
  }

  // Clear all filters
  void clearAll() {
    orderFilterPaymentMethods.clear();
    specialistsIds.clear();
    servicesIds.clear();
    servicesGroupIds.clear();
    isSalonSelected = false;
  }
}
