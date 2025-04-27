import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';

extension AbstractServiceListX on List<AbstractService> {
  /// Sorting service based on most order.
  /// If the [ServicesOrderOption] is [ServicesOrderOption.custom], sort the list based on the saved arrangement.
  /// If the [ServicesOrderOption] is not [ServicesOrderOption.custom], sort the list based on the order count.
  /// If the [ServicesOrderOption] is [ServicesOrderOption.mostSelling], sort the list in descending order of order count.
  ///
  List<AbstractService> customSort(UserPreferences userPreferences) {
    if (userPreferences.servicesOrderOption == ServicesOrderOption.custom) {
      if (userPreferences.serviceOrder.isEmpty) {
        // Sorting based on the salon services arrangement saved on the database
        return <AbstractService>[...this]
          ..sort((AbstractService a, AbstractService b) => a.order - b.order);
      } else {
        // Sorting based on the saved arrangement in local storage
        return <AbstractService>[...this]
          ..sort((AbstractService a, AbstractService b) {
            final int aOrder = userPreferences.serviceOrder[a.id] ?? 0;
            final int bOrder = userPreferences.serviceOrder[b.id] ?? 0;

            return aOrder - bOrder;
          });
      }
    } else {
      // Create two separate lists to hold items with counter > 0 and counter <= 0
      List<AbstractService> greaterThanZero = <AbstractService>[];
      List<AbstractService> lessThanOrEqualZero = <AbstractService>[];

      // Separate items based on counter value
      for (AbstractService item in this) {
        if (item.orderCount > 0) {
          greaterThanZero.add(item);
        } else {
          lessThanOrEqualZero.add(item);
        }
      }

      // Sort the list with counter from highest to lowest
      greaterThanZero.sort(
        (AbstractService a, AbstractService b) =>
            b.orderCount.compareTo(a.orderCount),
      );

      // Sort the list with counter <= 0 in ascending order of id
      lessThanOrEqualZero.sort(
        (AbstractService a, AbstractService b) => a.id.compareTo(b.id),
      );

      // Combine the two lists and return the result
      return <AbstractService>[...greaterThanZero, ...lessThanOrEqualZero];
    }
  }

  List<String> get ids => map((AbstractService e) => e.id).toList();
}
