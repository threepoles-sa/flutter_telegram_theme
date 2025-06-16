import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';

extension ServicesPackageX on ServicesPackage {
  bool get hasNegativeDiscount {
    final double totalServicesPrice = services.getTotalPrice;
    return price > totalServicesPrice;
  }

  static bool hasNegativeDiscountFromValues({
    required List<Service> services,
    required double price,
  }) {
    final double totalServicesPrice = services.getTotalPrice;
    return price > totalServicesPrice;
  }

  static double getDiscountAmountFromValues({
    required List<Service> services,
    required double price,
  }) {
    final double totalServicesPrice = services.getTotalPrice;
    return totalServicesPrice - price;
  }
}
