import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/abstracts/abstract_service.dart';

class Service extends AbstractService with EquatableMixin {
  final double time;
  final String stageServiceId;

  /// Check if the instance of [Service] empty.
  bool get isEmpty =>
      id.isEmpty &&
      stageServiceId.isEmpty &&
      nameAr.isEmpty &&
      nameEn.isEmpty &&
      time == 0.0 &&
      price == 0.0 &&
      enabled &&
      !deleted &&
      orderCount == 0 &&
      order == -1;

  Service({
    required this.stageServiceId,
    required super.id,
    required super.nameEn,
    required super.nameAr,
    required super.price,
    required super.orderCount,
    super.enabled = true,
    super.deleted = false,
    super.order = -1, // -1 means unordered
    this.time = 0,
  });

  Service copyWith({
    String? stageServiceId,
    String? id,
    String? nameEn,
    String? nameAr,
    double? price,
    bool? enabled,
    int? orderCount,
    int? order,
    bool? deleted,
    double? time,
  }) =>
      Service(
        stageServiceId: stageServiceId ?? this.stageServiceId,
        id: id ?? this.id,
        nameEn: nameEn ?? this.nameEn,
        nameAr: nameAr ?? this.nameAr,
        price: price ?? this.price,
        enabled: enabled ?? this.enabled,
        deleted: deleted ?? this.deleted,
        orderCount: orderCount ?? this.orderCount,
        order: order ?? this.order,
        time: time ?? this.time,
      );

  @override
  Map<String, dynamic> toMap() => <String, dynamic>{
        'stage_service_id': stageServiceId,
        'id': id,
        'name_ar': nameAr,
        'name_en': nameEn,
        'time': time,
        'price': price,
        'enabled': enabled,
        'deleted': deleted,
        'order_count': orderCount,
        'order': order,
      };

  factory Service.fromMap(Map<String, dynamic> map) => Service(
        id: map['id'] ?? '',
        stageServiceId: map['stage_service_id'] ?? '',
        nameAr: map['name_ar'],
        nameEn: map['name_en'],
        time: double.tryParse(map['time'].toString()) ?? 0.0,
        price: double.tryParse(map['price'].toString()) ?? 0.0,
        enabled: map['is_available'] ?? true,
        deleted: map['deleted'] ?? false,
        orderCount: map['order_count'] ?? 0,
        order: map['order'] ?? -1,
      );

  factory Service.fromJson(String source) =>
      Service.fromMap(json.decode(source));

  @override
  String toString() =>
      'Service{serviceId: $stageServiceId, docId: $id, arName: $nameAr, enName: $nameEn, time: $time, price: $price, enabled: $enabled, deleted: $deleted, orderCount: $orderCount, order: $order}';

  @override
  List<Object?> get props => <Object?>[
        id,
        stageServiceId,
        nameAr,
        nameEn,
        time,
        price,
        enabled,
        // deleted
        // order,
        // orderCount,
      ];
}
