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
    final String? id,
    final String? note,
    final DateTime? cancelledDate,
    @Default(false) final bool isCancelled,
  }) = _Incentive;
  const Incentive._();

  bool get isIncentive => amount > 0;

  bool get isDeduction => amount < 0;

  factory Incentive.fromJson(Map<String, Object?> json) =>
      _$IncentiveFromJson(json);
}
