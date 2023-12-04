import 'package:collection/collection.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/service_type.dart';

class ServiceHelper {
  static String getServiceName(
    List<ServiceType> stageServices,
    String serviceID,
    String languageCode,
  ) {
    final ServiceType? serviceType = stageServices
        .firstWhereOrNull((ServiceType element) => element.id == serviceID);
    return serviceType == null
        ? serviceID.replaceAll('_', ' ').capitalize
        : serviceType.getName(languageCode);
  }

  static String getServiceARName(
    List<ServiceType> stageServices,
    String serviceID,
  ) {
    final ServiceType? serviceType = stageServices
        .firstWhereOrNull((ServiceType element) => element.id == serviceID);
    return serviceType == null
        ? serviceID.replaceAll('_', ' ').capitalize
        : serviceType.arName;
  }

  static String getServiceENName(
    List<ServiceType> stageServices,
    String serviceID,
  ) {
    final ServiceType? serviceType = stageServices
        .firstWhereOrNull((ServiceType element) => element.id == serviceID);
    return serviceType == null
        ? serviceID.replaceAll('_', ' ').capitalize
        : serviceType.enName;
  }
}
