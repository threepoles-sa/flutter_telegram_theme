import 'package:equatable/equatable.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';

class UsersSalonOrdersTotalsResult extends Equatable {
  final Map<DateTime, List<FinancialReport>> userReportsByDay;
  final Map<DateTime, double> salonIncomeByDay;

  const UsersSalonOrdersTotalsResult({
    required this.userReportsByDay,
    required this.salonIncomeByDay,
  });

  bool get hasData =>
      userReportsByDay.isNotEmpty || salonIncomeByDay.isNotEmpty;

  @override
  List<Object?> get props => <Object?>[userReportsByDay, salonIncomeByDay];
}
