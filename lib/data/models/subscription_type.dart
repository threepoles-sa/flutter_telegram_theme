import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/subscription_type.freezed.dart';
part 'subscription_type.g.dart';

@freezed
class SubscriptionType with _$SubscriptionType {
  const factory SubscriptionType({
    required String id,

    /// The duration of the subscription in days
    required int duration,
    required bool isActive,
    required DateTime startDate,
    required DateTime endDate,
    required DateTime createdAt,
  }) = _SubscriptionType;

  factory SubscriptionType.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionTypeFromJson(json);
}
