import 'dart:convert';

import '../../constants/app_constants.dart';

enum OrderOption {
  mostSelling('most_selling'),
  custom('custom');

  const OrderOption(this.value);

  final String value;
}

class AppSettings {
  final String language;
  final String dateFormat;
  final String timeFormat;

  // This settings for customize service order and service packages
  final OrderOption orderOption;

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
    this.language = 'ar',
    this.dateFormat = kDefaultDateTimeFormat,
    this.timeFormat = kDefaultTimeFormat,
    this.orderOption = OrderOption.mostSelling,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
    Map<String, bool>? showcasesCheck,
  }) {
    // Services order variables
    this.serviceOrder = serviceOrder ?? {};
    this.servicePackageOrder = servicePackageOrder ?? {};

    // Services counter variables
    this.serviceCounter = serviceCounter ?? {};
    this.servicePackageCounter = servicePackageCounter ?? {};
  }

  String toJson() => jsonEncode(toMap());

  factory AppSettings.fromJson(String data) {
    if (data.isNotEmpty) {
      return AppSettings.fromMap(jsonDecode(data));
    } else {
      return AppSettings(
        language: kDefaultLanguage,
        dateFormat: kDefaultDateTimeFormat,
        timeFormat: kDefaultTimeFormat,
      );
    }
  }

  @override
  String toString() {
    return 'AppSettings{language: $language, dateFormat: $dateFormat, timeFormat: $timeFormat, orderOption: $orderOption, serviceOrder: $serviceOrder, servicePackageOrder: $servicePackageOrder}';
  }

  Map<String, dynamic> toMap() {
    return {
      'language': language,
      'dateFormat': dateFormat,
      'timeFormat': timeFormat,
      'orderOption': orderOption,
      'serviceOrder': serviceOrder,
      'servicePackageOrder': servicePackageOrder,
      'serviceCounter': serviceCounter,
      'servicePackageCounter': servicePackageCounter,
      'showcasesCheck': showcasesCheck,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      language: map['language'] as String,
      dateFormat: map['dateFormat'] as String,
      timeFormat: map['timeFormat'] as String,
      orderOption: map['orderOption'] as OrderOption,
      serviceOrder: map['serviceOrder'] as Map<String, int>,
      servicePackageOrder: map['servicePackageOrder'] as Map<String, int>,
      serviceCounter: map['serviceCounter'] as Map<String, int>,
      servicePackageCounter: map['servicePackageCounter'] as Map<String, int>,
      showcasesCheck: map['showcasesCheck'] as Map<String, bool>,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          runtimeType == other.runtimeType &&
          language == other.language &&
          dateFormat == other.dateFormat &&
          timeFormat == other.timeFormat &&
          orderOption == other.orderOption &&
          serviceOrder == other.serviceOrder &&
          servicePackageOrder == other.servicePackageOrder &&
          serviceCounter == other.serviceCounter &&
          servicePackageCounter == other.servicePackageCounter &&
          showcasesCheck == other.showcasesCheck;

  @override
  int get hashCode =>
      language.hashCode ^
      dateFormat.hashCode ^
      timeFormat.hashCode ^
      orderOption.hashCode ^
      serviceOrder.hashCode ^
      servicePackageOrder.hashCode ^
      serviceCounter.hashCode ^
      servicePackageCounter.hashCode ^
      showcasesCheck.hashCode;

  AppSettings copyWith({
    String? language,
    String? dateFormat,
    String? timeFormat,
    OrderOption? orderOption,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
    Map<String, bool>? showcasesCheck,
  }) {
    return AppSettings(
      language: language ?? this.language,
      dateFormat: dateFormat ?? this.dateFormat,
      timeFormat: timeFormat ?? this.timeFormat,
      orderOption: orderOption ?? this.orderOption,
      serviceOrder: serviceOrder ?? this.serviceOrder,
      servicePackageOrder: servicePackageOrder ?? this.servicePackageOrder,
      serviceCounter: serviceCounter ?? this.serviceCounter,
      servicePackageCounter:
          servicePackageCounter ?? this.servicePackageCounter,
      showcasesCheck: showcasesCheck ?? this.showcasesCheck,
    );
  }
}
