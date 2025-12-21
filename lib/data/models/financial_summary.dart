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

  factory FinancialSummary.fromJson(Map<String, dynamic> json) =>
      FinancialSummary(
        todayAppointments: _pickInt(json, <String>[
          'today_appointments',
          'today_appointments_count',
        ]),
        todaySale: _pickDouble(json, <String>['today_sale', 'today_income']),
        monthlyIncome: _pickDouble(json, <String>[
          'monthly_income',
          'current_month_income',
        ]),
        netIncome: _pickDouble(json, <String>[
          'net_income',
          'current_month_net_income',
        ]),
        todayTotalClients: _pickInt(json, <String>[
          'today_total_clients',
          'today_distinct_customers',
        ]),
        monthlyTotalClients: _pickInt(json, <String>[
          'monthly_total_clients',
          'current_month_distinct_customers',
        ]),
        todayCancelledAppointments: _pickInt(json, <String>[
          'today_cancelled_appointments',
          'today_cancelled_appointments',
        ]),
        monthlyCancelledAppointments: _pickInt(json, <String>[
          'monthly_cancelled_appointments',
          'current_month_cancelled_appointments',
        ]),
        todayTotalAppointments: _pickInt(json, <String>[
          'today_total_appointments',
          'today_appointments_count',
        ]),
        monthlyTotalAppointments: _pickInt(json, <String>[
          'monthly_total_appointments',
          'current_month_appointments_count',
        ]),
        todayPendingAmount: _pickDouble(json, <String>[
          'today_pending_amount',
          'today_pending_income',
        ]),
        monthlyPendingAmount: _pickDouble(json, <String>[
          'monthly_pending_amount',
          'monthly_pending_income',
        ]),
      );

  static int? _pickInt(Map<String, dynamic> json, List<String> keys) {
    for (final String k in keys) {
      if (json.containsKey(k)) {
        final dynamic v = json[k];
        if (v is int) {
          return v;
        }
        if (v is String) {
          return int.tryParse(v);
        }
        if (v is num) {
          return v.toInt();
        }
      }
    }
    return null;
  }

  static double? _pickDouble(Map<String, dynamic> json, List<String> keys) {
    for (final String k in keys) {
      if (json.containsKey(k)) {
        final dynamic v = json[k];
        if (v is double) {
          return v;
        }
        if (v is int) {
          return v.toDouble();
        }
        if (v is String) {
          return double.tryParse(v);
        }
        if (v is num) {
          return v.toDouble();
        }
      }
    }
    return null;
  }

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
