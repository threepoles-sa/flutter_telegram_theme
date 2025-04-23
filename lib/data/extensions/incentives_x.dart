import 'package:sharik_app_core/data/models/incentive.dart';

extension IncentivesX on List<Incentive> {
  List<Incentive> get incentives =>
      where((Incentive incentive) => incentive.isIncentive).toList();

  List<Incentive> get deductions =>
      where((Incentive incentive) => !incentive.isIncentive).toList();

  /// Filter [Incentive] by [startDate] and [endDate].
  List<Incentive> filterByDate(DateTime? startDate, DateTime? endDate) {
    if (startDate == null || endDate == null) {
      return this;
    }
    return where((Incentive incentive) {
      final DateTime incentiveDate = incentive.createdTime;
      return incentiveDate.isAfter(startDate) &&
          incentiveDate.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }
}
