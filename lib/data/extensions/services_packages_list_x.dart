import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user_preferences.dart';

extension ServicesPackagesX on List<ServicesPackage> {
  /// This method is responsible to add a services package if it does not exist, and removing it if exists before.
  void selectServiceGroup(ServicesPackage servicePackage) {
    if (contains(servicePackage)) {
      remove(servicePackage);
    } else {
      add(servicePackage);
    }
  }

  double get getTotalPrice {
    double total = 0;
    for (ServicesPackage servicePackage in this) {
      total += servicePackage.price;
    }
    return total;
  }

  /// Sorting service based on most order.
  /// If the service order equals 0 the sort will based on saved order on the database.
  List<ServicesPackage> customSort(UserPreferences userPreferences) {
    if (userPreferences.servicesOrderOption == ServicesOrderOption.custom) {
      if (userPreferences.servicePackageOrder.isEmpty) {
        // Sorting based on the salon services arrangement saved on the database
        sort((ServicesPackage a, ServicesPackage b) => a.order - b.order);
      } else {
        // Sorting based on the saved arrangement in local storage
        sort((ServicesPackage a, ServicesPackage b) {
          final int aOrder = userPreferences.servicePackageOrder[a.id] ?? 0;
          final int bOrder = userPreferences.servicePackageOrder[b.id] ?? 0;

          return aOrder - bOrder;
        });
      }
      return this;
    } else {
      // Create two separate lists to hold items with counter > 0 and counter <= 0
      List<ServicesPackage> greaterThanZero = <ServicesPackage>[];
      List<ServicesPackage> lessThanOrEqualZero = <ServicesPackage>[];

      // Separate items based on counter value
      for (ServicesPackage item in this) {
        if (item.orderCount > 0) {
          greaterThanZero.add(item);
        } else {
          lessThanOrEqualZero.add(item);
        }
      }

      // Sort the list with counter > 0 in descending order of counter
      greaterThanZero.sort(
        (ServicesPackage a, ServicesPackage b) =>
            b.orderCount.compareTo(a.orderCount),
      );

      // Merge the lists to get the final ordered list
      return <ServicesPackage>[...greaterThanZero, ...lessThanOrEqualZero];
    }
  }

  Map<String, int> getOrderMap() {
    final Map<String, int> output = <String, int>{};

    for (int i = 0; i < length; i++) {
      output[this[i].id] = i;
    }

    return output;
  }

  List<ServicesPackage> getActive({List<String>? exceptIds}) =>
      (exceptIds != null
              ? where(
                  (ServicesPackage service) =>
                      service.enabled || exceptIds.contains(service.id),
                )
              : where((ServicesPackage service) => service.enabled))
          .toList();

  /// Search services by name either in English or Arabic.
  List<ServicesPackage> search(String query) {
    if (query.isEmpty) {
      return this;
    }

    final List<ServicesPackage> output = <ServicesPackage>[];

    for (ServicesPackage service in this) {
      if (service.nameAr.contains(query)) {
        output.add(service);
      }
    }

    return output;
  }

  /// Get ids of the services packages.
  ///
  List<String> get getIds =>
      map((ServicesPackage servicePackage) => servicePackage.id).toList();

  /// Get [ServicesPackage]s by ids.
  ///
  List<ServicesPackage> getByIds(List<String> ids) =>
      where((ServicesPackage servicePackage) => ids.contains(servicePackage.id))
          .toList();
}
