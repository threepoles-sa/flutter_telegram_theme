import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/service.dart';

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
    for (Service service in this) {
      total += service.price;
    }
    return total;
  }

  /// Sorting service based on most order.
  /// If the service order equals 0 the sort will based on saved order on the database.
  List<Service> customSort(AppSettings appSettings) {
    if (appSettings.servicesOrderOption == ServicesOrderOption.custom) {
      if (appSettings.serviceOrder.isEmpty) {
        // Sorting based on the salon services arrangement saved on the database
        sort((Service a, Service b) => a.order - b.order);
      } else {
        // Sorting based on the saved arrangement in local storage
        sort((Service a, Service b) {
          final int aOrder = appSettings.serviceOrder[a.id] ?? 0;
          final int bOrder = appSettings.serviceOrder[b.id] ?? 0;

          return aOrder - bOrder;
        });
      }
      return this;
    } else {
      // Create two separate lists to hold items with counter > 0 and counter <= 0
      List<Service> greaterThanZero = <Service>[];
      List<Service> lessThanOrEqualZero = <Service>[];

      // Separate items based on counter value
      for (Service item in this) {
        if (item.orderCount > 0) {
          greaterThanZero.add(item);
        } else {
          lessThanOrEqualZero.add(item);
        }
      }

      // Sort the list with counter > 0 in descending order of counter
      greaterThanZero
          .sort((Service a, Service b) => b.orderCount.compareTo(a.orderCount));

      // Merge the lists to get the final ordered list
      return <Service>[...greaterThanZero, ...lessThanOrEqualZero];
    }
  }

  Map<String, int> getOrderMap() {
    final Map<String, int> output = <String, int>{};

    for (int i = 0; i < length; i++) {
      output[this[i].id] = i;
    }

    return output;
  }

  List<Service> getActive({List<String>? exceptIds}) => (exceptIds != null
          ? where(
              (Service service) =>
                  service.enabled || exceptIds.contains(service.id),
            )
          : where((Service service) => service.enabled))
      .toList();
}
