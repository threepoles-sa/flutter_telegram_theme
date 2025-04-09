// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../subscription_type.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SubscriptionType _$SubscriptionTypeFromJson(Map<String, dynamic> json) {
  return _SubscriptionType.fromJson(json);
}

/// @nodoc
mixin _$SubscriptionType {
  String get id => throw _privateConstructorUsedError;

  /// The duration of the subscription in days
  int get duration => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this SubscriptionType to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SubscriptionType
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SubscriptionTypeCopyWith<SubscriptionType> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SubscriptionTypeCopyWith<$Res> {
  factory $SubscriptionTypeCopyWith(
          SubscriptionType value, $Res Function(SubscriptionType) then) =
      _$SubscriptionTypeCopyWithImpl<$Res, SubscriptionType>;
  @useResult
  $Res call(
      {String id,
      int duration,
      bool isActive,
      DateTime startDate,
      DateTime endDate,
      DateTime createdAt});
}

/// @nodoc
class _$SubscriptionTypeCopyWithImpl<$Res, $Val extends SubscriptionType>
    implements $SubscriptionTypeCopyWith<$Res> {
  _$SubscriptionTypeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SubscriptionType
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? duration = null,
    Object? isActive = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? createdAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      duration: null == duration
          ? _value.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SubscriptionTypeImplCopyWith<$Res>
    implements $SubscriptionTypeCopyWith<$Res> {
  factory _$$SubscriptionTypeImplCopyWith(_$SubscriptionTypeImpl value,
          $Res Function(_$SubscriptionTypeImpl) then) =
      __$$SubscriptionTypeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      int duration,
      bool isActive,
      DateTime startDate,
      DateTime endDate,
      DateTime createdAt});
}

/// @nodoc
class __$$SubscriptionTypeImplCopyWithImpl<$Res>
    extends _$SubscriptionTypeCopyWithImpl<$Res, _$SubscriptionTypeImpl>
    implements _$$SubscriptionTypeImplCopyWith<$Res> {
  __$$SubscriptionTypeImplCopyWithImpl(_$SubscriptionTypeImpl _value,
      $Res Function(_$SubscriptionTypeImpl) _then)
      : super(_value, _then);

  /// Create a copy of SubscriptionType
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? duration = null,
    Object? isActive = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? createdAt = null,
  }) {
    return _then(_$SubscriptionTypeImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      duration: null == duration
          ? _value.duration
          : duration // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      startDate: null == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endDate: null == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SubscriptionTypeImpl implements _SubscriptionType {
  const _$SubscriptionTypeImpl(
      {required this.id,
      required this.duration,
      required this.isActive,
      required this.startDate,
      required this.endDate,
      required this.createdAt});

  factory _$SubscriptionTypeImpl.fromJson(Map<String, dynamic> json) =>
      _$$SubscriptionTypeImplFromJson(json);

  @override
  final String id;

  /// The duration of the subscription in days
  @override
  final int duration;
  @override
  final bool isActive;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'SubscriptionType(id: $id, duration: $duration, isActive: $isActive, startDate: $startDate, endDate: $endDate, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SubscriptionTypeImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, duration, isActive, startDate, endDate, createdAt);

  /// Create a copy of SubscriptionType
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SubscriptionTypeImplCopyWith<_$SubscriptionTypeImpl> get copyWith =>
      __$$SubscriptionTypeImplCopyWithImpl<_$SubscriptionTypeImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SubscriptionTypeImplToJson(
      this,
    );
  }
}

abstract class _SubscriptionType implements SubscriptionType {
  const factory _SubscriptionType(
      {required final String id,
      required final int duration,
      required final bool isActive,
      required final DateTime startDate,
      required final DateTime endDate,
      required final DateTime createdAt}) = _$SubscriptionTypeImpl;

  factory _SubscriptionType.fromJson(Map<String, dynamic> json) =
      _$SubscriptionTypeImpl.fromJson;

  @override
  String get id;

  /// The duration of the subscription in days
  @override
  int get duration;
  @override
  bool get isActive;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  DateTime get createdAt;

  /// Create a copy of SubscriptionType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SubscriptionTypeImplCopyWith<_$SubscriptionTypeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
