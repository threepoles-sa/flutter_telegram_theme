import 'package:equatable/equatable.dart';

class SiteStatistics extends Equatable {
  final int? reservationsCount;
  final int? visitorsCount;
  final double? totalAmount;

  const SiteStatistics({
    this.reservationsCount,
    this.visitorsCount,
    this.totalAmount,
  });

  factory SiteStatistics.fromResponseJson(Map<String, dynamic> json) =>
      SiteStatistics(
        reservationsCount: _pickInt(json, <String>['orders_count']),
        visitorsCount: _pickInt(json, <String>['customer_app_visits']),
        totalAmount: _pickDouble(json, <String>['orders_total_amount']),
      );

  factory SiteStatistics.fromFinancialSummaryJson(Map<String, dynamic> json) =>
      SiteStatistics(
        reservationsCount: _pickInt(json, <String>[
          'monthly_total_appointments',
          'today_total_appointments',
          'today_appointments',
        ]),
        visitorsCount: _pickInt(json, <String>[
          'monthly_total_clients',
          'today_total_clients',
        ]),
        totalAmount: _pickDouble(json, <String>[
          'monthly_income',
          'today_sale',
        ]),
      );

  static int? _pickInt(Map<String, dynamic> json, List<String> keys) {
    for (final String k in keys) {
      if (json.containsKey(k)) {
        final dynamic v = json[k];
        if (v is int) return v;
        if (v is num) return v.toInt();
        if (v is String) return int.tryParse(v);
      }
    }
    return null;
  }

  static double? _pickDouble(Map<String, dynamic> json, List<String> keys) {
    for (final String k in keys) {
      if (json.containsKey(k)) {
        final dynamic v = json[k];
        if (v is double) return v;
        if (v is int) return v.toDouble();
        if (v is num) return v.toDouble();
        if (v is String) return double.tryParse(v);
      }
    }
    return null;
  }

  bool get hasData =>
      reservationsCount != null || visitorsCount != null || totalAmount != null;

  @override
  List<Object?> get props => <Object?>[
    reservationsCount,
    visitorsCount,
    totalAmount,
  ];
}
