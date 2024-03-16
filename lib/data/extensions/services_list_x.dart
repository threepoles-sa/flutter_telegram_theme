import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/user_preferences.dart';

extension ServicesListX on List<Service> {
  /// Check if the list contains the [service].
  /// If the [service] is already in the list, remove it.
  /// If the [service] is not in the list, add it.
  void selectService(Service service) {
    if (contains(service)) {
      remove(service);
    } else {
      add(service);
    }
  }

  /// Return the total price of all services.
  double get getTotalPrice {
    double total = 0;
    for (Service service in this) {
      total += service.price;
    }
    return total;
  }

  /// Sorting service based on most order.
  /// If the [ServicesOrderOption] is [ServicesOrderOption.custom], sort the list based on the saved arrangement.
  /// If the [ServicesOrderOption] is not [ServicesOrderOption.custom], sort the list based on the order count.
  /// If the [ServicesOrderOption] is [ServicesOrderOption.mostSelling], sort the list in descending order of order count.
  ///
  List<Service> customSort(UserPreferences userPreferences) {
    if (userPreferences.servicesOrderOption == ServicesOrderOption.custom) {
      if (userPreferences.serviceOrder.isEmpty) {
        // Sorting based on the salon services arrangement saved on the database
        sort((Service a, Service b) => a.order - b.order);
      } else {
        // Sorting based on the saved arrangement in local storage
        sort((Service a, Service b) {
          final int aOrder = userPreferences.serviceOrder[a.id] ?? 0;
          final int bOrder = userPreferences.serviceOrder[b.id] ?? 0;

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

  /// Get the order of each service.
  ///
  Map<String, int> getOrderMap() {
    final Map<String, int> output = <String, int>{};

    for (int i = 0; i < length; i++) {
      output[this[i].id] = i;
    }

    return output;
  }

  /// Get active services.
  List<Service> getActive({List<String>? exceptIds}) => (exceptIds != null
          ? where(
              (Service service) =>
                  service.isActive || exceptIds.contains(service.id),
            )
          : where((Service service) => service.isActive))
      .toList();

  /// Search services by name either in English or Arabic.
  List<Service> search(String query) => query.isEmpty
      ? this
      : where((Service service) {
          final String name = service.name.toLowerCase();
          final String queryLower = query.toLowerCase();

          return name.contains(queryLower);
        }).toList();

  /// Get ids of the services.
  List<String> get getIds => map((Service service) => service.id).toList();

  /// Get [Service]s by ids.
  ///
  List<Service> getByIds(List<String> ids) =>
      where((Service service) => ids.contains(service.id)).toList();

  /// Get list of services by ids.
  List<Service> getServicesByIds(List<String> ids) =>
      where((Service service) => ids.contains(service.id)).toList();
}
