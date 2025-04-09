// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../subscription_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SubscriptionRecord _$SubscriptionRecordFromJson(Map<String, dynamic> json) {
  return _SubscriptionRecord.fromJson(json);
}

/// @nodoc
mixin _$SubscriptionRecord {
  String get id => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  String get subscriptionType => throw _privateConstructorUsedError;
  int get duration => throw _privateConstructorUsedError;

  /// Serializes this SubscriptionRecord to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SubscriptionRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SubscriptionRecordCopyWith<SubscriptionRecord> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SubscriptionRecordCopyWith<$Res> {
  factory $SubscriptionRecordCopyWith(
          SubscriptionRecord value, $Res Function(SubscriptionRecord) then) =
      _$SubscriptionRecordCopyWithImpl<$Res, SubscriptionRecord>;
  @useResult
  $Res call(
      {String id,
      DateTime startDate,
      DateTime endDate,
      bool isActive,
      String subscriptionType,
      int duration});
}

/// @nodoc
class _$SubscriptionRecordCopyWithImpl<$Res, $Val extends SubscriptionRecord>
    implements $SubscriptionRecordCopyWith<$Res> {
  _$SubscriptionRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SubscriptionRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? isActive = null,
    Object? subscriptionType = null,
    Object? duration = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      subscriptionType: null == subscriptionType
          ? _value.subscriptionType
          : subscriptionType // ignore: cast_nullable_to_non_nullable
              as String,
      duration: null == duration
          ? _value.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SubscriptionRecordImplCopyWith<$Res>
    implements $SubscriptionRecordCopyWith<$Res> {
  factory _$$SubscriptionRecordImplCopyWith(_$SubscriptionRecordImpl value,
          $Res Function(_$SubscriptionRecordImpl) then) =
      __$$SubscriptionRecordImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      DateTime startDate,
      DateTime endDate,
      bool isActive,
      String subscriptionType,
      int duration});
}

/// @nodoc
class __$$SubscriptionRecordImplCopyWithImpl<$Res>
    extends _$SubscriptionRecordCopyWithImpl<$Res, _$SubscriptionRecordImpl>
    implements _$$SubscriptionRecordImplCopyWith<$Res> {
  __$$SubscriptionRecordImplCopyWithImpl(_$SubscriptionRecordImpl _value,
      $Res Function(_$SubscriptionRecordImpl) _then)
      : super(_value, _then);

  /// Create a copy of SubscriptionRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? isActive = null,
    Object? subscriptionType = null,
    Object? duration = null,
  }) {
    return _then(_$SubscriptionRecordImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      subscriptionType: null == subscriptionType
          ? _value.subscriptionType
          : subscriptionType // ignore: cast_nullable_to_non_nullable
              as String,
      duration: null == duration
          ? _value.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SubscriptionRecordImpl extends _SubscriptionRecord {
  const _$SubscriptionRecordImpl(
      {required this.id,
      required this.startDate,
      required this.endDate,
      required this.isActive,
      this.subscriptionType = '',
      this.duration = 0})
      : super._();

  factory _$SubscriptionRecordImpl.fromJson(Map<String, dynamic> json) =>
      _$$SubscriptionRecordImplFromJson(json);

  @override
  final String id;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  @override
  final bool isActive;
  @override
  @JsonKey()
  final String subscriptionType;
  @override
  @JsonKey()
  final int duration;

  @override
  String toString() {
    return 'SubscriptionRecord(id: $id, startDate: $startDate, endDate: $endDate, isActive: $isActive, subscriptionType: $subscriptionType, duration: $duration)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SubscriptionRecordImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.subscriptionType, subscriptionType) ||
                other.subscriptionType == subscriptionType) &&
            (identical(other.duration, duration) ||
                other.duration == duration));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, startDate, endDate, isActive,
      subscriptionType, duration);

  /// Create a copy of SubscriptionRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SubscriptionRecordImplCopyWith<_$SubscriptionRecordImpl> get copyWith =>
      __$$SubscriptionRecordImplCopyWithImpl<_$SubscriptionRecordImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SubscriptionRecordImplToJson(
      this,
    );
  }
}

abstract class _SubscriptionRecord extends SubscriptionRecord {
  const factory _SubscriptionRecord(
      {required final String id,
      required final DateTime startDate,
      required final DateTime endDate,
      required final bool isActive,
      final String subscriptionType,
      final int duration}) = _$SubscriptionRecordImpl;
  const _SubscriptionRecord._() : super._();

  factory _SubscriptionRecord.fromJson(Map<String, dynamic> json) =
      _$SubscriptionRecordImpl.fromJson;

  @override
  String get id;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  bool get isActive;
  @override
  String get subscriptionType;
  @override
  int get duration;

  /// Create a copy of SubscriptionRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SubscriptionRecordImplCopyWith<_$SubscriptionRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
