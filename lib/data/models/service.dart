import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/abstracts/abstract_service.dart';
import 'package:salon_template/data/models/service_type.dart';

class Service extends AbstractService with EquatableMixin {
  /// The time in minutes that the service takes.
  final double time;

  /// The id of the [ServiceType] that this service belongs to.
  final String serviceTypeId;

  Service({
    /// The id of the [ServiceType] that this service belongs to.
    required this.serviceTypeId,

    /// The id of the [Service] in the database.
    required super.id,

    /// The name of the [Service] in English.
    required super.nameEn,

    /// The name of the [Service] in Arabic.
    required super.nameAr,

    /// The price of the [Service].
    required super.price,

    /// The number of orders that this [Service] has.
    required super.orderCount,

    /// Whether the [Service] is enabled or not for salon's services.
    super.enabled = true,

    /// Whether the [Service] is deleted or not from salon's services.
    super.deleted = false,

    /// The order of the [Service] in the list of salon's services.
    super.order = -1, // -1 means unordered

    /// The time in minutes that the service takes.
    this.time = 0,
    super.imgUrl,
  });

  /// Check if the instance of [Service] empty.
  bool get isEmpty =>
      id.isEmpty &&
      serviceTypeId.isEmpty &&
      nameAr.isEmpty &&
      nameEn.isEmpty &&
      time == 0.0 &&
      price == 0.0 &&
      enabled &&
      !deleted &&
      orderCount == 0 &&
      order == -1;

  Service copyWith({
    String? serviceTypeId,
    String? id,
    String? nameEn,
    String? nameAr,
    double? price,
    bool? enabled,
    int? orderCount,
    int? order,
    bool? deleted,
    double? time,
    String? imgUrl,
  }) =>
      Service(
        serviceTypeId: serviceTypeId ?? this.serviceTypeId,
        id: id ?? this.id,
        nameEn: nameEn ?? this.nameEn,
        nameAr: nameAr ?? this.nameAr,
        price: price ?? this.price,
        enabled: enabled ?? this.enabled,
        deleted: deleted ?? this.deleted,
        orderCount: orderCount ?? this.orderCount,
        order: order ?? this.order,
        time: time ?? this.time,
        imgUrl: imgUrl ?? this.imgUrl,
      );

  @override
  Map<String, dynamic> toMap() => <String, dynamic>{
        'service_type_id': serviceTypeId,
        'id': id,
        'name_ar': nameAr,
        'name_en': nameEn,
        'time': time,
        'price': price,
        'enabled': enabled,
        'deleted': deleted,
        'order_count': orderCount,
        'order': order,
        'img_url': imgUrl,
      };

  factory Service.fromMap(Map<String, dynamic> map) => Service(
        id: map['id'] ?? '',
        serviceTypeId: map['service_type_id'] ?? '',
        nameAr: map['name_ar'],
        nameEn: map['name_en'],
        time: double.tryParse(map['time'].toString()) ?? 0.0,
        price: double.tryParse(map['price'].toString()) ?? 0.0,
        enabled: map['is_available'] ?? true,
        deleted: map['deleted'] ?? false,
        orderCount: map['order_count'] ?? 0,
        order: map['order'] ?? -1,
        imgUrl: map['img_url'],
      );

  factory Service.fromJson(String source) =>
      Service.fromMap(json.decode(source));

  @override
  String toString() =>
      'Service{serviceId: $serviceTypeId, docId: $id, arName: $nameAr, enName: $nameEn, time: $time, price: $price, enabled: $enabled, deleted: $deleted, orderCount: $orderCount, order: $order, imgUrl: $imgUrl}';

  @override
  List<Object?> get props => <Object?>[
        id,
        serviceTypeId,
        nameAr,
        nameEn,
        time,
        price,
        enabled,
        deleted,
        // deleted
        // order,
        // orderCount,
      ];
}
