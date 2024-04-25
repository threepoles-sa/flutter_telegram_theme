// Create incentive model with unfreezed

import 'package:freezed_annotation/freezed_annotation.dart';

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
    final DateTime? cancelledDate,
    @Default(false) final bool isCancelled,
  }) = _Incentive;

  const Incentive._();


  factory Incentive.fromJson(Map<String, Object?> json) =>
      _$IncentiveFromJson(json);

  factory Incentive.fromResponse(Map<String, dynamic> json) {
    final Map<String, dynamic> incentiveAttributes = json['attributes'];
    final bool isIncentive = incentiveAttributes['bouns_amount'] != null;

    final double amount = double.tryParse(
            (incentiveAttributes['bouns_amount'] ??
                    incentiveAttributes['discount_amount'])
                .toString()) ??
        0;
    final DateTime exchangeDate = DateTime.parse(
        incentiveAttributes['bouns_date'] ??
            incentiveAttributes['discount_date']);
    final String? reason = incentiveAttributes['bouns_reason'] ??
        incentiveAttributes['discount_reason'];

    return Incentive(
      id: json['id'],
      specialistId: incentiveAttributes['user_id'].toString(),
      isIncentive: isIncentive,
      amount: amount,
      note: reason,
      createdTime:
          DateTime.tryParse(incentiveAttributes['createdAt']??'') ?? DateTime.now(),
      exchangeDate: exchangeDate,
      isCancelled: incentiveAttributes['isCancelled']??false,
      cancelledDate: incentiveAttributes['cancelledDate'] != null
          ? DateTime.parse(incentiveAttributes['cancelledDate'])
          : null,
    );
  }
}
