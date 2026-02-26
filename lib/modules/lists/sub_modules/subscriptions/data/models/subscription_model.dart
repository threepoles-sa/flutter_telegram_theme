import 'package:equatable/equatable.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';

/// Status of a subscription.
enum SubscriptionStatus {
  active,
  cancelled,
  expired,
  pending,
  inactive;

  static SubscriptionStatus fromString(String? value) {
    final String status = (value ?? 'inactive').toLowerCase();
    switch (status) {
      case 'active':
        return SubscriptionStatus.active;
      case 'cancelled':
      case 'canceled':
        return SubscriptionStatus.cancelled;
      case 'expired':
        return SubscriptionStatus.expired;
      case 'pending':
        return SubscriptionStatus.pending;
      default:
        return SubscriptionStatus.inactive;
    }
  }

  bool get isActive => this == SubscriptionStatus.active;
  bool get isCancelled => this == SubscriptionStatus.cancelled;
  bool get isExpired => this == SubscriptionStatus.expired;
  bool get isPending => this == SubscriptionStatus.pending;
  bool get isInactive => this == SubscriptionStatus.inactive;
}

/// Model representing a user's subscription.
class Subscription extends Equatable {
  const Subscription({
    required this.id,
    required this.planName,
    required this.status,
    required this.currency,
    required this.amount,
    required this.autoRenewEnabled,
    this.subscriptionPlanId,
    this.startDate,
    this.endDate,
    this.nextBillingDate,
    this.cancellationDate,
  });

  final String id;
  final String planName;
  final SubscriptionStatus status;
  final String currency;
  final double amount;
  final bool autoRenewEnabled;
  final String? subscriptionPlanId;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? nextBillingDate;
  final DateTime? cancellationDate;

  factory Subscription.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        json['attributes'] as Map<String, dynamic>? ?? json;

    DateTime? parseDate(dynamic dateStr) {
      if (dateStr == null) return null;
      try {
        return DateTime.parse(dateStr.toString());
      } catch (_) {
        return null;
      }
    }

    DateTime? parseCancellationDate() {
      return parseDate(data['cancellation_date']) ??
          parseDate(data['cancellationDate']) ??
          parseDate(data['cancelledAt']) ??
          parseDate(data['canceledAt']) ??
          parseDate(data['cancel_at']) ??
          parseDate(data['canceled_at']);
    }

    return Subscription(
      id: (json['id'] ?? data['id'] ?? '').toString(),
      planName: (data['plan_name'] ?? data['subscription_plan_id'] ?? 'plan')
          .toString(),
      subscriptionPlanId: data['subscription_plan_id']?.toString(),
      status: SubscriptionStatus.fromString(data['status']?.toString()),
      currency: (data['currency'] ?? 'SAR').toString(),
      amount:
          double.tryParse(
            (data['current_price'] ?? data['price'] ?? 0).toString(),
          ) ??
          0.0,
      startDate: parseDate(data['start_date'] ?? data['startDate']),
      endDate: parseDate(data['end_date'] ?? data['endDate']),
      nextBillingDate: parseDate(
        data['next_billing_date'] ?? data['nextBillingDate'],
      ),
      cancellationDate: parseCancellationDate(),
      autoRenewEnabled:
          (data['auto_renew'] ?? data['autoRenew'] ?? false) == true ||
          data['auto_renew'] == 1,
    );
  }

  factory Subscription.dummy() {
    return Subscription(
      id: 'dummy_id',
      planName: 'Premium Plan',
      status: SubscriptionStatus.active,
      currency: 'SAR',
      amount: 99.99,
      autoRenewEnabled: true,
      subscriptionPlanId: '1',
      // Start date: 1 Jan 2024
      startDate: DateTime(2025, 1, 1),
      // End date: 1 Feb 2024
      endDate: DateTime(2025, 2, 1),
      nextBillingDate: DateTime(2025, 2, 1),
    );
  }

  bool get canRefund => (status.isActive || status.isPending) && amount > 0;

  /// Converts this [Subscription] into a [SubscriptionRecord] instance.
  SubscriptionRecord toRecord() {
    final DateTime now = DateTime.now();
    final DateTime start = startDate ?? now;
    final DateTime end = endDate ?? now;
    return SubscriptionRecord(
      id: id,
      startDate: start,
      endDate: end,
      isActive: status.isActive,
      subscriptionType: planName,
      duration: end.difference(start).inDays,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    planName,
    subscriptionPlanId,
    status,
    currency,
    amount,
    startDate,
    endDate,
    nextBillingDate,
    cancellationDate,
    autoRenewEnabled,
  ];
}
