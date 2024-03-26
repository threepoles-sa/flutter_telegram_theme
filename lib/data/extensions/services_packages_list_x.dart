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
                      service.isActive || exceptIds.contains(service.id),
                )
              : where((ServicesPackage service) => service.isActive))
          .toList();

  /// Search services by name either in English or Arabic.
  List<ServicesPackage> search(String query) {
    if (query.isEmpty) {
      return this;
    }

    final List<ServicesPackage> output = <ServicesPackage>[];

    for (ServicesPackage service in this) {
      if (service.name.contains(query)) {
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
