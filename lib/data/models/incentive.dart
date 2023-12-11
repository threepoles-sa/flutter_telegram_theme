// Create incentive model with unfreezed

import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/incentive.freezed.dart';

part 'incentive.g.dart';

@unfreezed
class Incentive with _$Incentive {
  factory Incentive({
    required String salonId,
    required String specialistId,
    required double amount,
    required DateTime createdTime,
    required DateTime exchangeDate,
    String? id,
    String? note,
    DateTime? cancelledDate,
    @Default(false) bool isCancelled,
  }) = _Incentive;

  factory Incentive.fromJson(Map<String, Object?> json) =>
      _$IncentiveFromJson(json);
}
