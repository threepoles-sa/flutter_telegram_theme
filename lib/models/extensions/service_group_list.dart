import '../services_group.dart';

extension AppointmentList on List<ServicesGroup> {
  /// This method is responsible to add a services package if it does not exist, and removing it if exists before.
  void selectServiceGroup(ServicesGroup servicePackage) {
    if (contains(servicePackage)) {
      remove(servicePackage);
    } else {
      add(servicePackage);
    }
  }

  double getTotalPrice() {
    double total = 0;
    for (var servicePackage in this) {
      total += servicePackage.price;
    }
    return total;
  }
}
