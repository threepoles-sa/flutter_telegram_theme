// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../service_type.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ServiceType _$ServiceTypeFromJson(Map<String, dynamic> json) {
  return _ServiceType.fromJson(json);
}

/// @nodoc
mixin _$ServiceType {
  String? get id => throw _privateConstructorUsedError;
  String? get arName => throw _privateConstructorUsedError;
  String? get enName => throw _privateConstructorUsedError;

  /// Serializes this ServiceType to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ServiceType
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ServiceTypeCopyWith<ServiceType> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ServiceTypeCopyWith<$Res> {
  factory $ServiceTypeCopyWith(
          ServiceType value, $Res Function(ServiceType) then) =
      _$ServiceTypeCopyWithImpl<$Res, ServiceType>;
  @useResult
  $Res call({String? id, String? arName, String? enName});
}

/// @nodoc
class _$ServiceTypeCopyWithImpl<$Res, $Val extends ServiceType>
    implements $ServiceTypeCopyWith<$Res> {
  _$ServiceTypeCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ServiceType
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? arName = freezed,
    Object? enName = freezed,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      arName: freezed == arName
          ? _value.arName
          : arName // ignore: cast_nullable_to_non_nullable
              as String?,
      enName: freezed == enName
          ? _value.enName
          : enName // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ServiceTypeImplCopyWith<$Res>
    implements $ServiceTypeCopyWith<$Res> {
  factory _$$ServiceTypeImplCopyWith(
          _$ServiceTypeImpl value, $Res Function(_$ServiceTypeImpl) then) =
      __$$ServiceTypeImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String? id, String? arName, String? enName});
}

/// @nodoc
class __$$ServiceTypeImplCopyWithImpl<$Res>
    extends _$ServiceTypeCopyWithImpl<$Res, _$ServiceTypeImpl>
    implements _$$ServiceTypeImplCopyWith<$Res> {
  __$$ServiceTypeImplCopyWithImpl(
      _$ServiceTypeImpl _value, $Res Function(_$ServiceTypeImpl) _then)
      : super(_value, _then);

  /// Create a copy of ServiceType
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? arName = freezed,
    Object? enName = freezed,
  }) {
    return _then(_$ServiceTypeImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      arName: freezed == arName
          ? _value.arName
          : arName // ignore: cast_nullable_to_non_nullable
              as String?,
      enName: freezed == enName
          ? _value.enName
          : enName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ServiceTypeImpl extends _ServiceType {
  const _$ServiceTypeImpl({this.id, this.arName, this.enName}) : super._();

  factory _$ServiceTypeImpl.fromJson(Map<String, dynamic> json) =>
      _$$ServiceTypeImplFromJson(json);

  @override
  final String? id;
  @override
  final String? arName;
  @override
  final String? enName;

  @override
  String toString() {
    return 'ServiceType(id: $id, arName: $arName, enName: $enName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServiceTypeImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.arName, arName) || other.arName == arName) &&
            (identical(other.enName, enName) || other.enName == enName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, arName, enName);

  /// Create a copy of ServiceType
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ServiceTypeImplCopyWith<_$ServiceTypeImpl> get copyWith =>
      __$$ServiceTypeImplCopyWithImpl<_$ServiceTypeImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ServiceTypeImplToJson(
      this,
    );
  }
}

abstract class _ServiceType extends ServiceType {
  const factory _ServiceType(
      {final String? id,
      final String? arName,
      final String? enName}) = _$ServiceTypeImpl;
  const _ServiceType._() : super._();

  factory _ServiceType.fromJson(Map<String, dynamic> json) =
      _$ServiceTypeImpl.fromJson;

  @override
  String? get id;
  @override
  String? get arName;
  @override
  String? get enName;

  /// Create a copy of ServiceType
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ServiceTypeImplCopyWith<_$ServiceTypeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
