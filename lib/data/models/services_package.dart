import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/abstracts/abstract_service.dart';

import 'package:salon_template/data/models/service.dart';

class ServicesPackage extends AbstractService with EquatableMixin {
  final List<Service> services;

  ServicesPackage({
    required super.id,
    required super.nameEn,
    required super.nameAr,
    required super.price,
    required super.orderCount,
    required this.services,
    super.enabled = true,
    super.deleted = false,
    super.order = -1, // -1 means unordered
  });

  ServicesPackage copyWith({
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
      ServicesPackage(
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
    for (Service service in services) {
      value += service.time;
    }
    return value;
  }

  @override
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'name_en': nameEn,
        'name_ar': nameAr,
        'price': price,
        'enable': enabled,
        'deleted': deleted,
        'order_count': orderCount,
        'order': order,
        'services': services.map((Service x) => x.toMap()).toList(),
      };

  factory ServicesPackage.fromMap(
    Map<String, dynamic> map,
  ) =>
      ServicesPackage(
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
  String toString() =>
      'ServicesGroup{id: $id, nameEn: $nameEn, nameAr: $nameAr, price: $price, enabled: $enabled, deleted: $deleted, orderCount: $orderCount, order: $order, services: $services}';

  @override
  List<Object?> get props => <Object?>[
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

// @override
// bool operator ==(Object other) =>
//     identical(this, other) ||
//     other is ServicesGroup &&
//         runtimeType == other.runtimeType &&
//         services == other.services;
//
// @override
// int get hashCode {
//   return services.hashCode ^
//       id.hashCode ^
//       nameAr.hashCode ^
//       nameEn.hashCode ^
//       price.hashCode ^
//       enabled.hashCode ^
//       services.hashCode ^
//       deleted.hashCode ^
//       order.hashCode ^
//       orderCount.hashCode;
// }
}
