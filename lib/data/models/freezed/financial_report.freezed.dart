// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../financial_report.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

FinancialReport _$FinancialReportFromJson(Map<String, dynamic> json) {
  return _FinancialReport.fromJson(json);
}

/// @nodoc
mixin _$FinancialReport {
  double get totalPurchases => throw _privateConstructorUsedError;
  double get totalIncome => throw _privateConstructorUsedError;
  double get totalDiscounts => throw _privateConstructorUsedError;
  double get totalSalaries => throw _privateConstructorUsedError;
  double get totalPercentagesOfIncome => throw _privateConstructorUsedError;
  double get netIncome => throw _privateConstructorUsedError;
  double get totalIncentives => throw _privateConstructorUsedError;
  double get totalDeductions => throw _privateConstructorUsedError;
  int get totalReservations => throw _privateConstructorUsedError;
  int get totalServices => throw _privateConstructorUsedError;
  List<int> get higherMonths => throw _privateConstructorUsedError;

  /// Purchases map
  /// Key: Month
  /// Value: Total
  /// Example: {1: 100, 2: 200, 3: 300}
  /// This means that in January the total purchases were 100, in February 200 and in March 300
  Map<int, double> get purchasesMap => throw _privateConstructorUsedError;

  /// Income map
  /// Key: Month
  /// Value: Total
  Map<int, double> get incomeMap => throw _privateConstructorUsedError;

  /// Serializes this FinancialReport to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FinancialReport
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FinancialReportCopyWith<FinancialReport> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FinancialReportCopyWith<$Res> {
  factory $FinancialReportCopyWith(
          FinancialReport value, $Res Function(FinancialReport) then) =
      _$FinancialReportCopyWithImpl<$Res, FinancialReport>;
  @useResult
  $Res call(
      {double totalPurchases,
      double totalIncome,
      double totalDiscounts,
      double totalSalaries,
      double totalPercentagesOfIncome,
      double netIncome,
      double totalIncentives,
      double totalDeductions,
      int totalReservations,
      int totalServices,
      List<int> higherMonths,
      Map<int, double> purchasesMap,
      Map<int, double> incomeMap});
}

/// @nodoc
class _$FinancialReportCopyWithImpl<$Res, $Val extends FinancialReport>
    implements $FinancialReportCopyWith<$Res> {
  _$FinancialReportCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FinancialReport
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalPurchases = null,
    Object? totalIncome = null,
    Object? totalDiscounts = null,
    Object? totalSalaries = null,
    Object? totalPercentagesOfIncome = null,
    Object? netIncome = null,
    Object? totalIncentives = null,
    Object? totalDeductions = null,
    Object? totalReservations = null,
    Object? totalServices = null,
    Object? higherMonths = null,
    Object? purchasesMap = null,
    Object? incomeMap = null,
  }) {
    return _then(_value.copyWith(
      totalPurchases: null == totalPurchases
          ? _value.totalPurchases
          : totalPurchases // ignore: cast_nullable_to_non_nullable
              as double,
      totalIncome: null == totalIncome
          ? _value.totalIncome
          : totalIncome // ignore: cast_nullable_to_non_nullable
              as double,
      totalDiscounts: null == totalDiscounts
          ? _value.totalDiscounts
          : totalDiscounts // ignore: cast_nullable_to_non_nullable
              as double,
      totalSalaries: null == totalSalaries
          ? _value.totalSalaries
          : totalSalaries // ignore: cast_nullable_to_non_nullable
              as double,
      totalPercentagesOfIncome: null == totalPercentagesOfIncome
          ? _value.totalPercentagesOfIncome
          : totalPercentagesOfIncome // ignore: cast_nullable_to_non_nullable
              as double,
      netIncome: null == netIncome
          ? _value.netIncome
          : netIncome // ignore: cast_nullable_to_non_nullable
              as double,
      totalIncentives: null == totalIncentives
          ? _value.totalIncentives
          : totalIncentives // ignore: cast_nullable_to_non_nullable
              as double,
      totalDeductions: null == totalDeductions
          ? _value.totalDeductions
          : totalDeductions // ignore: cast_nullable_to_non_nullable
              as double,
      totalReservations: null == totalReservations
          ? _value.totalReservations
          : totalReservations // ignore: cast_nullable_to_non_nullable
              as int,
      totalServices: null == totalServices
          ? _value.totalServices
          : totalServices // ignore: cast_nullable_to_non_nullable
              as int,
      higherMonths: null == higherMonths
          ? _value.higherMonths
          : higherMonths // ignore: cast_nullable_to_non_nullable
              as List<int>,
      purchasesMap: null == purchasesMap
          ? _value.purchasesMap
          : purchasesMap // ignore: cast_nullable_to_non_nullable
              as Map<int, double>,
      incomeMap: null == incomeMap
          ? _value.incomeMap
          : incomeMap // ignore: cast_nullable_to_non_nullable
              as Map<int, double>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$FinancialReportImplCopyWith<$Res>
    implements $FinancialReportCopyWith<$Res> {
  factory _$$FinancialReportImplCopyWith(_$FinancialReportImpl value,
          $Res Function(_$FinancialReportImpl) then) =
      __$$FinancialReportImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double totalPurchases,
      double totalIncome,
      double totalDiscounts,
      double totalSalaries,
      double totalPercentagesOfIncome,
      double netIncome,
      double totalIncentives,
      double totalDeductions,
      int totalReservations,
      int totalServices,
      List<int> higherMonths,
      Map<int, double> purchasesMap,
      Map<int, double> incomeMap});
}

/// @nodoc
class __$$FinancialReportImplCopyWithImpl<$Res>
    extends _$FinancialReportCopyWithImpl<$Res, _$FinancialReportImpl>
    implements _$$FinancialReportImplCopyWith<$Res> {
  __$$FinancialReportImplCopyWithImpl(
      _$FinancialReportImpl _value, $Res Function(_$FinancialReportImpl) _then)
      : super(_value, _then);

  /// Create a copy of FinancialReport
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalPurchases = null,
    Object? totalIncome = null,
    Object? totalDiscounts = null,
    Object? totalSalaries = null,
    Object? totalPercentagesOfIncome = null,
    Object? netIncome = null,
    Object? totalIncentives = null,
    Object? totalDeductions = null,
    Object? totalReservations = null,
    Object? totalServices = null,
    Object? higherMonths = null,
    Object? purchasesMap = null,
    Object? incomeMap = null,
  }) {
    return _then(_$FinancialReportImpl(
      totalPurchases: null == totalPurchases
          ? _value.totalPurchases
          : totalPurchases // ignore: cast_nullable_to_non_nullable
              as double,
      totalIncome: null == totalIncome
          ? _value.totalIncome
          : totalIncome // ignore: cast_nullable_to_non_nullable
              as double,
      totalDiscounts: null == totalDiscounts
          ? _value.totalDiscounts
          : totalDiscounts // ignore: cast_nullable_to_non_nullable
              as double,
      totalSalaries: null == totalSalaries
          ? _value.totalSalaries
          : totalSalaries // ignore: cast_nullable_to_non_nullable
              as double,
      totalPercentagesOfIncome: null == totalPercentagesOfIncome
          ? _value.totalPercentagesOfIncome
          : totalPercentagesOfIncome // ignore: cast_nullable_to_non_nullable
              as double,
      netIncome: null == netIncome
          ? _value.netIncome
          : netIncome // ignore: cast_nullable_to_non_nullable
              as double,
      totalIncentives: null == totalIncentives
          ? _value.totalIncentives
          : totalIncentives // ignore: cast_nullable_to_non_nullable
              as double,
      totalDeductions: null == totalDeductions
          ? _value.totalDeductions
          : totalDeductions // ignore: cast_nullable_to_non_nullable
              as double,
      totalReservations: null == totalReservations
          ? _value.totalReservations
          : totalReservations // ignore: cast_nullable_to_non_nullable
              as int,
      totalServices: null == totalServices
          ? _value.totalServices
          : totalServices // ignore: cast_nullable_to_non_nullable
              as int,
      higherMonths: null == higherMonths
          ? _value.higherMonths
          : higherMonths // ignore: cast_nullable_to_non_nullable
              as List<int>,
      purchasesMap: null == purchasesMap
          ? _value.purchasesMap
          : purchasesMap // ignore: cast_nullable_to_non_nullable
              as Map<int, double>,
      incomeMap: null == incomeMap
          ? _value.incomeMap
          : incomeMap // ignore: cast_nullable_to_non_nullable
              as Map<int, double>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$FinancialReportImpl implements _FinancialReport {
  const _$FinancialReportImpl(
      {this.totalPurchases = 0,
      this.totalIncome = 0,
      this.totalDiscounts = 0,
      this.totalSalaries = 0,
      this.totalPercentagesOfIncome = 0,
      this.netIncome = 0,
      this.totalIncentives = 0,
      this.totalDeductions = 0,
      this.totalReservations = 0,
      this.totalServices = 0,
      this.higherMonths = const <int>[0],
      this.purchasesMap = const <int, double>{},
      this.incomeMap = const <int, double>{}});

  factory _$FinancialReportImpl.fromJson(Map<String, dynamic> json) =>
      _$$FinancialReportImplFromJson(json);

  @override
  @JsonKey()
  final double totalPurchases;
  @override
  @JsonKey()
  final double totalIncome;
  @override
  @JsonKey()
  final double totalDiscounts;
  @override
  @JsonKey()
  final double totalSalaries;
  @override
  @JsonKey()
  final double totalPercentagesOfIncome;
  @override
  @JsonKey()
  final double netIncome;
  @override
  @JsonKey()
  final double totalIncentives;
  @override
  @JsonKey()
  final double totalDeductions;
  @override
  @JsonKey()
  final int totalReservations;
  @override
  @JsonKey()
  final int totalServices;
  @override
  @JsonKey()
  final List<int> higherMonths;

  /// Purchases map
  /// Key: Month
  /// Value: Total
  /// Example: {1: 100, 2: 200, 3: 300}
  /// This means that in January the total purchases were 100, in February 200 and in March 300
  @override
  @JsonKey()
  final Map<int, double> purchasesMap;

  /// Income map
  /// Key: Month
  /// Value: Total
  @override
  @JsonKey()
  final Map<int, double> incomeMap;

  @override
  String toString() {
    return 'FinancialReport(totalPurchases: $totalPurchases, totalIncome: $totalIncome, totalDiscounts: $totalDiscounts, totalSalaries: $totalSalaries, totalPercentagesOfIncome: $totalPercentagesOfIncome, netIncome: $netIncome, totalIncentives: $totalIncentives, totalDeductions: $totalDeductions, totalReservations: $totalReservations, totalServices: $totalServices, higherMonths: $higherMonths, purchasesMap: $purchasesMap, incomeMap: $incomeMap)';
  }

  /// Create a copy of FinancialReport
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FinancialReportImplCopyWith<_$FinancialReportImpl> get copyWith =>
      __$$FinancialReportImplCopyWithImpl<_$FinancialReportImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FinancialReportImplToJson(
      this,
    );
  }
}

abstract class _FinancialReport implements FinancialReport {
  const factory _FinancialReport(
      {final double totalPurchases,
      final double totalIncome,
      final double totalDiscounts,
      final double totalSalaries,
      final double totalPercentagesOfIncome,
      final double netIncome,
      final double totalIncentives,
      final double totalDeductions,
      final int totalReservations,
      final int totalServices,
      final List<int> higherMonths,
      final Map<int, double> purchasesMap,
      final Map<int, double> incomeMap}) = _$FinancialReportImpl;

  factory _FinancialReport.fromJson(Map<String, dynamic> json) =
      _$FinancialReportImpl.fromJson;

  @override
  double get totalPurchases;
  @override
  double get totalIncome;
  @override
  double get totalDiscounts;
  @override
  double get totalSalaries;
  @override
  double get totalPercentagesOfIncome;
  @override
  double get netIncome;
  @override
  double get totalIncentives;
  @override
  double get totalDeductions;
  @override
  int get totalReservations;
  @override
  int get totalServices;
  @override
  List<int> get higherMonths;

  /// Purchases map
  /// Key: Month
  /// Value: Total
  /// Example: {1: 100, 2: 200, 3: 300}
  /// This means that in January the total purchases were 100, in February 200 and in March 300
  @override
  Map<int, double> get purchasesMap;

  /// Income map
  /// Key: Month
  /// Value: Total
  @override
  Map<int, double> get incomeMap;

  /// Create a copy of FinancialReport
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FinancialReportImplCopyWith<_$FinancialReportImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
