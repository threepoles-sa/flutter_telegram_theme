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
  /// The user who enabled the quick login feature on the device.
  bool get isMainAccountLogged => throw _privateConstructorUsedError;

  /// The user who enabled the quick login feature on the device.
  set isMainAccountLogged(bool value) => throw _privateConstructorUsedError;

  /// Is the device owner a specialist.
  bool get isMainAccountSpecialist => throw _privateConstructorUsedError;

  /// Is the device owner a specialist.
  set isMainAccountSpecialist(bool value) => throw _privateConstructorUsedError;

  /// The user who switched to his account.
  String? get switchedAccountId => throw _privateConstructorUsedError;

  /// The user who switched to his account.
  set switchedAccountId(String? value) => throw _privateConstructorUsedError;
  String? get salonId => throw _privateConstructorUsedError;
  set salonId(String? value) => throw _privateConstructorUsedError;
  String? get userId => throw _privateConstructorUsedError;
  set userId(String? value) => throw _privateConstructorUsedError;
  bool get isUserSpecialist => throw _privateConstructorUsedError;
  set isUserSpecialist(bool value) => throw _privateConstructorUsedError;

  /// Quick login user id.
  /// The user who enabled the quick login feature on the device.
  String? get quickLoginUserId => throw _privateConstructorUsedError;

  /// Quick login user id.
  /// The user who enabled the quick login feature on the device.
  set quickLoginUserId(String? value) => throw _privateConstructorUsedError;

  /// Is there any account logged either a main account or a switched account.
  bool get isOtherAccountsLogged => throw _privateConstructorUsedError;

  /// Is there any account logged either a main account or a switched account.
  set isOtherAccountsLogged(bool value) => throw _privateConstructorUsedError;

  /// Is the quick login feature enabled on this device.
  bool get isQuickLoginEnable => throw _privateConstructorUsedError;

  /// Is the quick login feature enabled on this device.
  set isQuickLoginEnable(bool value) => throw _privateConstructorUsedError;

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
      {bool isMainAccountLogged,
      bool isMainAccountSpecialist,
      String? switchedAccountId,
      String? salonId,
      String? userId,
      bool isUserSpecialist,
      String? quickLoginUserId,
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
    Object? isMainAccountLogged = null,
    Object? isMainAccountSpecialist = null,
    Object? switchedAccountId = freezed,
    Object? salonId = freezed,
    Object? userId = freezed,
    Object? isUserSpecialist = null,
    Object? quickLoginUserId = freezed,
    Object? isOtherAccountsLogged = null,
    Object? isQuickLoginEnable = null,
  }) {
    return _then(_value.copyWith(
      isMainAccountLogged: null == isMainAccountLogged
          ? _value.isMainAccountLogged
          : isMainAccountLogged // ignore: cast_nullable_to_non_nullable
              as bool,
      isMainAccountSpecialist: null == isMainAccountSpecialist
          ? _value.isMainAccountSpecialist
          : isMainAccountSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      switchedAccountId: freezed == switchedAccountId
          ? _value.switchedAccountId
          : switchedAccountId // ignore: cast_nullable_to_non_nullable
              as String?,
      salonId: freezed == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String?,
      userId: freezed == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      isUserSpecialist: null == isUserSpecialist
          ? _value.isUserSpecialist
          : isUserSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      quickLoginUserId: freezed == quickLoginUserId
          ? _value.quickLoginUserId
          : quickLoginUserId // ignore: cast_nullable_to_non_nullable
              as String?,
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
      {bool isMainAccountLogged,
      bool isMainAccountSpecialist,
      String? switchedAccountId,
      String? salonId,
      String? userId,
      bool isUserSpecialist,
      String? quickLoginUserId,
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
    Object? isMainAccountLogged = null,
    Object? isMainAccountSpecialist = null,
    Object? switchedAccountId = freezed,
    Object? salonId = freezed,
    Object? userId = freezed,
    Object? isUserSpecialist = null,
    Object? quickLoginUserId = freezed,
    Object? isOtherAccountsLogged = null,
    Object? isQuickLoginEnable = null,
  }) {
    return _then(_$AuthSettingsImpl(
      isMainAccountLogged: null == isMainAccountLogged
          ? _value.isMainAccountLogged
          : isMainAccountLogged // ignore: cast_nullable_to_non_nullable
              as bool,
      isMainAccountSpecialist: null == isMainAccountSpecialist
          ? _value.isMainAccountSpecialist
          : isMainAccountSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      switchedAccountId: freezed == switchedAccountId
          ? _value.switchedAccountId
          : switchedAccountId // ignore: cast_nullable_to_non_nullable
              as String?,
      salonId: freezed == salonId
          ? _value.salonId
          : salonId // ignore: cast_nullable_to_non_nullable
              as String?,
      userId: freezed == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      isUserSpecialist: null == isUserSpecialist
          ? _value.isUserSpecialist
          : isUserSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      quickLoginUserId: freezed == quickLoginUserId
          ? _value.quickLoginUserId
          : quickLoginUserId // ignore: cast_nullable_to_non_nullable
              as String?,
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
  _$AuthSettingsImpl(
      {required this.isMainAccountLogged,
      required this.isMainAccountSpecialist,
      this.switchedAccountId,
      this.salonId,
      this.userId,
      this.isUserSpecialist = true,
      this.quickLoginUserId,
      this.isOtherAccountsLogged = false,
      this.isQuickLoginEnable = false});

  factory _$AuthSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthSettingsImplFromJson(json);

  /// The user who enabled the quick login feature on the device.
  @override
  bool isMainAccountLogged;

  /// Is the device owner a specialist.
  @override
  bool isMainAccountSpecialist;

  /// The user who switched to his account.
  @override
  String? switchedAccountId;
  @override
  String? salonId;
  @override
  String? userId;
  @override
  @JsonKey()
  bool isUserSpecialist;

  /// Quick login user id.
  /// The user who enabled the quick login feature on the device.
  @override
  String? quickLoginUserId;

  /// Is there any account logged either a main account or a switched account.
  @override
  @JsonKey()
  bool isOtherAccountsLogged;

  /// Is the quick login feature enabled on this device.
  @override
  @JsonKey()
  bool isQuickLoginEnable;

  @override
  String toString() {
    return 'AuthSettings(isMainAccountLogged: $isMainAccountLogged, isMainAccountSpecialist: $isMainAccountSpecialist, switchedAccountId: $switchedAccountId, salonId: $salonId, userId: $userId, isUserSpecialist: $isUserSpecialist, quickLoginUserId: $quickLoginUserId, isOtherAccountsLogged: $isOtherAccountsLogged, isQuickLoginEnable: $isQuickLoginEnable)';
  }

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
  factory _AuthSettings(
      {required bool isMainAccountLogged,
      required bool isMainAccountSpecialist,
      String? switchedAccountId,
      String? salonId,
      String? userId,
      bool isUserSpecialist,
      String? quickLoginUserId,
      bool isOtherAccountsLogged,
      bool isQuickLoginEnable}) = _$AuthSettingsImpl;

  factory _AuthSettings.fromJson(Map<String, dynamic> json) =
      _$AuthSettingsImpl.fromJson;

  @override

  /// The user who enabled the quick login feature on the device.
  bool get isMainAccountLogged;

  /// The user who enabled the quick login feature on the device.
  set isMainAccountLogged(bool value);
  @override

  /// Is the device owner a specialist.
  bool get isMainAccountSpecialist;

  /// Is the device owner a specialist.
  set isMainAccountSpecialist(bool value);
  @override

  /// The user who switched to his account.
  String? get switchedAccountId;

  /// The user who switched to his account.
  set switchedAccountId(String? value);
  @override
  String? get salonId;
  set salonId(String? value);
  @override
  String? get userId;
  set userId(String? value);
  @override
  bool get isUserSpecialist;
  set isUserSpecialist(bool value);
  @override

  /// Quick login user id.
  /// The user who enabled the quick login feature on the device.
  String? get quickLoginUserId;

  /// Quick login user id.
  /// The user who enabled the quick login feature on the device.
  set quickLoginUserId(String? value);
  @override

  /// Is there any account logged either a main account or a switched account.
  bool get isOtherAccountsLogged;

  /// Is there any account logged either a main account or a switched account.
  set isOtherAccountsLogged(bool value);
  @override

  /// Is the quick login feature enabled on this device.
  bool get isQuickLoginEnable;

  /// Is the quick login feature enabled on this device.
  set isQuickLoginEnable(bool value);
  @override
  @JsonKey(ignore: true)
  _$$AuthSettingsImplCopyWith<_$AuthSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
