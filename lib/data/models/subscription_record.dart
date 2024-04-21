import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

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
        startDate:
            DateTimeUtils.fromServerDateTimeFormat(response['start_date']),
        endDate:
            DateTimeUtils.fromServerDateTimeFormat(response['end_date']),
        isActive: (response['status'] ?? 'active') == 'active',
        subscriptionType: response['subscription_type'],
        duration: response['subscription_duration'],
      );
}
