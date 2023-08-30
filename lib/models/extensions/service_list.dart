
import '../service.dart';

extension AppointmentList on List<Service> {
  /// This method is responsible to add a service if it does not exist, and removing it if exists before.
  void selectService(Service service) {
    if (contains(service)) {
      remove(service);
    } else {
      add(service);
    }
  }

  double getTotalPrice() {
    double total = 0;
    for (var service in this) {
      total += service.price;
    }
    return total;
  }
}
