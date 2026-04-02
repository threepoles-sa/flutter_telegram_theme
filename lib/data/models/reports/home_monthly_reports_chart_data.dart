import 'package:equatable/equatable.dart';

class HomeMonthlyReportsChartData extends Equatable {
  final Map<DateTime, double> revenueByDate;
  final Map<DateTime, double> purchasesByDate;

  const HomeMonthlyReportsChartData({
    required this.revenueByDate,
    required this.purchasesByDate,
  });

  bool get hasData => revenueByDate.isNotEmpty || purchasesByDate.isNotEmpty;

  @override
  List<Object?> get props => <Object?>[revenueByDate, purchasesByDate];
}
