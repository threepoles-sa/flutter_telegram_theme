// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../incentive.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Incentive _$IncentiveFromJson(Map<String, dynamic> json) {
  return _Incentive.fromJson(json);
}

/// @nodoc
mixin _$Incentive {
  String get specialistId => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  DateTime get createdTime => throw _privateConstructorUsedError;
  DateTime get exchangeDate => throw _privateConstructorUsedError;
  bool get isIncentive => throw _privateConstructorUsedError;
  String? get id => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  DateTime? get cancelledDate => throw _privateConstructorUsedError;
  bool get isCancelled => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $IncentiveCopyWith<Incentive> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IncentiveCopyWith<$Res> {
  factory $IncentiveCopyWith(Incentive value, $Res Function(Incentive) then) =
      _$IncentiveCopyWithImpl<$Res, Incentive>;
  @useResult
  $Res call(
      {String specialistId,
      double amount,
      DateTime createdTime,
      DateTime exchangeDate,
      bool isIncentive,
      String? id,
      String? note,
      DateTime? cancelledDate,
      bool isCancelled});
}

/// @nodoc
class _$IncentiveCopyWithImpl<$Res, $Val extends Incentive>
    implements $IncentiveCopyWith<$Res> {
  _$IncentiveCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? specialistId = null,
    Object? amount = null,
    Object? createdTime = null,
    Object? exchangeDate = null,
    Object? isIncentive = null,
    Object? id = freezed,
    Object? note = freezed,
    Object? cancelledDate = freezed,
    Object? isCancelled = null,
  }) {
    return _then(_value.copyWith(
      specialistId: null == specialistId
          ? _value.specialistId
          : specialistId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      createdTime: null == createdTime
          ? _value.createdTime
          : createdTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      exchangeDate: null == exchangeDate
          ? _value.exchangeDate
          : exchangeDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isIncentive: null == isIncentive
          ? _value.isIncentive
          : isIncentive // ignore: cast_nullable_to_non_nullable
              as bool,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      cancelledDate: freezed == cancelledDate
          ? _value.cancelledDate
          : cancelledDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isCancelled: null == isCancelled
          ? _value.isCancelled
          : isCancelled // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$IncentiveImplCopyWith<$Res>
    implements $IncentiveCopyWith<$Res> {
  factory _$$IncentiveImplCopyWith(
          _$IncentiveImpl value, $Res Function(_$IncentiveImpl) then) =
      __$$IncentiveImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String specialistId,
      double amount,
      DateTime createdTime,
      DateTime exchangeDate,
      bool isIncentive,
      String? id,
      String? note,
      DateTime? cancelledDate,
      bool isCancelled});
}

/// @nodoc
class __$$IncentiveImplCopyWithImpl<$Res>
    extends _$IncentiveCopyWithImpl<$Res, _$IncentiveImpl>
    implements _$$IncentiveImplCopyWith<$Res> {
  __$$IncentiveImplCopyWithImpl(
      _$IncentiveImpl _value, $Res Function(_$IncentiveImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? specialistId = null,
    Object? amount = null,
    Object? createdTime = null,
    Object? exchangeDate = null,
    Object? isIncentive = null,
    Object? id = freezed,
    Object? note = freezed,
    Object? cancelledDate = freezed,
    Object? isCancelled = null,
  }) {
    return _then(_$IncentiveImpl(
      specialistId: null == specialistId
          ? _value.specialistId
          : specialistId // ignore: cast_nullable_to_non_nullable
              as String,
      amount: null == amount
          ? _value.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as double,
      createdTime: null == createdTime
          ? _value.createdTime
          : createdTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      exchangeDate: null == exchangeDate
          ? _value.exchangeDate
          : exchangeDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isIncentive: null == isIncentive
          ? _value.isIncentive
          : isIncentive // ignore: cast_nullable_to_non_nullable
              as bool,
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      cancelledDate: freezed == cancelledDate
          ? _value.cancelledDate
          : cancelledDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isCancelled: null == isCancelled
          ? _value.isCancelled
          : isCancelled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$IncentiveImpl extends _Incentive {
  const _$IncentiveImpl(
      {required this.specialistId,
      required this.amount,
      required this.createdTime,
      required this.exchangeDate,
      required this.isIncentive,
      this.id,
      this.note,
      this.cancelledDate,
      this.isCancelled = false})
      : super._();

  factory _$IncentiveImpl.fromJson(Map<String, dynamic> json) =>
      _$$IncentiveImplFromJson(json);

  @override
  final String specialistId;
  @override
  final double amount;
  @override
  final DateTime createdTime;
  @override
  final DateTime exchangeDate;
  @override
  final bool isIncentive;
  @override
  final String? id;
  @override
  final String? note;
  @override
  final DateTime? cancelledDate;
  @override
  @JsonKey()
  final bool isCancelled;

  @override
  String toString() {
    return 'Incentive(specialistId: $specialistId, amount: $amount, createdTime: $createdTime, exchangeDate: $exchangeDate, isIncentive: $isIncentive, id: $id, note: $note, cancelledDate: $cancelledDate, isCancelled: $isCancelled)';
  }

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$IncentiveImplCopyWith<_$IncentiveImpl> get copyWith =>
      __$$IncentiveImplCopyWithImpl<_$IncentiveImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IncentiveImplToJson(
      this,
    );
  }
}

abstract class _Incentive extends Incentive {
  const factory _Incentive(
      {required final String specialistId,
      required final double amount,
      required final DateTime createdTime,
      required final DateTime exchangeDate,
      required final bool isIncentive,
      final String? id,
      final String? note,
      final DateTime? cancelledDate,
      final bool isCancelled}) = _$IncentiveImpl;
  const _Incentive._() : super._();

  factory _Incentive.fromJson(Map<String, dynamic> json) =
      _$IncentiveImpl.fromJson;

  @override
  String get specialistId;
  @override
  double get amount;
  @override
  DateTime get createdTime;
  @override
  DateTime get exchangeDate;
  @override
  bool get isIncentive;
  @override
  String? get id;
  @override
  String? get note;
  @override
  DateTime? get cancelledDate;
  @override
  bool get isCancelled;
  @override
  @JsonKey(ignore: true)
  _$$IncentiveImplCopyWith<_$IncentiveImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
