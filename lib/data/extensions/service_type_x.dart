import 'package:collection/collection.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/service_type.dart';

extension ServiceTypeX on List<ServiceType> {
  // /// Returns the service name for the given [serviceID] and [languageCode] of current device locale.
  // /// If the [serviceID] is not found in the list, it will return the [serviceID] with the first letter of each word capitalized.
  // /// If the [serviceID] is found in the list, it will return the service name in the given [languageCode].
  // /// If the [languageCode] is not found in the list, it will return the service name in English.
  // /// If the [languageCode] is not found in the list, it will return the service name in Arabic.
  // ///
  // String? getServiceName(
  //   String serviceID,
  //   String languageCode,
  // ) {
  //   final ServiceType? serviceType = firstWhereOrNull(
  //     (ServiceType element) => element.id == serviceID,
  //   );
  //   return serviceType == null
  //       ? serviceID.replaceAll('_', ' ').capitalize
  //       : serviceType.name.tr();
  // }
  //
  // /// Returns the service name in Arabic for the given [serviceID].
  // ///
  // String? getServiceARName(
  //   String serviceID,
  // ) {
  //   final ServiceType? serviceType = firstWhereOrNull(
  //     (ServiceType element) => element.id == serviceID,
  //   );
  //   return serviceType == null
  //       ? serviceID.replaceAll('_', ' ').capitalize
  //       : serviceType.arName;
  // }
  //
  // /// Returns the service name in English for the given [serviceID].
  // ///
  // String? getServiceENName(
  //   String serviceID,
  // ) {
  //   final ServiceType? serviceType = firstWhereOrNull(
  //     (ServiceType element) => element.id == serviceID,
  //   );
  //   return serviceType == null
  //       ? serviceID.replaceAll('_', ' ').capitalize
  //       : serviceType.enName;
  // }
}
