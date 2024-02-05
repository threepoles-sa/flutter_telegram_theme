import 'package:salon_template/data/models/incentive.dart';

extension IncentivesX on List<Incentive> {
  List<Incentive> get incentives =>
      where((Incentive incentive) => incentive.isIncentive).toList();

  List<Incentive> get deductions =>
      where((Incentive incentive) => !incentive.isIncentive).toList();
}
