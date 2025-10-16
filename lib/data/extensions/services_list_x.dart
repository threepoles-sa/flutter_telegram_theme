import 'package:sharik_app_core/data/models/referenceable_order_item.dart';
import 'package:sharik_app_core/data/models/service.dart';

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
  List<Service> getActive({List<String>? exceptIds}) =>
      (exceptIds != null
              ? where(
                  (Service service) =>
                      service.isActive || exceptIds.contains(service.id),
                )
              : where((Service service) => service.isActive))
          .toList();

  /// Search services by name either in English or Arabic.
  List<Service> search(String query) => query.isEmpty
      ? List<Service>.from(this)
      : where((Service service) {
          final String name = service.name.toLowerCase();
          final String queryLower = query.toLowerCase();

          return name.contains(queryLower);
        }).toList();

  /// Get [Service]s by ids.
  ///
  List<Service> getByIds(List<String> ids) =>
      where((Service service) => ids.contains(service.id)).toList();

  /// Get list of services by ids.
  List<Service> getServicesByIds(List<String> ids) =>
      where((Service service) => ids.contains(service.id)).toList();

  /// Get list of services by [ReferenceableOrderItem]s list.
  List<Service> getServicesByOrderItems(
    List<ReferenceableOrderItem> orderItems,
  ) {
    final List<Service> matchedServices = <Service>[];

    for (final ReferenceableOrderItem orderItem in orderItems) {
      if (!orderItem.type.isService) {
        continue;
      }

      final Service? matchingService = cast<Service?>().firstWhere(
        (Service? service) => service?.id == orderItem.serviceId,
        orElse: () => null,
      );

      if (matchingService != null) {
        final double price = orderItem.total ?? matchingService.price;

        matchedServices.add(matchingService.copyWith(price: price));
      }
    }

    return matchedServices;
  }
}
