// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'financial_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FinancialReportImpl _$$FinancialReportImplFromJson(
        Map<String, dynamic> json) =>
    _$FinancialReportImpl(
      totalPurchases: (json['totalPurchases'] as num?)?.toDouble() ?? 0,
      totalIncome: (json['totalIncome'] as num?)?.toDouble() ?? 0,
      totalDiscounts: (json['totalDiscounts'] as num?)?.toDouble() ?? 0,
      totalSalaries: (json['totalSalaries'] as num?)?.toDouble() ?? 0,
      totalPercentagesOfIncome:
          (json['totalPercentagesOfIncome'] as num?)?.toDouble() ?? 0,
      netIncome: (json['netIncome'] as num?)?.toDouble() ?? 0,
      totalIncentives: (json['totalIncentives'] as num?)?.toDouble() ?? 0,
      totalDeductions: (json['totalDeductions'] as num?)?.toDouble() ?? 0,
      totalReservations: (json['totalReservations'] as num?)?.toInt() ?? 0,
      totalServices: (json['totalServices'] as num?)?.toInt() ?? 0,
      higherMonths: (json['higherMonths'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const <int>[0],
      purchasesMap: (json['purchasesMap'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(int.parse(k), (e as num).toDouble()),
          ) ??
          const <int, double>{},
      incomeMap: (json['incomeMap'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(int.parse(k), (e as num).toDouble()),
          ) ??
          const <int, double>{},
    );

Map<String, dynamic> _$$FinancialReportImplToJson(
        _$FinancialReportImpl instance) =>
    <String, dynamic>{
      'totalPurchases': instance.totalPurchases,
      'totalIncome': instance.totalIncome,
      'totalDiscounts': instance.totalDiscounts,
      'totalSalaries': instance.totalSalaries,
      'totalPercentagesOfIncome': instance.totalPercentagesOfIncome,
      'netIncome': instance.netIncome,
      'totalIncentives': instance.totalIncentives,
      'totalDeductions': instance.totalDeductions,
      'totalReservations': instance.totalReservations,
      'totalServices': instance.totalServices,
      'higherMonths': instance.higherMonths,
      'purchasesMap':
          instance.purchasesMap.map((k, e) => MapEntry(k.toString(), e)),
      'incomeMap': instance.incomeMap.map((k, e) => MapEntry(k.toString(), e)),
    };
