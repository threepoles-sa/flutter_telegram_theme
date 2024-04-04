import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/abstracts/abstract_service.dart';
import 'package:salon_template/data/models/service_type.dart';

class Service extends AbstractService with EquatableMixin {
  /// The time in minutes that the service takes.
  final double time;

  /// The id of the [ServiceType] that this service belongs to.
  // final String serviceTypeId;

  Service({
    /// The id of the [ServiceType] that this service belongs to.
    // required this.serviceTypeId,

    /// The id of the [Service] in the database.
    required super.id,

    /// The name of the [Service] in English.
    // required super.nameEn,

    /// The name of the [Service] in Arabic.
    required super.name,

    /// The price of the [Service].
    required super.price,

    /// The number of orders that this [Service] has.
    required super.orderCount,

    /// Whether the [Service] is enabled or not for salon's services.
    super.isActive = true,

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
      // serviceTypeId.isEmpty &&
      name.isEmpty &&
      // nameEn.isEmpty &&
      time == 0.0 &&
      price == 0.0 &&
      isActive &&
      !deleted &&
      orderCount == 0 &&
      order == -1;

  Service copyWith({
    String? serviceTypeId,
    String? id,
    String? name,
    double? price,
    bool? isActive,
    int? orderCount,
    int? order,
    bool? deleted,
    double? time,
    String? imgUrl,
  }) =>
      Service(
        // serviceTypeId: serviceTypeId ?? this.serviceTypeId,
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
        deleted: deleted ?? this.deleted,
        orderCount: orderCount ?? this.orderCount,
        order: order ?? this.order,
        time: time ?? this.time,
        imgUrl: imgUrl ?? this.imgUrl,
      );

  @override
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'name': name,
        'time': time,
        'price': price,
        'enabled': isActive,
        'deleted': deleted,
        'order_count': orderCount,
        'order': order,
        'img_url': imgUrl,
      };

  factory Service.fromMap(Map<String, dynamic> map) => Service(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        time: double.tryParse(map['time'].toString()) ?? 0.0,
        price: double.tryParse(map['price'].toString()) ?? 0.0,
        isActive: map['is_active'] ?? true,
        deleted: map['deleted'] ?? false,
        orderCount: map['order_count'] ?? 0,
        order: map['order'] ?? -1,
        imgUrl: map['img_url'],
      );

  factory Service.fromJson(String source) =>
      Service.fromMap(json.decode(source));

  String toJson() => json.encode(toMap());

  factory Service.fromResponse(Map<String, dynamic> map) => Service(
        id: map['id']?.toString() ?? '',
        name: map['name'] ?? '',
        time: double.tryParse(map['avg_time'].toString()) ?? 0.0,
        price: double.tryParse(map['price'].toString()) ?? 0.0,
        isActive: (map['status'] ?? 'active') == 'active',
        deleted: map['deleted_at'] != null,
        orderCount: map['order_count'] ?? 0,
        order: map['order'] ?? -1,
        imgUrl: map['image'],
      );

  /// This method is used to convert the response from the server to a [Service] object.
  /// With `data` map
  factory Service.fromResponse2(Map<String, dynamic> map) {
    final Map<String, dynamic> serviceAttributes = map['attributes'];
    return Service(
        id: map['id']?.toString() ?? '',
        name: serviceAttributes['name'] ?? '',
        time: double.tryParse(serviceAttributes['avg_time'].toString()) ?? 0.0,
        price: double.tryParse(serviceAttributes['price'].toString()) ?? 0.0,
        isActive: (serviceAttributes['status'] ?? 'active') == 'active',
        deleted: serviceAttributes['deletedAt'] != null,
        orderCount: serviceAttributes['order_count'] ?? 0,
        order: serviceAttributes['order'] ?? -1,
        imgUrl: serviceAttributes['image'],
      );
  }

  @override
  String toString() =>
      'Service{id: $id, arName: $name, time: $time, price: $price, enabled: $isActive, deleted: $deleted, orderCount: $orderCount, order: $order, imgUrl: $imgUrl}';

  @override
  List<Object?> get props => <Object?>[
        id,
        // serviceTypeId,
        name,
        time,
        price,
        isActive,
        deleted,
        deleted,
        // order,
        // orderCount,
      ];
}
