// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../subscription_discount.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SubscriptionDiscount _$SubscriptionDiscountFromJson(Map<String, dynamic> json) {
  return _SubscriptionDiscount.fromJson(json);
}

/// @nodoc
mixin _$SubscriptionDiscount {
  String get discountCode => throw _privateConstructorUsedError;
  String get type =>
      throw _privateConstructorUsedError; // The type of discount can be a free period or a discount of the subscription cost
  int? get freeDays =>
      throw _privateConstructorUsedError; // If the type of discount equals to free period, this attribute will represent the days of this period.
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;

  /// Serializes this SubscriptionDiscount to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SubscriptionDiscount
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SubscriptionDiscountCopyWith<SubscriptionDiscount> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SubscriptionDiscountCopyWith<$Res> {
  factory $SubscriptionDiscountCopyWith(SubscriptionDiscount value,
          $Res Function(SubscriptionDiscount) then) =
      _$SubscriptionDiscountCopyWithImpl<$Res, SubscriptionDiscount>;
  @useResult
  $Res call(
      {String discountCode,
      String type,
      int? freeDays,
      DateTime createdAt,
      DateTime startDate,
      DateTime endDate});
}

/// @nodoc
class _$SubscriptionDiscountCopyWithImpl<$Res,
        $Val extends SubscriptionDiscount>
    implements $SubscriptionDiscountCopyWith<$Res> {
  _$SubscriptionDiscountCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SubscriptionDiscount
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? discountCode = null,
    Object? type = null,
    Object? freeDays = freezed,
    Object? createdAt = null,
    Object? startDate = null,
    Object? endDate = null,
  }) {
    return _then(_value.copyWith(
      discountCode: null == discountCode
          ? _value.discountCode
          : discountCode // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      freeDays: freezed == freeDays
          ? _value.freeDays
          : freeDays // ignore: cast_nullable_to_non_nullable
              as int?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SubscriptionDiscountImplCopyWith<$Res>
    implements $SubscriptionDiscountCopyWith<$Res> {
  factory _$$SubscriptionDiscountImplCopyWith(_$SubscriptionDiscountImpl value,
          $Res Function(_$SubscriptionDiscountImpl) then) =
      __$$SubscriptionDiscountImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String discountCode,
      String type,
      int? freeDays,
      DateTime createdAt,
      DateTime startDate,
      DateTime endDate});
}

/// @nodoc
class __$$SubscriptionDiscountImplCopyWithImpl<$Res>
    extends _$SubscriptionDiscountCopyWithImpl<$Res, _$SubscriptionDiscountImpl>
    implements _$$SubscriptionDiscountImplCopyWith<$Res> {
  __$$SubscriptionDiscountImplCopyWithImpl(_$SubscriptionDiscountImpl _value,
      $Res Function(_$SubscriptionDiscountImpl) _then)
      : super(_value, _then);

  /// Create a copy of SubscriptionDiscount
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? discountCode = null,
    Object? type = null,
    Object? freeDays = freezed,
    Object? createdAt = null,
    Object? startDate = null,
    Object? endDate = null,
  }) {
    return _then(_$SubscriptionDiscountImpl(
      discountCode: null == discountCode
          ? _value.discountCode
          : discountCode // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      freeDays: freezed == freeDays
          ? _value.freeDays
          : freeDays // ignore: cast_nullable_to_non_nullable
              as int?,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SubscriptionDiscountImpl extends _SubscriptionDiscount {
  const _$SubscriptionDiscountImpl(
      {required this.discountCode,
      required this.type,
      required this.freeDays,
      required this.createdAt,
      required this.startDate,
      required this.endDate})
      : super._();

  factory _$SubscriptionDiscountImpl.fromJson(Map<String, dynamic> json) =>
      _$$SubscriptionDiscountImplFromJson(json);

  @override
  final String discountCode;
  @override
  final String type;
// The type of discount can be a free period or a discount of the subscription cost
  @override
  final int? freeDays;
// If the type of discount equals to free period, this attribute will represent the days of this period.
  @override
  final DateTime createdAt;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;

  @override
  String toString() {
    return 'SubscriptionDiscount(discountCode: $discountCode, type: $type, freeDays: $freeDays, createdAt: $createdAt, startDate: $startDate, endDate: $endDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SubscriptionDiscountImpl &&
            (identical(other.discountCode, discountCode) ||
                other.discountCode == discountCode) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.freeDays, freeDays) ||
                other.freeDays == freeDays) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, discountCode, type, freeDays, createdAt, startDate, endDate);

  /// Create a copy of SubscriptionDiscount
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SubscriptionDiscountImplCopyWith<_$SubscriptionDiscountImpl>
      get copyWith =>
          __$$SubscriptionDiscountImplCopyWithImpl<_$SubscriptionDiscountImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SubscriptionDiscountImplToJson(
      this,
    );
  }
}

abstract class _SubscriptionDiscount extends SubscriptionDiscount {
  const factory _SubscriptionDiscount(
      {required final String discountCode,
      required final String type,
      required final int? freeDays,
      required final DateTime createdAt,
      required final DateTime startDate,
      required final DateTime endDate}) = _$SubscriptionDiscountImpl;
  const _SubscriptionDiscount._() : super._();

  factory _SubscriptionDiscount.fromJson(Map<String, dynamic> json) =
      _$SubscriptionDiscountImpl.fromJson;

  @override
  String get discountCode;
  @override
  String
      get type; // The type of discount can be a free period or a discount of the subscription cost
  @override
  int?
      get freeDays; // If the type of discount equals to free period, this attribute will represent the days of this period.
  @override
  DateTime get createdAt;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;

  /// Create a copy of SubscriptionDiscount
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SubscriptionDiscountImplCopyWith<_$SubscriptionDiscountImpl>
      get copyWith => throw _privateConstructorUsedError;
}
