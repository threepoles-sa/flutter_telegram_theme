// Create incentive model with unfreezed

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

part 'freezed/incentive.freezed.dart';

part 'incentive.g.dart';

@unfreezed
class Incentive with _$Incentive {
  const factory Incentive({
    required final String specialistId,
    required final double amount,
    required final DateTime createdTime,
    required final DateTime exchangeDate,
    required final bool isIncentive,
    final String? id,
    final String? note,
    final DateTime? deletedAt,
  }) = _Incentive;

  const Incentive._();

  bool get isCancelled => deletedAt != null;

  factory Incentive.fromJson(Map<String, Object?> json) =>
      _$IncentiveFromJson(json);

  factory Incentive.fromResponse(Map<String, dynamic> json) {
    final Map<String, dynamic> incentiveAttributes = json['attributes'];
    final bool isIncentive = incentiveAttributes['bouns_amount'] != null;

    final double amount = double.tryParse(
          (incentiveAttributes['bouns_amount'] ??
                  incentiveAttributes['discount_amount'])
              .toString(),
        ) ??
        0;
    final DateTime exchangeDate = DateTime.parse(
      incentiveAttributes['bouns_date'] ?? incentiveAttributes['discount_date'],
    );
    final String? reason = incentiveAttributes['bouns_reason'] ??
        incentiveAttributes['discount_reason'];

    return Incentive(
      id: json['id'],
      specialistId: incentiveAttributes['user_id'].toString(),
      isIncentive: isIncentive,
      amount: amount,
      note: reason,
      createdTime: DateTimeUtils.fromServerDateTimeFormat(
        incentiveAttributes['createdAt'] ?? '',
      ),
      exchangeDate: exchangeDate,
      deletedAt: incentiveAttributes['deleted_at'] != null
          ? DateTimeUtils.fromServerDateTimeFormat(
              incentiveAttributes['deleted_at'],
            )
          : null,
    );
  }
}
