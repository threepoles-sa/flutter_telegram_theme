import 'package:equatable/equatable.dart';

/// Dashboard financial summary statistics
class FinancialSummary extends Equatable {
  final int? todayAppointments;
  final double? todaySale;
  final double? monthlyIncome;
  final double? netIncome;
  final int? todayTotalClients;
  final int? monthlyTotalClients;
  final int? todayCancelledAppointments;
  final int? monthlyCancelledAppointments;
  final int? todayTotalAppointments;
  final int? monthlyTotalAppointments;
  final double? todayPendingAmount;
  final double? monthlyPendingAmount;

  const FinancialSummary({
    this.todayAppointments,
    this.todaySale,
    this.monthlyIncome,
    this.netIncome,
    this.todayTotalClients,
    this.monthlyTotalClients,
    this.todayCancelledAppointments,
    this.monthlyCancelledAppointments,
    this.todayTotalAppointments,
    this.monthlyTotalAppointments,
    this.todayPendingAmount,
    this.monthlyPendingAmount,
  });

  factory FinancialSummary.fromJson(
    Map<String, dynamic> json,
  ) => FinancialSummary(
    todayAppointments: json['today_appointments'] as int?,
    todaySale: (json['today_sale'] as num?)?.toDouble(),
    monthlyIncome: (json['monthly_income'] as num?)?.toDouble(),
    netIncome: (json['net_income'] as num?)?.toDouble(),
    todayTotalClients: json['today_total_clients'] as int?,
    monthlyTotalClients: json['monthly_total_clients'] as int?,
    todayCancelledAppointments: json['today_cancelled_appointments'] as int?,
    monthlyCancelledAppointments:
        json['monthly_cancelled_appointments'] as int?,
    todayTotalAppointments: json['today_total_appointments'] as int?,
    monthlyTotalAppointments: json['monthly_total_appointments'] as int?,
    todayPendingAmount: (json['today_pending_amount'] as num?)?.toDouble(),
    monthlyPendingAmount: (json['monthly_pending_amount'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'today_appointments': todayAppointments,
    'today_sale': todaySale,
    'monthly_income': monthlyIncome,
    'net_income': netIncome,
    'today_total_clients': todayTotalClients,
    'monthly_total_clients': monthlyTotalClients,
    'today_cancelled_appointments': todayCancelledAppointments,
    'monthly_cancelled_appointments': monthlyCancelledAppointments,
    'today_total_appointments': todayTotalAppointments,
    'monthly_total_appointments': monthlyTotalAppointments,
    'today_pending_amount': todayPendingAmount,
    'monthly_pending_amount': monthlyPendingAmount,
  };

  @override
  List<Object?> get props => <Object?>[
    todayAppointments,
    todaySale,
    monthlyIncome,
    netIncome,
    todayTotalClients,
    monthlyTotalClients,
    todayCancelledAppointments,
    monthlyCancelledAppointments,
    todayTotalAppointments,
    monthlyTotalAppointments,
    todayPendingAmount,
    monthlyPendingAmount,
  ];
}
