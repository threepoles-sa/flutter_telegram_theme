// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../quick_login_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

QuickLoginSettings _$QuickLoginSettingsFromJson(Map<String, dynamic> json) {
  return _QuickLoginSettings.fromJson(json);
}

/// @nodoc
mixin _$QuickLoginSettings {
  String get salonId => throw _privateConstructorUsedError;
  bool get isUserSpecialist => throw _privateConstructorUsedError;
  bool get isMainAccountLogged => throw _privateConstructorUsedError;
  bool get isQuickLoginEnable => throw _privateConstructorUsedError;
  String? get phoneNumber => throw _privateConstructorUsedError;
  String? get specialistId => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $QuickLoginSettingsCopyWith<QuickLoginSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuickLoginSettingsCopyWith<$Res> {
  factory $QuickLoginSettingsCopyWith(
          QuickLoginSettings value, $Res Function(QuickLoginSettings) then) =
      _$QuickLoginSettingsCopyWithImpl<$Res, QuickLoginSettings>;
  @useResult
  $Res call(
      {String salonId,
      bool isUserSpecialist,
      bool isMainAccountLogged,
      bool isQuickLoginEnable,
      String? phoneNumber,
      String? specialistId});
}

/// @nodoc
class _$QuickLoginSettingsCopyWithImpl<$Res, $Val extends QuickLoginSettings>
    implements $QuickLoginSettingsCopyWith<$Res> {
  _$QuickLoginSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? salonId = null,
    Object? isUserSpecialist = null,
    Object? isMainAccountLogged = null,
    Object? isQuickLoginEnable = null,
    Object? phoneNumber = freezed,
    Object? specialistId = freezed,
  }) {
    return _then(_value.copyWith(
      salonId: null == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String,
      isUserSpecialist: null == isUserSpecialist
          ? _value.isUserSpecialist
          : isUserSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      isMainAccountLogged: null == isMainAccountLogged
          ? _value.isMainAccountLogged
          : isMainAccountLogged // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuickLoginEnable: null == isQuickLoginEnable
          ? _value.isQuickLoginEnable
          : isQuickLoginEnable // ignore: cast_nullable_to_non_nullable
              as bool,
      phoneNumber: freezed == phoneNumber
          ? _value.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      specialistId: freezed == specialistId
          ? _value.specialistId
          : specialistId // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$QuickLoginSettingsImplCopyWith<$Res>
    implements $QuickLoginSettingsCopyWith<$Res> {
  factory _$$QuickLoginSettingsImplCopyWith(_$QuickLoginSettingsImpl value,
          $Res Function(_$QuickLoginSettingsImpl) then) =
      __$$QuickLoginSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String salonId,
      bool isUserSpecialist,
      bool isMainAccountLogged,
      bool isQuickLoginEnable,
      String? phoneNumber,
      String? specialistId});
}

/// @nodoc
class __$$QuickLoginSettingsImplCopyWithImpl<$Res>
    extends _$QuickLoginSettingsCopyWithImpl<$Res, _$QuickLoginSettingsImpl>
    implements _$$QuickLoginSettingsImplCopyWith<$Res> {
  __$$QuickLoginSettingsImplCopyWithImpl(_$QuickLoginSettingsImpl _value,
      $Res Function(_$QuickLoginSettingsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? salonId = null,
    Object? isUserSpecialist = null,
    Object? isMainAccountLogged = null,
    Object? isQuickLoginEnable = null,
    Object? phoneNumber = freezed,
    Object? specialistId = freezed,
  }) {
    return _then(_$QuickLoginSettingsImpl(
      salonId: null == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String,
      isUserSpecialist: null == isUserSpecialist
          ? _value.isUserSpecialist
          : isUserSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      isMainAccountLogged: null == isMainAccountLogged
          ? _value.isMainAccountLogged
          : isMainAccountLogged // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuickLoginEnable: null == isQuickLoginEnable
          ? _value.isQuickLoginEnable
          : isQuickLoginEnable // ignore: cast_nullable_to_non_nullable
              as bool,
      phoneNumber: freezed == phoneNumber
          ? _value.phoneNumber
          : phoneNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      specialistId: freezed == specialistId
          ? _value.specialistId
          : specialistId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$QuickLoginSettingsImpl implements _QuickLoginSettings {
  const _$QuickLoginSettingsImpl(
      {required this.salonId,
      required this.isUserSpecialist,
      required this.isMainAccountLogged,
      this.isQuickLoginEnable = true,
      this.phoneNumber,
      this.specialistId});

  factory _$QuickLoginSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$QuickLoginSettingsImplFromJson(json);

  @override
  final String salonId;
  @override
  final bool isUserSpecialist;
  @override
  final bool isMainAccountLogged;
  @override
  @JsonKey()
  final bool isQuickLoginEnable;
  @override
  final String? phoneNumber;
  @override
  final String? specialistId;

  @override
  String toString() {
    return 'QuickLoginSettings(salonId: $salonId, isUserSpecialist: $isUserSpecialist, isMainAccountLogged: $isMainAccountLogged, isQuickLoginEnable: $isQuickLoginEnable, phoneNumber: $phoneNumber, specialistId: $specialistId)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuickLoginSettingsImpl &&
            (identical(other.salonId, salonId) || other.salonId == salonId) &&
            (identical(other.isUserSpecialist, isUserSpecialist) ||
                other.isUserSpecialist == isUserSpecialist) &&
            (identical(other.isMainAccountLogged, isMainAccountLogged) ||
                other.isMainAccountLogged == isMainAccountLogged) &&
            (identical(other.isQuickLoginEnable, isQuickLoginEnable) ||
                other.isQuickLoginEnable == isQuickLoginEnable) &&
            (identical(other.phoneNumber, phoneNumber) ||
                other.phoneNumber == phoneNumber) &&
            (identical(other.specialistId, specialistId) ||
                other.specialistId == specialistId));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, salonId, isUserSpecialist,
      isMainAccountLogged, isQuickLoginEnable, phoneNumber, specialistId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$QuickLoginSettingsImplCopyWith<_$QuickLoginSettingsImpl> get copyWith =>
      __$$QuickLoginSettingsImplCopyWithImpl<_$QuickLoginSettingsImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$QuickLoginSettingsImplToJson(
      this,
    );
  }
}

abstract class _QuickLoginSettings implements QuickLoginSettings {
  const factory _QuickLoginSettings(
      {required final String salonId,
      required final bool isUserSpecialist,
      required final bool isMainAccountLogged,
      final bool isQuickLoginEnable,
      final String? phoneNumber,
      final String? specialistId}) = _$QuickLoginSettingsImpl;

  factory _QuickLoginSettings.fromJson(Map<String, dynamic> json) =
      _$QuickLoginSettingsImpl.fromJson;

  @override
  String get salonId;
  @override
  bool get isUserSpecialist;
  @override
  bool get isMainAccountLogged;
  @override
  bool get isQuickLoginEnable;
  @override
  String? get phoneNumber;
  @override
  String? get specialistId;
  @override
  @JsonKey(ignore: true)
  _$$QuickLoginSettingsImplCopyWith<_$QuickLoginSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
