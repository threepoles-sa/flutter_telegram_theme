import 'package:equatable/equatable.dart';

/// Result of coupon validation.
class CouponValidationResult extends Equatable {
  const CouponValidationResult({
    required this.isValid,
    required this.message,
    this.discountType,
    this.discountAmount,
  });

  final bool isValid;
  final String message;
  final String? discountType;
  final double? discountAmount;

  factory CouponValidationResult.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? data =
        json['data'] as Map<String, dynamic>?;
    final Map<String, dynamic>? appliedCoupon =
        json['applied_coupon'] as Map<String, dynamic>?;

    final bool isValid = json['valid'] == true ||
        data?['valid'] == true ||
        json['can_proceed'] == true ||
        data?['can_proceed'] == true ||
        json['status'] == 'ok' ||
        json['status'] == 'valid' ||
        json['success'] == true;

    final String message = json['message']?.toString() ??
        data?['message']?.toString() ??
        (isValid ? 'Coupon is valid' : 'Invalid coupon');

    String? discountType = appliedCoupon?['type']?.toString() ??
        data?['discount_type']?.toString() ??
        json['discount_type']?.toString();

    // Normalize 'percent' to 'percentage'
    if (discountType == 'percent') {
      discountType = 'percentage';
    }

    double? discountAmount;
    if (appliedCoupon != null && appliedCoupon['value'] != null) {
      discountAmount = double.tryParse(appliedCoupon['value'].toString());
    } else {
      discountAmount = double.tryParse(
        (data?['discount_amount'] ?? json['discount_amount'] ?? 0).toString(),
      );
    }

    return CouponValidationResult(
      isValid: isValid,
      message: message,
      discountType: discountType,
      discountAmount: discountAmount,
    );
  }

  bool get isPercentage => discountType == 'percentage';
  bool get isFixed => discountType == 'fixed';

  @override
  List<Object?> get props =>
      <Object?>[isValid, message, discountType, discountAmount];
}
