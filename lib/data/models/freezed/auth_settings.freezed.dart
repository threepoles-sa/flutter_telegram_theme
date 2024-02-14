// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../auth_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

AuthSettings _$AuthSettingsFromJson(Map<String, dynamic> json) {
  return _AuthSettings.fromJson(json);
}

/// @nodoc
mixin _$AuthSettings {
  String get salonId => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  bool get isUserSpecialist => throw _privateConstructorUsedError;

  /// The user who switched to his account.
  String? get switchedAccountId => throw _privateConstructorUsedError;

  /// The user who enabled the quick login feature on the device.
  bool get isMainAccountLogged => throw _privateConstructorUsedError;

  /// Is the device owner a specialist.
  bool get isMainAccountSpecialist => throw _privateConstructorUsedError;

  /// Is there any account logged either a main account or a switched account.
  bool get isOtherAccountsLogged => throw _privateConstructorUsedError;

  /// Is the quick login feature enabled on this device.
  bool get isQuickLoginEnable => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $AuthSettingsCopyWith<AuthSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AuthSettingsCopyWith<$Res> {
  factory $AuthSettingsCopyWith(
          AuthSettings value, $Res Function(AuthSettings) then) =
      _$AuthSettingsCopyWithImpl<$Res, AuthSettings>;
  @useResult
  $Res call(
      {String salonId,
      String userId,
      bool isUserSpecialist,
      String? switchedAccountId,
      bool isMainAccountLogged,
      bool isMainAccountSpecialist,
      bool isOtherAccountsLogged,
      bool isQuickLoginEnable});
}

/// @nodoc
class _$AuthSettingsCopyWithImpl<$Res, $Val extends AuthSettings>
    implements $AuthSettingsCopyWith<$Res> {
  _$AuthSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? salonId = null,
    Object? userId = null,
    Object? isUserSpecialist = null,
    Object? switchedAccountId = freezed,
    Object? isMainAccountLogged = null,
    Object? isMainAccountSpecialist = null,
    Object? isOtherAccountsLogged = null,
    Object? isQuickLoginEnable = null,
  }) {
    return _then(_value.copyWith(
      salonId: null == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      isUserSpecialist: null == isUserSpecialist
          ? _value.isUserSpecialist
          : isUserSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      switchedAccountId: freezed == switchedAccountId
          ? _value.switchedAccountId
          : switchedAccountId // ignore: cast_nullable_to_non_nullable
              as String?,
      isMainAccountLogged: null == isMainAccountLogged
          ? _value.isMainAccountLogged
          : isMainAccountLogged // ignore: cast_nullable_to_non_nullable
              as bool,
      isMainAccountSpecialist: null == isMainAccountSpecialist
          ? _value.isMainAccountSpecialist
          : isMainAccountSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      isOtherAccountsLogged: null == isOtherAccountsLogged
          ? _value.isOtherAccountsLogged
          : isOtherAccountsLogged // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuickLoginEnable: null == isQuickLoginEnable
          ? _value.isQuickLoginEnable
          : isQuickLoginEnable // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AuthSettingsImplCopyWith<$Res>
    implements $AuthSettingsCopyWith<$Res> {
  factory _$$AuthSettingsImplCopyWith(
          _$AuthSettingsImpl value, $Res Function(_$AuthSettingsImpl) then) =
      __$$AuthSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String salonId,
      String userId,
      bool isUserSpecialist,
      String? switchedAccountId,
      bool isMainAccountLogged,
      bool isMainAccountSpecialist,
      bool isOtherAccountsLogged,
      bool isQuickLoginEnable});
}

/// @nodoc
class __$$AuthSettingsImplCopyWithImpl<$Res>
    extends _$AuthSettingsCopyWithImpl<$Res, _$AuthSettingsImpl>
    implements _$$AuthSettingsImplCopyWith<$Res> {
  __$$AuthSettingsImplCopyWithImpl(
      _$AuthSettingsImpl _value, $Res Function(_$AuthSettingsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? salonId = null,
    Object? userId = null,
    Object? isUserSpecialist = null,
    Object? switchedAccountId = freezed,
    Object? isMainAccountLogged = null,
    Object? isMainAccountSpecialist = null,
    Object? isOtherAccountsLogged = null,
    Object? isQuickLoginEnable = null,
  }) {
    return _then(_$AuthSettingsImpl(
      salonId: null == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      isUserSpecialist: null == isUserSpecialist
          ? _value.isUserSpecialist
          : isUserSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      switchedAccountId: freezed == switchedAccountId
          ? _value.switchedAccountId
          : switchedAccountId // ignore: cast_nullable_to_non_nullable
              as String?,
      isMainAccountLogged: null == isMainAccountLogged
          ? _value.isMainAccountLogged
          : isMainAccountLogged // ignore: cast_nullable_to_non_nullable
              as bool,
      isMainAccountSpecialist: null == isMainAccountSpecialist
          ? _value.isMainAccountSpecialist
          : isMainAccountSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      isOtherAccountsLogged: null == isOtherAccountsLogged
          ? _value.isOtherAccountsLogged
          : isOtherAccountsLogged // ignore: cast_nullable_to_non_nullable
              as bool,
      isQuickLoginEnable: null == isQuickLoginEnable
          ? _value.isQuickLoginEnable
          : isQuickLoginEnable // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthSettingsImpl implements _AuthSettings {
  const _$AuthSettingsImpl(
      {required this.salonId,
      required this.userId,
      required this.isUserSpecialist,
      required this.switchedAccountId,
      required this.isMainAccountLogged,
      required this.isMainAccountSpecialist,
      this.isOtherAccountsLogged = true,
      this.isQuickLoginEnable = true});

  factory _$AuthSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthSettingsImplFromJson(json);

  @override
  final String salonId;
  @override
  final String userId;
  @override
  final bool isUserSpecialist;

  /// The user who switched to his account.
  @override
  final String? switchedAccountId;

  /// The user who enabled the quick login feature on the device.
  @override
  final bool isMainAccountLogged;

  /// Is the device owner a specialist.
  @override
  final bool isMainAccountSpecialist;

  /// Is there any account logged either a main account or a switched account.
  @override
  @JsonKey()
  final bool isOtherAccountsLogged;

  /// Is the quick login feature enabled on this device.
  @override
  @JsonKey()
  final bool isQuickLoginEnable;

  @override
  String toString() {
    return 'AuthSettings(salonId: $salonId, userId: $userId, isUserSpecialist: $isUserSpecialist, switchedAccountId: $switchedAccountId, isMainAccountLogged: $isMainAccountLogged, isMainAccountSpecialist: $isMainAccountSpecialist, isOtherAccountsLogged: $isOtherAccountsLogged, isQuickLoginEnable: $isQuickLoginEnable)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthSettingsImpl &&
            (identical(other.salonId, salonId) || other.salonId == salonId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.isUserSpecialist, isUserSpecialist) ||
                other.isUserSpecialist == isUserSpecialist) &&
            (identical(other.switchedAccountId, switchedAccountId) ||
                other.switchedAccountId == switchedAccountId) &&
            (identical(other.isMainAccountLogged, isMainAccountLogged) ||
                other.isMainAccountLogged == isMainAccountLogged) &&
            (identical(
                    other.isMainAccountSpecialist, isMainAccountSpecialist) ||
                other.isMainAccountSpecialist == isMainAccountSpecialist) &&
            (identical(other.isOtherAccountsLogged, isOtherAccountsLogged) ||
                other.isOtherAccountsLogged == isOtherAccountsLogged) &&
            (identical(other.isQuickLoginEnable, isQuickLoginEnable) ||
                other.isQuickLoginEnable == isQuickLoginEnable));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      salonId,
      userId,
      isUserSpecialist,
      switchedAccountId,
      isMainAccountLogged,
      isMainAccountSpecialist,
      isOtherAccountsLogged,
      isQuickLoginEnable);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthSettingsImplCopyWith<_$AuthSettingsImpl> get copyWith =>
      __$$AuthSettingsImplCopyWithImpl<_$AuthSettingsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AuthSettingsImplToJson(
      this,
    );
  }
}

abstract class _AuthSettings implements AuthSettings {
  const factory _AuthSettings(
      {required final String salonId,
      required final String userId,
      required final bool isUserSpecialist,
      required final String? switchedAccountId,
      required final bool isMainAccountLogged,
      required final bool isMainAccountSpecialist,
      final bool isOtherAccountsLogged,
      final bool isQuickLoginEnable}) = _$AuthSettingsImpl;

  factory _AuthSettings.fromJson(Map<String, dynamic> json) =
      _$AuthSettingsImpl.fromJson;

  @override
  String get salonId;
  @override
  String get userId;
  @override
  bool get isUserSpecialist;
  @override

  /// The user who switched to his account.
  String? get switchedAccountId;
  @override

  /// The user who enabled the quick login feature on the device.
  bool get isMainAccountLogged;
  @override

  /// Is the device owner a specialist.
  bool get isMainAccountSpecialist;
  @override

  /// Is there any account logged either a main account or a switched account.
  bool get isOtherAccountsLogged;
  @override

  /// Is the quick login feature enabled on this device.
  bool get isQuickLoginEnable;
  @override
  @JsonKey(ignore: true)
  _$$AuthSettingsImplCopyWith<_$AuthSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
