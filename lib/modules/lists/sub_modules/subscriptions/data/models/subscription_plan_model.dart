import 'package:equatable/equatable.dart';

/// Model representing a subscription plan available for purchase.
class SubscriptionPlan extends Equatable {
  const SubscriptionPlan({
    required this.id,
    required this.planName,
    required this.planCode,
    required this.price,
    required this.currency,
    required this.billingCycle,
    required this.duration,
    this.countryCode,
    this.defaultCoupon,
    this.defaultCouponDescription,
    this.isFree = false,
  });

  final String id;
  final String planName;
  final String planCode;
  final double price;
  final String currency;
  final String billingCycle;
  final int duration;
  final String? countryCode;
  final String? defaultCoupon;
  final String? defaultCouponDescription;
  final bool isFree;

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> attributes =
        json['attributes'] as Map<String, dynamic>? ?? json;

    int parseDuration() {
      final String billing =
          (attributes['billing_cycle'] ?? '').toString().toLowerCase();

      if (attributes['duration'] != null) {
        return int.tryParse(attributes['duration'].toString()) ?? 0;
      }
      if (attributes['duration_in_days'] != null) {
        return int.tryParse(attributes['duration_in_days'].toString()) ?? 0;
      }
      if (attributes['duration_days'] != null) {
        return int.tryParse(attributes['duration_days'].toString()) ?? 0;
      }

      if (attributes['duration_months'] != null) {
        final int months =
            int.tryParse(attributes['duration_months'].toString()) ?? 0;
        return months >= 12 ? 365 : (months * 30);
      }

      if (billing.contains('year') || billing.contains('annual')) return 365;
      if (billing.contains('quarter')) return 90;
      if (billing.contains('month')) return 30;

      return 0;
    }

    final double price = double.tryParse(
          (attributes['current_price'] ?? attributes['price'] ?? 0).toString(),
        ) ??
        0.0;

    return SubscriptionPlan(
      id: (attributes['id'] ?? json['id'] ?? '').toString(),
      planName: (attributes['plan_name'] ?? '').toString(),
      planCode: (attributes['plan_code'] ?? '').toString(),
      price: price,
      currency: (attributes['currency'] ?? 'SAR').toString().toUpperCase(),
      billingCycle: (attributes['billing_cycle'] ?? '').toString().toLowerCase(),
      duration: parseDuration(),
      countryCode: attributes['country_code']?.toString(),
      defaultCoupon: attributes['default_coupon']?.toString(),
      defaultCouponDescription:
          attributes['default_coupon_description']?.toString(),
      isFree: price <= 0,
    );
  }

  bool get isYearly => duration >= 360;
  bool get isMonthly => duration <= 31 && duration > 0;

  double get monthlyEquivalent => isYearly ? (price / 12) : price;

  @override
  List<Object?> get props => <Object?>[
        id,
        planName,
        planCode,
        price,
        currency,
        billingCycle,
        duration,
        countryCode,
        defaultCoupon,
        defaultCouponDescription,
        isFree,
      ];
}
