class SubscriptionDiscount {
  final String discountCode;
  final String
      type; // The type of discount can be a free period or a discount of the subscription cost
  final int
      validUpTo; // If the type of discount equals to free period, this attribute will represent the days of this period.
  final DateTime createdAt;
  final DateTime startDate;
  final DateTime endDate;

  SubscriptionDiscount(
      {required this.discountCode,
      required this.type,
      required this.createdAt,
      required this.validUpTo,
      required this.startDate,
      required this.endDate});

  SubscriptionDiscount copyWith({
    String? discountCode,
    String? type,
    int? validUpTo,
    DateTime? createdAt,
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      SubscriptionDiscount(
          discountCode: discountCode ?? this.discountCode,
          type: type ?? this.type,
          createdAt: createdAt ?? this.createdAt,
          validUpTo: validUpTo ?? this.validUpTo,
          startDate: startDate ?? this.startDate,
          endDate: endDate ?? this.endDate);

  Map<String, dynamic> toMap() {
    return {
      'discount_code': discountCode,
      'type': type,
      'valid_up_to': validUpTo,
      'created_at': createdAt,
      'start_date': startDate,
      'end_date': endDate,
    };
  }

  factory SubscriptionDiscount.fromMap(
    Map<String, dynamic> map,
  ) =>
      SubscriptionDiscount(
        discountCode: map['discount_code'] ?? '',
        type: map['type'] ?? '',
        createdAt: map['created_at'] ?? DateTime.now(),
        startDate: map['start_date'] ?? DateTime.now(),
        endDate: map['end_date'] ?? DateTime.now(),
        validUpTo: map['valid_up_to'] ?? DateTime.now(),
      );

  bool isDiscountValid() {
    return DateTime.now().isBefore(endDate);
  }
}
