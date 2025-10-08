import 'package:sharik_app_core/data/models/referenceable_order_item.dart';
import 'package:sharik_app_core/data/models/services_package.dart';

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
      return List<ServicesPackage>.from(this);
    }

    final List<ServicesPackage> output = <ServicesPackage>[];

    for (ServicesPackage service in this) {
      if (service.name.contains(query)) {
        output.add(service);
      }
    }

    return output;
  }

  /// Get [ServicesPackage]s by ids.
  ///
  List<ServicesPackage> getByIds(List<String> ids) => where(
    (ServicesPackage servicePackage) => ids.contains(servicePackage.id),
  ).toList();

  /// Get list of packages by [ReferenceableOrderItem]s list.
  List<ServicesPackage> getServicesPackagesByOrderItems(
    List<ReferenceableOrderItem> orderItems,
  ) {
    final List<ServicesPackage> matchedPackages = <ServicesPackage>[];

    for (final ReferenceableOrderItem orderItem in orderItems) {
      if (!orderItem.type.isServicePackage) {
        continue;
      }

      final ServicesPackage? matchingPackage = cast<ServicesPackage?>()
          .firstWhere(
            (ServicesPackage? pkg) => pkg?.id == orderItem.serviceId,
            orElse: () => null,
          );

      if (matchingPackage != null) {
        final double price = orderItem.total ?? matchingPackage.price;

        matchedPackages.add(matchingPackage.copyWith(price: price));
      }
    }

    return matchedPackages;
  }
}
