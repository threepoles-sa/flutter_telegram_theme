import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/abstracts/abstract_service.dart';

import 'package:salon_template/data/models/service.dart';

class ServicesPackage extends AbstractService with EquatableMixin {
  /// The list of [Service]s that this [ServicesPackage] contains.
  final List<Service> services;

  /// Actual price of the [ServicesPackage] is total of all [Service]s prices.
  final double actualPrice;

  /// Discount amount of the [ServicesPackage] is the difference between [price] and [actualPrice].
  final double discountAmount;

  // final List<String> servicesIds;

  ServicesPackage({
    /// The Id of the [ServicesPackage] in the database.
    required super.id,

    /// The name of the [ServicesPackage] in English.
    // required super.nameEn,

    /// The name of the [ServicesPackage] in Arabic.
    required super.name,

    /// The price of the [ServicesPackage].
    required super.price,

    /// The total number of orders that this [ServicesPackage] has.
    required super.orderCount,

    /// The list of [Service]s that this [ServicesPackage] contains.
    required this.services,

    /// Whether the [ServicesPackage] is enabled or not for salon's services.
    super.isActive = true,

    /// Whether the [ServicesPackage] is deleted or not from salon's services.
    super.deleted = false,

    /// The order of the [ServicesPackage] in the list of salon's services.
    super.order = -1, // -1 means unordered
    super.imgUrl,
    this.actualPrice = 0.0,
    this.discountAmount = 0.0,
  });

  ServicesPackage copyWith({
    String? id,
    String? name,
    double? price,
    bool? isActive,
    int? orderCount,
    int? order,
    List<Service>? services,
    bool? deleted,
    String? imgUrl,
  }) =>
      ServicesPackage(
        id: id ?? this.id,
        // nameEn: nameEn ?? this.nameEn,
        name: name ?? this.name,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
        deleted: deleted ?? this.deleted,
        orderCount: orderCount ?? this.orderCount,
        services: services ?? this.services,
        order: order ?? this.order,
        imgUrl: imgUrl ?? this.imgUrl,
      );

  /// The total time of all [Service]s in this [ServicesPackage] in minutes.
  double get totalTime {
    double value = 0;
    for (Service service in services) {
      value += service.time;
    }
    return value;
  }

  /// The list of [Service]s ids that this [ServicesPackage] contains.
  List<String> get getServicesIds =>
      services.map((Service service) => service.id).toList();

  @override
  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        // 'name_en': nameEn,
        'name': name,
        'price': price,
        'enable': isActive,
        'deleted': deleted,
        'order_count': orderCount,
        'order': order,
        'services': services.map((Service x) => x.toMap()).toList(),
        'img_url': imgUrl,
      };

  factory ServicesPackage.fromMap(
    Map<String, dynamic> map,
  ) =>
      ServicesPackage(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        price: map['price'].toDouble() ?? 0.0,
        isActive: map['enable'] ?? true,
        deleted: map['deleted'] ?? false,
        orderCount: map['order_count'] ?? 0,
        order: map['order'] ?? -1,
        services:
            List<Service>.from(map['services']?.map((x) => Service.fromMap(x))),
        imgUrl: map['img_url'] ?? '',
      );

  // Implement toJson & fromJson
  String toJson() => jsonEncode(toMap());

  factory ServicesPackage.fromJson(String source) =>
      ServicesPackage.fromMap(jsonDecode(source));

  factory ServicesPackage.fromResponse(Map<String, dynamic> map) {
    final Map<String, dynamic> attributes = map['attributes'];

    return ServicesPackage(
      id: map['id'] ?? '',
      name: attributes['name'] ?? '',
      price: double.tryParse(attributes['price'].toString()) ?? 0.0,
      actualPrice: double.tryParse(attributes['total_price'].toString()) ?? 0.0,
      discountAmount:
          double.tryParse(attributes['Discount_amount'].toString()) ?? 0.0,
      isActive: attributes['status'] == 'active',
      deleted: attributes['deleted_at'] == null,
      orderCount: attributes['order_count'] ?? 0,
      order: attributes['order'] ?? -1,
      services: List<Service>.from(
        (attributes['services'] as List<dynamic>)
            .map((x) => Service.fromResponse(x)),
      ),
      imgUrl: attributes['image'],
    );
  }

  @override
  String toString() =>
      'ServicesGroup{id: $id, name: $name, price: $price, enabled: $isActive, deleted: $deleted, orderCount: $orderCount, order: $order, services: $services, imgUrl: $imgUrl}';

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        price,
        isActive,
        services,
        deleted,
        imgUrl,
        description,
        actualPrice,
        discountAmount,
      ];
}
