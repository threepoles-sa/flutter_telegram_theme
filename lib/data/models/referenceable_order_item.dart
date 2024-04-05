enum OrderItemType {
  SERVICE,
  SERVICE_PACKAGE;

  bool get isService => this == OrderItemType.SERVICE;

  bool get isServicePackage => this == OrderItemType.SERVICE_PACKAGE;

  factory OrderItemType.fromString(String type) {
    switch (type) {
      case 'service':
        return OrderItemType.SERVICE;
      case 'package':
        return OrderItemType.SERVICE_PACKAGE;
      default:
        return OrderItemType.SERVICE;
    }
  }
}

class ReferenceableOrderItem {
  final String id;
  final String orderId;
  final OrderItemType type;

  /// The id of the service or service package
  final String serviceId;

  ReferenceableOrderItem({
    required this.id,
    required this.orderId,
    required this.type,
    required this.serviceId,
  });

  factory ReferenceableOrderItem.fromResponse(Map<String, dynamic> response) =>
      ReferenceableOrderItem(
        id: response['id'].toString(),
        orderId: response['order_id'].toString(),
        type: OrderItemType.fromString(response['referencable_type']),
        serviceId: response['referencable_id'].toString(),
      );

  ReferenceableOrderItem copyWith({
    String? id,
    String? orderId,
    OrderItemType? type,
    String? serviceId,
  }) =>
      ReferenceableOrderItem(
        id: id ?? this.id,
        orderId: orderId ?? this.orderId,
        type: type ?? this.type,
        serviceId: serviceId ?? this.serviceId,
      );

  @override
  String toString() =>
      'ReferenceableOrderItem{id: $id, orderId: $orderId, type: $type, serviceId: $serviceId}';
}
