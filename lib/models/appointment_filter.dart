enum PaymentMethod {
  cash,
  credit,
  cash_and_credit,
}

class AppointmentFilter {
  late String name;
  late List<PaymentMethod> paymentMethods;
  late List<String> specialistsIds;
  late List<String> servicesIds;
  late List<String> servicesGroupIds;
  late DateTime startDate;
  late DateTime endDate;

  AppointmentFilter({
    String? name,
    List<PaymentMethod>? paymentMethods,
    List<String>? specialistsIds,
    List<String>? servicesIds,
    List<String>? servicesGroupIds,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final now = DateTime.now();

    this.name = name ?? '';
    this.paymentMethods = paymentMethods ?? [];
    this.specialistsIds = specialistsIds ?? [];
    this.servicesIds = servicesIds ?? [];
    this.servicesGroupIds = servicesGroupIds ?? [];
    this.startDate = startDate ??
        DateTime(
          now.year,
          now.month,
          1,
        ); // Default first day in the current month
    this.endDate = endDate ??
        DateTime(
          now.year,
          now.month + 1,
          0,
        ); // Default last day in the same month
  }

  AppointmentFilter copyWith(
          {String? name,
          List<PaymentMethod>? paymentMethods,
          List<String>? specialistsIds,
          List<String>? servicesIds,
          List<String>? servicesGroupIds}) =>
      AppointmentFilter(
          name: name ?? this.name,
          paymentMethods: paymentMethods ?? this.paymentMethods,
          specialistsIds: specialistsIds ?? this.specialistsIds,
          servicesIds: servicesIds ?? this.servicesIds,
          servicesGroupIds: servicesGroupIds ?? this.servicesGroupIds);

  AppointmentFilter clone() => AppointmentFilter(
      name: name.toString(),
      paymentMethods: paymentMethods.toList(),
      specialistsIds: specialistsIds.toList(),
      servicesIds: servicesIds.toList(),
      servicesGroupIds: servicesGroupIds.toList());

  void onSelectPaymentMethod(PaymentMethod paymentMethod) {
    paymentMethods.contains(paymentMethod)
        ? paymentMethods.remove(paymentMethod)
        : paymentMethods.add(paymentMethod);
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
    return paymentMethods.isEmpty &&
        specialistsIds.isEmpty &&
        servicesIds.isEmpty &&
        servicesGroupIds.isEmpty;
  }

  bool isNotEmpty() {
    return paymentMethods.isNotEmpty ||
        specialistsIds.isNotEmpty ||
        servicesIds.isNotEmpty ||
        servicesGroupIds.isNotEmpty;
  }

  // Clear all filters
  void clearAll() {
    paymentMethods.clear();
    specialistsIds.clear();
    servicesIds.clear();
    servicesGroupIds.clear();
  }
}
