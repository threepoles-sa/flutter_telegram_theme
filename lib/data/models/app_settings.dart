import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';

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
  final Map<String, Map<String, bool>> showcasesCheck;

  AppSettings({
    this.servicesOrderOption = ServicesOrderOption.mostSelling,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
    this.showcasesCheck = kShowCases,
  }) {
    // Services order variables
    this.serviceOrder = serviceOrder ?? <String, int>{};
    this.servicePackageOrder = servicePackageOrder ?? <String, int>{};

    // Services counter variables
    this.serviceCounter = serviceCounter ?? <String, int>{};
    this.servicePackageCounter = servicePackageCounter ?? <String, int>{};
  }

  /// Check if the instance of [AppSettings] empty.
  bool get isEmpty =>
      servicesOrderOption == ServicesOrderOption.mostSelling &&
      serviceOrder.isEmpty &&
      servicePackageOrder.isEmpty &&
      serviceCounter.isEmpty &&
      servicePackageCounter.isEmpty &&
      showcasesCheck.isEmpty;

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
  String toString() =>
      'AppSettings{ servicesOrderOption: $servicesOrderOption, serviceOrder: $serviceOrder, servicePackageOrder: $servicePackageOrder, serviceCounter: $serviceCounter, servicePackageCounter: $servicePackageCounter, showcasesCheck: $showcasesCheck,}';

  AppSettings copyWith({
    ServicesOrderOption? servicesOrderOption,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
    Map<String, Map<String, bool>>? showcasesCheck,
  }) =>
      AppSettings(
        servicesOrderOption: servicesOrderOption ?? this.servicesOrderOption,
        serviceOrder: serviceOrder ?? this.serviceOrder,
        servicePackageOrder: servicePackageOrder ?? this.servicePackageOrder,
        serviceCounter: serviceCounter ?? this.serviceCounter,
        servicePackageCounter:
            servicePackageCounter ?? this.servicePackageCounter,
        showcasesCheck: showcasesCheck ?? this.showcasesCheck,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'servicesOrderOption': servicesOrderOption.value,
        'serviceOrder': serviceOrder,
        'servicePackageOrder': servicePackageOrder,
        'serviceCounter': serviceCounter,
        'servicePackageCounter': servicePackageCounter,
        'showcasesCheck': showcasesCheck,
      };

  factory AppSettings.fromMap(Map<String, dynamic> map) => AppSettings(
        servicesOrderOption: map['servicesOrderOption'] == 'custom'
            ? ServicesOrderOption.custom
            : ServicesOrderOption.mostSelling,
        serviceOrder:
            Map<String, int>.from(map['serviceOrder'] ?? <String, int>{}),
        servicePackageOrder: Map<String, int>.from(
          map['servicePackageOrder'] ?? <String, int>{},
        ),
        serviceCounter:
            Map<String, int>.from(map['serviceCounter'] ?? <String, int>{}),
        servicePackageCounter: Map<String, int>.from(
          map['servicePackageCounter'] ?? <String, int>{},
        ),
        showcasesCheck: Map<String, Map<String, bool>>.from(
          map['showcasesCheck'] ?? <String, Map<String, bool>>{},
        ),
      );

//</editor-fold>
}
