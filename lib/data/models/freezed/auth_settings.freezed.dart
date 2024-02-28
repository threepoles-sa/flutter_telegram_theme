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
// /// The user who enabled the quick login feature on the device.
// required bool isMainAccountLogged,
//
// /// Is the device owner a specialist.
// required bool isMainAccountSpecialist,
// String? mainSalonId,
// String? mainUserId,
//
// /// The user who switched to his account.
// String? switchedAccountId,
// @Default(true) bool isUserSpecialist,
//
// /// Quick login user id.
//
// /// Is there any account logged either a main account or a switched account.
// @Default(false) bool isOtherAccountsLogged,
//
// /// Is the quick login feature enabled on this device.
// @Default(false) bool isQuickLoginEnable,
//
// /// User token.
// /// key: user id, value: user token.
// Map<String, String>? userTokens,
  /// The user who logged in to the device.
  /// key: user id, value: user data.
  Map<String, User> get loggedUserData =>
      throw _privateConstructorUsedError; // /// The user who enabled the quick login feature on the device.
// required bool isMainAccountLogged,
//
// /// Is the device owner a specialist.
// required bool isMainAccountSpecialist,
// String? mainSalonId,
// String? mainUserId,
//
// /// The user who switched to his account.
// String? switchedAccountId,
// @Default(true) bool isUserSpecialist,
//
// /// Quick login user id.
//
// /// Is there any account logged either a main account or a switched account.
// @Default(false) bool isOtherAccountsLogged,
//
// /// Is the quick login feature enabled on this device.
// @Default(false) bool isQuickLoginEnable,
//
// /// User token.
// /// key: user id, value: user token.
// Map<String, String>? userTokens,
  /// The user who logged in to the device.
  /// key: user id, value: user data.
  set loggedUserData(Map<String, User> value) =>
      throw _privateConstructorUsedError;

  /// The user who enabled the quick login feature on the device.
  String? get quickLoginUserId => throw _privateConstructorUsedError;

  /// The user who enabled the quick login feature on the device.
  set quickLoginUserId(String? value) => throw _privateConstructorUsedError;

  /// The user who active on the device.
  String? get activeUserId => throw _privateConstructorUsedError;

  /// The user who active on the device.
  set activeUserId(String? value) => throw _privateConstructorUsedError;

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
      {Map<String, User> loggedUserData,
      String? quickLoginUserId,
      String? activeUserId});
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
    Object? loggedUserData = null,
    Object? quickLoginUserId = freezed,
    Object? activeUserId = freezed,
  }) {
    return _then(_value.copyWith(
      loggedUserData: null == loggedUserData
          ? _value.loggedUserData
          : loggedUserData // ignore: cast_nullable_to_non_nullable
              as Map<String, User>,
      quickLoginUserId: freezed == quickLoginUserId
          ? _value.quickLoginUserId
          : quickLoginUserId // ignore: cast_nullable_to_non_nullable
              as String?,
      activeUserId: freezed == activeUserId
          ? _value.activeUserId
          : activeUserId // ignore: cast_nullable_to_non_nullable
              as String?,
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
      {Map<String, User> loggedUserData,
      String? quickLoginUserId,
      String? activeUserId});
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
    Object? loggedUserData = null,
    Object? quickLoginUserId = freezed,
    Object? activeUserId = freezed,
  }) {
    return _then(_$AuthSettingsImpl(
      loggedUserData: null == loggedUserData
          ? _value.loggedUserData
          : loggedUserData // ignore: cast_nullable_to_non_nullable
              as Map<String, User>,
      quickLoginUserId: freezed == quickLoginUserId
          ? _value.quickLoginUserId
          : quickLoginUserId // ignore: cast_nullable_to_non_nullable
              as String?,
      activeUserId: freezed == activeUserId
          ? _value.activeUserId
          : activeUserId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthSettingsImpl extends _AuthSettings {
  _$AuthSettingsImpl(
      {this.loggedUserData = const <String, User>{},
      this.quickLoginUserId,
      this.activeUserId})
      : super._();

  factory _$AuthSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthSettingsImplFromJson(json);

// /// The user who enabled the quick login feature on the device.
// required bool isMainAccountLogged,
//
// /// Is the device owner a specialist.
// required bool isMainAccountSpecialist,
// String? mainSalonId,
// String? mainUserId,
//
// /// The user who switched to his account.
// String? switchedAccountId,
// @Default(true) bool isUserSpecialist,
//
// /// Quick login user id.
//
// /// Is there any account logged either a main account or a switched account.
// @Default(false) bool isOtherAccountsLogged,
//
// /// Is the quick login feature enabled on this device.
// @Default(false) bool isQuickLoginEnable,
//
// /// User token.
// /// key: user id, value: user token.
// Map<String, String>? userTokens,
  /// The user who logged in to the device.
  /// key: user id, value: user data.
  @override
  @JsonKey()
  Map<String, User> loggedUserData;

  /// The user who enabled the quick login feature on the device.
  @override
  String? quickLoginUserId;

  /// The user who active on the device.
  @override
  String? activeUserId;

  @override
  String toString() {
    return 'AuthSettings(loggedUserData: $loggedUserData, quickLoginUserId: $quickLoginUserId, activeUserId: $activeUserId)';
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

abstract class _AuthSettings extends AuthSettings {
  factory _AuthSettings(
      {Map<String, User> loggedUserData,
      String? quickLoginUserId,
      String? activeUserId}) = _$AuthSettingsImpl;
  _AuthSettings._() : super._();

  factory _AuthSettings.fromJson(Map<String, dynamic> json) =
      _$AuthSettingsImpl.fromJson;

  @override // /// The user who enabled the quick login feature on the device.
// required bool isMainAccountLogged,
//
// /// Is the device owner a specialist.
// required bool isMainAccountSpecialist,
// String? mainSalonId,
// String? mainUserId,
//
// /// The user who switched to his account.
// String? switchedAccountId,
// @Default(true) bool isUserSpecialist,
//
// /// Quick login user id.
//
// /// Is there any account logged either a main account or a switched account.
// @Default(false) bool isOtherAccountsLogged,
//
// /// Is the quick login feature enabled on this device.
// @Default(false) bool isQuickLoginEnable,
//
// /// User token.
// /// key: user id, value: user token.
// Map<String, String>? userTokens,
  /// The user who logged in to the device.
  /// key: user id, value: user data.
  Map<String, User>
      get loggedUserData; // /// The user who enabled the quick login feature on the device.
// required bool isMainAccountLogged,
//
// /// Is the device owner a specialist.
// required bool isMainAccountSpecialist,
// String? mainSalonId,
// String? mainUserId,
//
// /// The user who switched to his account.
// String? switchedAccountId,
// @Default(true) bool isUserSpecialist,
//
// /// Quick login user id.
//
// /// Is there any account logged either a main account or a switched account.
// @Default(false) bool isOtherAccountsLogged,
//
// /// Is the quick login feature enabled on this device.
// @Default(false) bool isQuickLoginEnable,
//
// /// User token.
// /// key: user id, value: user token.
// Map<String, String>? userTokens,
  /// The user who logged in to the device.
  /// key: user id, value: user data.
  set loggedUserData(Map<String, User> value);
  @override

  /// The user who enabled the quick login feature on the device.
  String? get quickLoginUserId;

  /// The user who enabled the quick login feature on the device.
  set quickLoginUserId(String? value);
  @override

  /// The user who active on the device.
  String? get activeUserId;

  /// The user who active on the device.
  set activeUserId(String? value);
  @override
  @JsonKey(ignore: true)
  _$$AuthSettingsImplCopyWith<_$AuthSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
