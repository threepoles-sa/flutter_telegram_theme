import 'package:equatable/equatable.dart';

import 'service.dart';

class ServicesGroup extends Equatable {
  final String? id;
  String nameEn;
  String nameAr;
  double price;
  bool enabled;
  bool deleted;
  int orderCount;
  int order;
  final List<Service> services;

  ServicesGroup({
    this.id,
    required this.nameEn,
    required this.nameAr,
    required this.price,
    required this.enabled,
    this.deleted = false,
    required this.orderCount,
    required this.services,
    this.order = -1, // -1 means unordered
  });

  String getServicesGroupName(String languageCode) {
    return languageCode == 'ar'
        ? nameAr.isNotEmpty
            ? nameAr
            : nameEn
        : nameEn.isNotEmpty
            ? nameEn
            : nameAr;
  }

  ServicesGroup copyWith({
    String? id,
    String? nameEn,
    String? nameAr,
    double? price,
    bool? enabled,
    int? orderCount,
    int? order,
    List<Service>? services,
    bool? deleted,
  }) =>
      ServicesGroup(
        id: id ?? this.id,
        nameEn: nameEn ?? this.nameEn,
        nameAr: nameAr ?? this.nameAr,
        price: price ?? this.price,
        enabled: enabled ?? this.enabled,
        deleted: deleted ?? this.deleted,
        orderCount: orderCount ?? this.orderCount,
        services: services ?? this.services,
        order: order ?? this.order,
      );

  double getTime() {
    double value = 0;
    for (var service in services) {
      value += service.time;
    }
    return value;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_ar': nameAr,
      'price': price,
      'enable': enabled,
      'deleted': deleted,
      'order_count': orderCount,
      'order': order,
      'services': services.map((x) => x.toMap()).toList(),
    };
  }

  factory ServicesGroup.fromMap(
    Map<String, dynamic> map,
  ) =>
      ServicesGroup(
        id: map['id'] ?? '',
        nameEn: map['name_en'] ?? '',
        nameAr: map['name_ar'] ?? '',
        price: map['price'].toDouble() ?? 0.0,
        enabled: map['enable'] ?? true,
        deleted: map['deleted'] ?? false,
        orderCount: map['order_count'] ?? 0,
        order: map['order'] ?? -1,
        services:
            List<Service>.from(map['services']?.map((x) => Service.fromMap(x))),
      );

  @override
  String toString() {
    return 'ServicesGroup{id: $id, nameEn: $nameEn, nameAr: $nameAr, price: $price, enabled: $enabled, deleted: $deleted, orderCount: $orderCount, order: $order, services: $services}';
  }

  @override
  List<Object?> get props => [
        id,
        nameAr,
        nameEn,
        price,
        // enabled,
        services,
        // deleted,
        // order,
        // orderCount,
      ];
}
