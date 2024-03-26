import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';

class UserPreferences {
  final String language;
  final String dateFormat;
  final String timeFormat;
  final double extraFontSize;

  // This settings for customize service order and service packages
  final ServicesOrderOption servicesOrderOption;

  /// String => id of service
  /// Int => index of service
  final Map<String, int> serviceOrder;
  final Map<String, int> servicePackageOrder;

  // Variable for count how many times the service order from
  final Map<String, int> serviceCounter;
  final Map<String, int> servicePackageCounter;


  const UserPreferences({
    this.language = 'ar',
    this.dateFormat = kDefaultDateTimeFormat,
    this.timeFormat = kDefaultTimeFormat,
    this.extraFontSize = 0,
    this.servicesOrderOption = ServicesOrderOption.mostSelling,
    this.serviceOrder = const <String, int>{},
    this.servicePackageOrder = const <String, int>{},
    this.serviceCounter = const <String, int>{},
    this.servicePackageCounter = const <String, int>{},
  });


  /// Increase the counter of the service
  /// [serviceId] is the id of the service.
  /// [serviceCounter] is the current counter of the service.
  UserPreferences increaseServiceCounter(String serviceId) {
    final int counter = serviceCounter[serviceId] ?? 0;

    return copyWith(
      serviceCounter: <String, int>{
        ...serviceCounter,
        serviceId: counter + 1,
      },
    );
  }

  /// Increase the counter of the service package
  /// [servicePackageId] is the id of the service package.
  /// [servicePackageCounter] is the current counter of the service package.

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreferences &&
          runtimeType == other.runtimeType &&
          language == other.language &&
          dateFormat == other.dateFormat &&
          timeFormat == other.timeFormat &&
          extraFontSize == other.extraFontSize &&
          servicesOrderOption == other.servicesOrderOption &&
          serviceOrder == other.serviceOrder &&
          servicePackageOrder == other.servicePackageOrder &&
          serviceCounter == other.serviceCounter &&
          servicePackageCounter == other.servicePackageCounter);

  @override
  int get hashCode =>
      language.hashCode ^
      dateFormat.hashCode ^
      timeFormat.hashCode ^
      extraFontSize.hashCode ^
      servicesOrderOption.hashCode ^
      serviceOrder.hashCode ^
      servicePackageOrder.hashCode ^
      serviceCounter.hashCode ^
      servicePackageCounter.hashCode;

  @override
  String toString() =>
      'UserPreferences{ language: $language, dateFormat: $dateFormat, timeFormat: $timeFormat, extraFontSize: $extraFontSize, servicesOrderOption: $servicesOrderOption, serviceOrder: $serviceOrder, servicePackageOrder: $servicePackageOrder, serviceCounter: $serviceCounter, servicePackageCounter: $servicePackageCounter,}';

  UserPreferences copyWith({
    String? language,
    String? dateFormat,
    String? timeFormat,
    double? extraFontSize,
    ServicesOrderOption? servicesOrderOption,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
  }) =>
      UserPreferences(
        language: language ?? this.language,
        dateFormat: dateFormat ?? this.dateFormat,
        timeFormat: timeFormat ?? this.timeFormat,
        extraFontSize: extraFontSize ?? this.extraFontSize,
        servicesOrderOption: servicesOrderOption ?? this.servicesOrderOption,
        serviceOrder: serviceOrder ?? this.serviceOrder,
        servicePackageOrder: servicePackageOrder ?? this.servicePackageOrder,
        serviceCounter: serviceCounter ?? this.serviceCounter,
        servicePackageCounter:
            servicePackageCounter ?? this.servicePackageCounter,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'language': language,
        'dateFormat': dateFormat,
        'timeFormat': timeFormat,
        'extraFontSize': extraFontSize,
        'servicesOrderOption': servicesOrderOption.name,
        'serviceOrder': serviceOrder,
        'servicePackageOrder': servicePackageOrder,
        'serviceCounter': serviceCounter,
        'servicePackageCounter': servicePackageCounter,
      };

  factory UserPreferences.fromMap(Map<String, dynamic> map) => UserPreferences(
        language: map['language'] as String? ?? 'ar',
        dateFormat: map['dateFormat'] as String? ?? kDefaultDateTimeFormat,
        timeFormat: map['timeFormat'] as String? ?? kDefaultTimeFormat,
        extraFontSize: map['extraFontSize'] as double? ?? 0,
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
      );

//</editor-fold>
}
