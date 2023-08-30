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

  static const languageKey = 'language';
  static const dateFormatKey = 'date_format';
  static const timeFormatKey = 'time_format';
  static const orderOptionKey = 'order_option';
  static const serviceOrderKey = 'service_order';
  static const servicePackageOrderKey = 'service_package_order';
  static const servicePackageCounterKey = 'service_package_counter';
  static const serviceCounterKey = 'service_counter';

  AppSettings({
    this.language = 'ar',
    this.dateFormat = kDefaultDateTimeFormat,
    this.timeFormat = kDefaultTimeFormat,
    this.orderOption = OrderOption.mostSelling,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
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
      languageKey: language,
      dateFormatKey: dateFormat,
      timeFormatKey: timeFormat,
      orderOptionKey: orderOption.value,
      serviceOrderKey: serviceOrder,
      servicePackageOrderKey: servicePackageOrder,
      serviceCounterKey: serviceCounter,
      servicePackageCounterKey: servicePackageCounter,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      language: map[languageKey] as String,
      dateFormat: map[dateFormatKey] as String,
      timeFormat: map[timeFormatKey] as String,
      orderOption: map[orderOptionKey] == 'custom'
          ? OrderOption.custom
          : OrderOption.mostSelling,
      serviceOrder: Map.from(map[serviceOrderKey] ?? {}),
      servicePackageOrder: Map.from(map[servicePackageOrderKey] ?? {}),
      serviceCounter: Map.from(map[serviceCounterKey] ?? {}),
      servicePackageCounter: Map.from(map[servicePackageCounterKey] ?? {}),
    );
  }

  AppSettings copyWith({
    String? language,
    String? dateFormat,
    String? timeFormat,
    OrderOption? orderOption,
    Map<String, int>? serviceOrder,
    Map<String, int>? servicePackageOrder,
    Map<String, int>? serviceCounter,
    Map<String, int>? servicePackageCounter,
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
    );
  }
}
