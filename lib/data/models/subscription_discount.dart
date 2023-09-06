import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/subscription_discount.freezed.dart';

part 'subscription_discount.g.dart';

@freezed
class SubscriptionDiscount with _$SubscriptionDiscount {
  const SubscriptionDiscount._();

  const factory SubscriptionDiscount({
    required String discountCode,
    required String
        type, // The type of discount can be a free period or a discount of the subscription cost
    required int?
        freeDays, // If the type of discount equals to free period, this attribute will represent the days of this period.
    required DateTime createdAt,
    required DateTime startDate,
    required DateTime endDate,
  }) = _SubscriptionDiscount;

  factory SubscriptionDiscount.fromJson(Map<String, Object?> json) =>
      _$SubscriptionDiscountFromJson(json);

  bool isDiscountValid() {
    return DateTime.now().isBefore(endDate);
  }
}
