import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/financial_report.freezed.dart';

part 'financial_report.g.dart';

@unfreezed
class FinancialReport with _$FinancialReport {
  const factory FinancialReport({
    @Default(0) final double totalPurchases,
    @Default(0) final double totalIncome,
    @Default(0) final double totalDiscounts,
    @Default(0) final double totalSalaries,
    @Default(0) final double totalPercentagesOfIncome,
    @Default(0) final double netIncome,
    @Default(0) final double totalIncentives,
    @Default(0) final double totalDeductions,
    @Default(0) final int totalReservations,
    @Default(0) final int totalServices,
    @Default(<int>[0]) final List<int> higherMonths,

    /// Purchases map
    /// Key: Month
    /// Value: Total
    /// Example: {1: 100, 2: 200, 3: 300}
    /// This means that in January the total purchases were 100, in February 200 and in March 300
    @Default(<int, double>{}) final Map<int, double> purchasesMap,

    /// Income map
    /// Key: Month
    /// Value: Total
    @Default(<int, double>{}) final Map<int, double> incomeMap,
  }) = _FinancialReport;

  factory FinancialReport.fromJson(Map<String, dynamic> json) =>
      _$FinancialReportFromJson(json);
}
