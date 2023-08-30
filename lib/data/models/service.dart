import 'dart:convert';
import 'package:equatable/equatable.dart';

class Service extends Equatable {
  final String serviceId;
  final String docId;
  String arName;
  String enName;
  double time;
  double price;
  bool isAvailable;
  bool deleted;
  int orderCount;
  int order;

  String getName(String languageCode) => languageCode == 'ar' ? arName : enName;

  Service({
    required this.serviceId,
    required this.docId,
    required this.arName,
    required this.enName,
    required this.time,
    required this.price,
    required this.isAvailable,
    this.deleted = false,
    required this.orderCount,
    this.order = -1, // -1 means unordered
  });

  Service copyWith({
    String? serviceId,
    String? docId,
    String? arName,
    String? enName,
    double? time,
    double? price,
    bool? isAvailable,
    int? orderCount,
    int? order,
    bool? deleted,
  }) {
    return Service(
      serviceId: serviceId ?? this.serviceId,
      docId: docId ?? this.docId,
      arName: arName ?? this.arName,
      enName: enName ?? this.enName,
      time: time ?? this.time,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
      deleted: deleted ?? this.deleted,
      orderCount: orderCount ?? this.orderCount,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': serviceId,
      'doc_id': docId,
      'ar_name': arName,
      'en_name': enName,
      'time': time,
      'price': price,
      'is_available': isAvailable,
      'deleted': deleted,
      'order_count': orderCount,
      'order': order,
    };
  }

  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(
      serviceId: map['id'] ?? '',
      docId: map['doc_id'] ?? '',
      arName: map['ar_name'],
      enName: map['en_name'],
      time: double.tryParse(map['time'].toString()) ?? 0.0,
      price: double.tryParse(map['price'].toString()) ?? 0.0,
      isAvailable: map['is_available'] ?? true,
      deleted: map['deleted'] ?? false,
      orderCount: map['order_count'] ?? 0,
      order: map['order'] ?? -1,
    );
  }

  factory Service.fromJson(String source) =>
      Service.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Service{serviceId: $serviceId, docId: $docId, arName: $arName, enName: $enName, time: $time, price: $price, isAvailable: $isAvailable, deleted: $deleted, orderCount: $orderCount, order: $order}';
  }

  @override
  List<Object?> get props => [
        serviceId,
        docId,
        arName,
        enName,
        time,
        price,
        // isAvailable,
        // deleted
        // order,
        // orderCount,
      ];
}
