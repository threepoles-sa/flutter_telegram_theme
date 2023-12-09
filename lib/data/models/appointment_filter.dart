import 'package:salon_template/data/extensions/list_extension.dart';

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
  late List<String> servicesPackageIds;
  late DateTime startDate;
  late DateTime endDate;

  AppointmentFilter({
    String? name,
    List<PaymentMethod>? paymentMethods,
    List<String>? specialistsIds,
    List<String>? servicesIds,
    List<String>? servicesPackageIds,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final DateTime now = DateTime.now();

    this.name = name ?? '';
    this.paymentMethods = paymentMethods ?? <PaymentMethod>[];
    this.specialistsIds = specialistsIds ?? <String>[];
    this.servicesIds = servicesIds ?? <String>[];
    this.servicesPackageIds = servicesPackageIds ?? <String>[];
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

  AppointmentFilter copyWith({
    String? name,
    List<PaymentMethod>? paymentMethods,
    List<String>? specialistsIds,
    List<String>? servicesIds,
    List<String>? servicesPackageIds,
  }) =>
      AppointmentFilter(
        name: name ?? this.name,
        paymentMethods: paymentMethods ?? this.paymentMethods,
        specialistsIds: specialistsIds ?? this.specialistsIds,
        servicesIds: servicesIds ?? this.servicesIds,
        servicesPackageIds: servicesPackageIds ?? this.servicesPackageIds,
      );

  AppointmentFilter clone() => AppointmentFilter(
        name: name.toString(),
        paymentMethods: paymentMethods.toList(),
        specialistsIds: specialistsIds.toList(),
        servicesIds: servicesIds.toList(),
        servicesPackageIds: servicesPackageIds.toList(),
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
      servicesPackageIds.isEmpty;

  bool isNotEmpty() =>
      paymentMethods.isNotEmpty ||
      specialistsIds.isNotEmpty ||
      servicesIds.isNotEmpty ||
      servicesPackageIds.isNotEmpty;

  // Clear all filters
  void clearAll() {
    paymentMethods.clear();
    specialistsIds.clear();
    servicesIds.clear();
    servicesPackageIds.clear();
  }
}
