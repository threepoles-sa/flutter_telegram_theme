import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/abstracts/abstract_service.dart';

import 'package:salon_template/data/models/service.dart';

class ServicesPackage extends AbstractService with EquatableMixin {
  /// The list of [Service]s that this [ServicesPackage] contains.
  final List<Service> services;

  ServicesPackage({
    /// The Id of the [ServicesPackage] in the database.
    required super.id,

    /// The name of the [ServicesPackage] in English.
    required super.nameEn,

    /// The name of the [ServicesPackage] in Arabic.
    required super.nameAr,

    /// The price of the [ServicesPackage].
    required super.price,

    /// The total number of orders that this [ServicesPackage] has.
    required super.orderCount,

    /// The list of [Service]s that this [ServicesPackage] contains.
    required this.services,

    /// Whether the [ServicesPackage] is enabled or not for salon's services.
    super.enabled = true,

    /// Whether the [ServicesPackage] is deleted or not from salon's services.
    super.deleted = false,

    /// The order of the [ServicesPackage] in the list of salon's services.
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
