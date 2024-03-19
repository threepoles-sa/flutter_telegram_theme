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
  String get subscriptionId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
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
      String subscriptionId,
      String name,
      DateTime startDate,
      DateTime endDate,
      bool isActive});
}

/// @nodoc
class _$SubscriptionRecordCopyWithImpl<$Res, $Val extends SubscriptionRecord>
    implements $SubscriptionRecordCopyWith<$Res> {
  _$SubscriptionRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? subscriptionId = null,
    Object? name = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? isActive = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      subscriptionId: null == subscriptionId
          ? _value.subscriptionId
          : subscriptionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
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
      String subscriptionId,
      String name,
      DateTime startDate,
      DateTime endDate,
      bool isActive});
}

/// @nodoc
class __$$SubscriptionRecordImplCopyWithImpl<$Res>
    extends _$SubscriptionRecordCopyWithImpl<$Res, _$SubscriptionRecordImpl>
    implements _$$SubscriptionRecordImplCopyWith<$Res> {
  __$$SubscriptionRecordImplCopyWithImpl(_$SubscriptionRecordImpl _value,
      $Res Function(_$SubscriptionRecordImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? subscriptionId = null,
    Object? name = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? isActive = null,
  }) {
    return _then(_$SubscriptionRecordImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      subscriptionId: null == subscriptionId
          ? _value.subscriptionId
          : subscriptionId // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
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
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SubscriptionRecordImpl implements _SubscriptionRecord {
  const _$SubscriptionRecordImpl(
      {required this.id,
      required this.subscriptionId,
      required this.name,
      required this.startDate,
      required this.endDate,
      required this.isActive});

  factory _$SubscriptionRecordImpl.fromJson(Map<String, dynamic> json) =>
      _$$SubscriptionRecordImplFromJson(json);

  @override
  final String id;
  @override
  final String subscriptionId;
  @override
  final String name;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  @override
  final bool isActive;

  @override
  String toString() {
    return 'SubscriptionRecord(id: $id, subscriptionId: $subscriptionId, name: $name, startDate: $startDate, endDate: $endDate, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SubscriptionRecordImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.subscriptionId, subscriptionId) ||
                other.subscriptionId == subscriptionId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, subscriptionId, name, startDate, endDate, isActive);

  @JsonKey(ignore: true)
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

abstract class _SubscriptionRecord implements SubscriptionRecord {
  const factory _SubscriptionRecord(
      {required final String id,
      required final String subscriptionId,
      required final String name,
      required final DateTime startDate,
      required final DateTime endDate,
      required final bool isActive}) = _$SubscriptionRecordImpl;

  factory _SubscriptionRecord.fromJson(Map<String, dynamic> json) =
      _$SubscriptionRecordImpl.fromJson;

  @override
  String get id;
  @override
  String get subscriptionId;
  @override
  String get name;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  bool get isActive;
  @override
  @JsonKey(ignore: true)
  _$$SubscriptionRecordImplCopyWith<_$SubscriptionRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
