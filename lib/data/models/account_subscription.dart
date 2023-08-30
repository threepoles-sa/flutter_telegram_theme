class AccountSubscription {
  String? id;
  final String salonId;
  final String discountCode;
  final double price;
  final String type; // Type of membership can be Basic, Plus, Pro
  final DateTime startDate;
  final DateTime endDate;

  AccountSubscription({
    this.id,
    required this.salonId,
    required this.discountCode,
    required this.price,
    required this.type,
    required this.startDate,
    required this.endDate,
  });

  AccountSubscription copyWith(
          {String? id,
          String? salonId,
          String? discountCode,
          double? price,
          String? type,
          DateTime? startDate,
          DateTime? endDate}) =>
      AccountSubscription(
        id: id ?? this.id,
        discountCode: discountCode ?? this.discountCode,
        price: price ?? this.price,
        type: type ?? this.type,
        salonId: salonId ?? this.salonId,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
      );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'salon_id': salonId,
      'price': price,
      'discount_code': discountCode,
      'type': type,
      'start_date': startDate,
      'end_date': endDate,
    };
  }

  factory AccountSubscription.fromMap(
    Map<String, dynamic> map,
  ) =>
      AccountSubscription(
        id: map['id'] ?? '',
        salonId: map['salon_id'] ?? '',
        type: map['type'] ?? '',
        discountCode: map['discount_code'] ?? '',
        price: map['price'] ?? 0.0,
        startDate: map['start_date'] ?? DateTime.now(),
        endDate: map['end_date'] ?? DateTime.now(),
      );

  bool isSubscriptionValid() {
    return DateTime.now().isBefore(endDate);
  }

  @override
  String toString() {
    return 'AccountSubscription{id: $id, salonId: $salonId, discountCode: $discountCode, price: $price, type: $type, startDate: $startDate, endDate: $endDate}';
  }
}
