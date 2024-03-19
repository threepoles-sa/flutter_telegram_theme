import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/subscription_record.freezed.dart';

part 'subscription_record.g.dart';

@freezed
class SubscriptionRecord with _$SubscriptionRecord {
  const factory SubscriptionRecord({
    required String id,
    required String subscriptionId,
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    required bool isActive,
  }) = _SubscriptionRecord;

  factory SubscriptionRecord.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionRecordFromJson(json);
}
