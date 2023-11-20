import 'package:salon_template/global.dart';

import 'app_settings_enumerate.dart';

class AppSettings {
  // This settings for customize service order and service packages
  final ServicesOrderOption servicesOrderOption;

  /// String => id of service
  /// Int => index of service
  late Map<String, int> serviceOrder;
  late Map<String, int> servicePackageOrder;

  // Variable for count how many times the service order from
  late Map<String, int> serviceCounter;
  late Map<String, int> servicePackageCounter;

  /// This variable for check if the user see all showcases in the application
  /// Key is page route name : Value referees to if the user saw showcase or not
  Map<String, bool>? showcasesCheck;

  AppSettings({
    this.servicesOrderOption = ServicesOrderOption.mostSelling,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
    this.showcasesCheck,
  }) {
    // Services order variables
    this.serviceOrder = serviceOrder ?? {};
    this.servicePackageOrder = servicePackageOrder ?? {};

    // Services counter variables
    this.serviceCounter = serviceCounter ?? {};
    this.servicePackageCounter = servicePackageCounter ?? {};
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettings &&
          runtimeType == other.runtimeType &&
          servicesOrderOption == other.servicesOrderOption &&
          serviceOrder == other.serviceOrder &&
          servicePackageOrder == other.servicePackageOrder &&
          serviceCounter == other.serviceCounter &&
          servicePackageCounter == other.servicePackageCounter &&
          showcasesCheck == other.showcasesCheck);

  @override
  int get hashCode =>
      servicesOrderOption.hashCode ^
      serviceOrder.hashCode ^
      servicePackageOrder.hashCode ^
      serviceCounter.hashCode ^
      servicePackageCounter.hashCode ^
      showcasesCheck.hashCode;

  @override
  String toString() {
    return 'AppSettings{ servicesOrderOption: $servicesOrderOption, serviceOrder: $serviceOrder, servicePackageOrder: $servicePackageOrder, serviceCounter: $serviceCounter, servicePackageCounter: $servicePackageCounter, showcasesCheck: $showcasesCheck,}';
  }

  AppSettings copyWith({
    ServicesOrderOption? servicesOrderOption,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
    Map<String, bool>? showcasesCheck,
  }) {
    return AppSettings(
      servicesOrderOption: servicesOrderOption ?? this.servicesOrderOption,
      serviceOrder: serviceOrder ?? this.serviceOrder,
      servicePackageOrder: servicePackageOrder ?? this.servicePackageOrder,
      serviceCounter: serviceCounter ?? this.serviceCounter,
      servicePackageCounter:
          servicePackageCounter ?? this.servicePackageCounter,
      showcasesCheck: showcasesCheck ?? this.showcasesCheck,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'servicesOrderOption': servicesOrderOption,
      'serviceOrder': serviceOrder,
      'servicePackageOrder': servicePackageOrder,
      'serviceCounter': serviceCounter,
      'servicePackageCounter': servicePackageCounter,
      'showcasesCheck': showcasesCheck,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      servicesOrderOption:
          map['servicesOrderOption'] ?? ServicesOrderOption.mostSelling,
      serviceOrder: Map.from(map['serviceOrder'] ?? {}),
      servicePackageOrder: Map.from(map['servicePackageOrder'] ?? {}),
      serviceCounter: Map.from(map['serviceCounter'] ?? {}),
      servicePackageCounter: Map.from(map['servicePackageCounter'] ?? {}),
      showcasesCheck: map['showcasesCheck'],
    );
  }

//</editor-fold>
}
