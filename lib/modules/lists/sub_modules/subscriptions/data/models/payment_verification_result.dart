import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';

/// Result of payment verification after checkout callback.
class PaymentVerificationResult extends Equatable {
  const PaymentVerificationResult({
    required this.success,
    this.message,
    this.subscription,
    this.retryUrl,
    this.isNotFound = false,
    this.isCancelled = false,
  });

  final bool success;
  final String? message;
  final Subscription? subscription;
  final String? retryUrl;
  final bool isNotFound;
  final bool isCancelled;

  factory PaymentVerificationResult.fromJson(Map<String, dynamic> json) {
    final String status = (json['status']?.toString() ?? '').toLowerCase();
    final bool success = status == 'completed';
    final bool isCancelled = status == 'cancelled';

    final Map<String, dynamic>? data =
        json['data'] as Map<String, dynamic>?;

    final String? message = json['message']?.toString() ??
        data?['message']?.toString() ??
        data?['failure_reason']?.toString();

    final dynamic subscriptionData =
        json['subscription'] ?? data?['subscription'];
    final Subscription? subscription = subscriptionData != null
        ? Subscription.fromJson(subscriptionData as Map<String, dynamic>)
        : null;

    final String? retryUrl = json['redirect_url']?.toString() ??
        data?['redirect_url']?.toString() ??
        json['payment_url']?.toString() ??
        data?['payment_url']?.toString() ??
        data?['checkout_url']?.toString() ??
        json['checkout_url']?.toString();

    return PaymentVerificationResult(
      success: success,
      message: message,
      subscription: subscription,
      retryUrl: retryUrl,
      isNotFound: false,
      isCancelled: isCancelled,
    );
  }

  bool get hasFailed => !success;
  bool get canRetry => retryUrl != null && retryUrl!.isNotEmpty;

  @override
  List<Object?> get props => <Object?>[
        success,
        message,
        subscription,
        retryUrl,
        isNotFound,
        isCancelled,
      ];
}
