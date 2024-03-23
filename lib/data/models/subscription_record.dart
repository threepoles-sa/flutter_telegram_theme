import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/subscription_record.freezed.dart';

part 'subscription_record.g.dart';

@freezed
class SubscriptionRecord with _$SubscriptionRecord {
  const factory SubscriptionRecord({
    required String id,
    required DateTime startDate,
    required DateTime endDate,
    required bool isActive,
    @Default('') String subscriptionType,
    @Default(0) int duration,
  }) = _SubscriptionRecord;

  const SubscriptionRecord._();

  factory SubscriptionRecord.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionRecordFromJson(json);

  bool get isExpired => endDate.isBefore(DateTime.now());

  factory SubscriptionRecord.fromResponse(Map<String, dynamic> response) =>
      SubscriptionRecord(
        id: response['id'].toString(),
        startDate: DateTime.tryParse(response['start_date']) ?? DateTime.now(),
        endDate: DateTime.tryParse(response['end_date']) ?? DateTime.now(),
        isActive: (response['status'] ?? 'active') == 'active',
        subscriptionType: response['subscription_type'],
        duration: response['subscription_duration'],
      );
}
