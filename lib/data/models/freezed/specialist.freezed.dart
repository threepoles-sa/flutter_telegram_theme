// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../specialist.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

Specialist _$SpecialistFromJson(Map<String, dynamic> json) {
  return _Specialist.fromJson(json);
}

/// @nodoc
mixin _$Specialist {
  String get name => throw _privateConstructorUsedError;
  String get id => throw _privateConstructorUsedError;

  /// Nationality code (eg. EG, SA, etc.).
  String get nationality => throw _privateConstructorUsedError;

  /// In minutes.
  int get avgWaitTime => throw _privateConstructorUsedError;
  String get phoneNumber => throw _privateConstructorUsedError;
  bool get active => throw _privateConstructorUsedError;
  String get salonId => throw _privateConstructorUsedError;
  String? get imageUrl => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SpecialistCopyWith<Specialist> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SpecialistCopyWith<$Res> {
  factory $SpecialistCopyWith(
          Specialist value, $Res Function(Specialist) then) =
      _$SpecialistCopyWithImpl<$Res, Specialist>;
  @useResult
  $Res call(
      {String name,
      String id,
      String nationality,
      int avgWaitTime,
      String phoneNumber,
      bool active,
      String salonId,
      String? imageUrl});
}

/// @nodoc
class _$SpecialistCopyWithImpl<$Res, $Val extends Specialist>
    implements $SpecialistCopyWith<$Res> {
  _$SpecialistCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? id = null,
    Object? nationality = null,
    Object? avgWaitTime = null,
    Object? phoneNumber = null,
    Object? active = null,
    Object? salonId = null,
    Object? imageUrl = freezed,
  }) {
    return _then(_value.copyWith(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      nationality: null == nationality
          ? _value.nationality
          : nationality // ignore: cast_nullable_to_non_nullable
              as String,
      avgWaitTime: null == avgWaitTime
          ? _value.avgWaitTime
          : avgWaitTime // ignore: cast_nullable_to_non_nullable
              as int,
      phoneNumber: null == phoneNumber
          ? _value.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as String,
      active: null == active
          ? _value.active
          : active // ignore: cast_nullable_to_non_nullable
              as bool,
      salonId: null == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SpecialistImplCopyWith<$Res>
    implements $SpecialistCopyWith<$Res> {
  factory _$$SpecialistImplCopyWith(
          _$SpecialistImpl value, $Res Function(_$SpecialistImpl) then) =
      __$$SpecialistImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String name,
      String id,
      String nationality,
      int avgWaitTime,
      String phoneNumber,
      bool active,
      String salonId,
      String? imageUrl});
}

/// @nodoc
class __$$SpecialistImplCopyWithImpl<$Res>
    extends _$SpecialistCopyWithImpl<$Res, _$SpecialistImpl>
    implements _$$SpecialistImplCopyWith<$Res> {
  __$$SpecialistImplCopyWithImpl(
      _$SpecialistImpl _value, $Res Function(_$SpecialistImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? id = null,
    Object? nationality = null,
    Object? avgWaitTime = null,
    Object? phoneNumber = null,
    Object? active = null,
    Object? salonId = null,
    Object? imageUrl = freezed,
  }) {
    return _then(_$SpecialistImpl(
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      nationality: null == nationality
          ? _value.nationality
          : nationality // ignore: cast_nullable_to_non_nullable
              as String,
      avgWaitTime: null == avgWaitTime
          ? _value.avgWaitTime
          : avgWaitTime // ignore: cast_nullable_to_non_nullable
              as int,
      phoneNumber: null == phoneNumber
          ? _value.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as String,
      active: null == active
          ? _value.active
          : active // ignore: cast_nullable_to_non_nullable
              as bool,
      salonId: null == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String,
      imageUrl: freezed == imageUrl
          ? _value.imageUrl
          : imageUrl // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SpecialistImpl implements _Specialist {
  _$SpecialistImpl(
      {required this.name,
      required this.id,
      required this.nationality,
      required this.avgWaitTime,
      required this.phoneNumber,
      required this.active,
      required this.salonId,
      this.imageUrl});

  factory _$SpecialistImpl.fromJson(Map<String, dynamic> json) =>
      _$$SpecialistImplFromJson(json);

  @override
  final String name;
  @override
  final String id;

  /// Nationality code (eg. EG, SA, etc.).
  @override
  final String nationality;

  /// In minutes.
  @override
  final int avgWaitTime;
  @override
  final String phoneNumber;
  @override
  final bool active;
  @override
  final String salonId;
  @override
  final String? imageUrl;

  @override
  String toString() {
    return 'Specialist(name: $name, id: $id, nationality: $nationality, avgWaitTime: $avgWaitTime, phoneNumber: $phoneNumber, active: $active, salonId: $salonId, imageUrl: $imageUrl)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SpecialistImpl &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.nationality, nationality) ||
                other.nationality == nationality) &&
            (identical(other.avgWaitTime, avgWaitTime) ||
                other.avgWaitTime == avgWaitTime) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.active, active) || other.active == active) &&
            (identical(other.salonId, salonId) || other.salonId == salonId) &&
            (identical(other.imageUrl, imageUrl) ||
                other.imageUrl == imageUrl));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, name, id, nationality,
      avgWaitTime, phoneNumber, active, salonId, imageUrl);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SpecialistImplCopyWith<_$SpecialistImpl> get copyWith =>
      __$$SpecialistImplCopyWithImpl<_$SpecialistImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SpecialistImplToJson(
      this,
    );
  }
}

abstract class _Specialist implements Specialist {
  factory _Specialist(
      {required final String name,
      required final String id,
      required final String nationality,
      required final int avgWaitTime,
      required final String phoneNumber,
      required final bool active,
      required final String salonId,
      final String? imageUrl}) = _$SpecialistImpl;

  factory _Specialist.fromJson(Map<String, dynamic> json) =
      _$SpecialistImpl.fromJson;

  @override
  String get name;
  @override
  String get id;
  @override

  /// Nationality code (eg. EG, SA, etc.).
  String get nationality;
  @override

  /// In minutes.
  int get avgWaitTime;
  @override
  String get phoneNumber;
  @override
  bool get active;
  @override
  String get salonId;
  @override
  String? get imageUrl;
  @override
  @JsonKey(ignore: true)
  _$$SpecialistImplCopyWith<_$SpecialistImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
