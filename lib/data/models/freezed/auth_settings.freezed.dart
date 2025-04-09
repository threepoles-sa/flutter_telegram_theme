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
  /// The phone number of the user who enabled the quick login feature.
  String? get quickLoginUserPhoneNumber => throw _privateConstructorUsedError;

  /// The phone number of the user who enabled the quick login feature.
  set quickLoginUserPhoneNumber(String? value) =>
      throw _privateConstructorUsedError;

  /// Is the user who enabled the quick login feature is the owner of the salon?
  bool get isQuickLoginOwner => throw _privateConstructorUsedError;

  /// Is the user who enabled the quick login feature is the owner of the salon?
  set isQuickLoginOwner(bool value) => throw _privateConstructorUsedError;

  /// The user who active on the device.
  String? get activeUserId => throw _privateConstructorUsedError;

  /// The user who active on the device.
  set activeUserId(String? value) => throw _privateConstructorUsedError;

  /// The salon id of the active user.
  String? get activeSalonId => throw _privateConstructorUsedError;

  /// The salon id of the active user.
  set activeSalonId(String? value) => throw _privateConstructorUsedError;

  /// Is switch user feature enabled on the device.
  bool get isSwitchUserEnable => throw _privateConstructorUsedError;

  /// Is switch user feature enabled on the device.
  set isSwitchUserEnable(bool value) => throw _privateConstructorUsedError;

  /// The user who logged in to the device.
  /// key: user id,
  /// value: is Map<String, dynamic> of user data => {token, lastUpdated}}
  Map<String, UserToken> get loggedUserData =>
      throw _privateConstructorUsedError;

  /// The user who logged in to the device.
  /// key: user id,
  /// value: is Map<String, dynamic> of user data => {token, lastUpdated}}
  set loggedUserData(Map<String, UserToken> value) =>
      throw _privateConstructorUsedError;

  /// Serializes this AuthSettings to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AuthSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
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
      {String? quickLoginUserPhoneNumber,
      bool isQuickLoginOwner,
      String? activeUserId,
      String? activeSalonId,
      bool isSwitchUserEnable,
      Map<String, UserToken> loggedUserData});
}

/// @nodoc
class _$AuthSettingsCopyWithImpl<$Res, $Val extends AuthSettings>
    implements $AuthSettingsCopyWith<$Res> {
  _$AuthSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AuthSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? quickLoginUserPhoneNumber = freezed,
    Object? isQuickLoginOwner = null,
    Object? activeUserId = freezed,
    Object? activeSalonId = freezed,
    Object? isSwitchUserEnable = null,
    Object? loggedUserData = null,
  }) {
    return _then(_value.copyWith(
      quickLoginUserPhoneNumber: freezed == quickLoginUserPhoneNumber
          ? _value.quickLoginUserPhoneNumber
          : quickLoginUserPhoneNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      isQuickLoginOwner: null == isQuickLoginOwner
          ? _value.isQuickLoginOwner
          : isQuickLoginOwner // ignore: cast_nullable_to_non_nullable
              as bool,
      activeUserId: freezed == activeUserId
          ? _value.activeUserId
          : activeUserId // ignore: cast_nullable_to_non_nullable
              as String?,
      activeSalonId: freezed == activeSalonId
          ? _value.activeSalonId
          : activeSalonId // ignore: cast_nullable_to_non_nullable
              as String?,
      isSwitchUserEnable: null == isSwitchUserEnable
          ? _value.isSwitchUserEnable
          : isSwitchUserEnable // ignore: cast_nullable_to_non_nullable
              as bool,
      loggedUserData: null == loggedUserData
          ? _value.loggedUserData
          : loggedUserData // ignore: cast_nullable_to_non_nullable
              as Map<String, UserToken>,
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
      {String? quickLoginUserPhoneNumber,
      bool isQuickLoginOwner,
      String? activeUserId,
      String? activeSalonId,
      bool isSwitchUserEnable,
      Map<String, UserToken> loggedUserData});
}

/// @nodoc
class __$$AuthSettingsImplCopyWithImpl<$Res>
    extends _$AuthSettingsCopyWithImpl<$Res, _$AuthSettingsImpl>
    implements _$$AuthSettingsImplCopyWith<$Res> {
  __$$AuthSettingsImplCopyWithImpl(
      _$AuthSettingsImpl _value, $Res Function(_$AuthSettingsImpl) _then)
      : super(_value, _then);

  /// Create a copy of AuthSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? quickLoginUserPhoneNumber = freezed,
    Object? isQuickLoginOwner = null,
    Object? activeUserId = freezed,
    Object? activeSalonId = freezed,
    Object? isSwitchUserEnable = null,
    Object? loggedUserData = null,
  }) {
    return _then(_$AuthSettingsImpl(
      quickLoginUserPhoneNumber: freezed == quickLoginUserPhoneNumber
          ? _value.quickLoginUserPhoneNumber
          : quickLoginUserPhoneNumber // ignore: cast_nullable_to_non_nullable
              as String?,
      isQuickLoginOwner: null == isQuickLoginOwner
          ? _value.isQuickLoginOwner
          : isQuickLoginOwner // ignore: cast_nullable_to_non_nullable
              as bool,
      activeUserId: freezed == activeUserId
          ? _value.activeUserId
          : activeUserId // ignore: cast_nullable_to_non_nullable
              as String?,
      activeSalonId: freezed == activeSalonId
          ? _value.activeSalonId
          : activeSalonId // ignore: cast_nullable_to_non_nullable
              as String?,
      isSwitchUserEnable: null == isSwitchUserEnable
          ? _value.isSwitchUserEnable
          : isSwitchUserEnable // ignore: cast_nullable_to_non_nullable
              as bool,
      loggedUserData: null == loggedUserData
          ? _value.loggedUserData
          : loggedUserData // ignore: cast_nullable_to_non_nullable
              as Map<String, UserToken>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AuthSettingsImpl extends _AuthSettings {
  _$AuthSettingsImpl(
      {this.quickLoginUserPhoneNumber,
      this.isQuickLoginOwner = false,
      this.activeUserId,
      this.activeSalonId,
      this.isSwitchUserEnable = false,
      this.loggedUserData = const <String, UserToken>{}})
      : super._();

  factory _$AuthSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$AuthSettingsImplFromJson(json);

  /// The phone number of the user who enabled the quick login feature.
  @override
  String? quickLoginUserPhoneNumber;

  /// Is the user who enabled the quick login feature is the owner of the salon?
  @override
  @JsonKey()
  bool isQuickLoginOwner;

  /// The user who active on the device.
  @override
  String? activeUserId;

  /// The salon id of the active user.
  @override
  String? activeSalonId;

  /// Is switch user feature enabled on the device.
  @override
  @JsonKey()
  bool isSwitchUserEnable;

  /// The user who logged in to the device.
  /// key: user id,
  /// value: is Map<String, dynamic> of user data => {token, lastUpdated}}
  @override
  @JsonKey()
  Map<String, UserToken> loggedUserData;

  @override
  String toString() {
    return 'AuthSettings(quickLoginUserPhoneNumber: $quickLoginUserPhoneNumber, isQuickLoginOwner: $isQuickLoginOwner, activeUserId: $activeUserId, activeSalonId: $activeSalonId, isSwitchUserEnable: $isSwitchUserEnable, loggedUserData: $loggedUserData)';
  }

  /// Create a copy of AuthSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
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
      {String? quickLoginUserPhoneNumber,
      bool isQuickLoginOwner,
      String? activeUserId,
      String? activeSalonId,
      bool isSwitchUserEnable,
      Map<String, UserToken> loggedUserData}) = _$AuthSettingsImpl;
  _AuthSettings._() : super._();

  factory _AuthSettings.fromJson(Map<String, dynamic> json) =
      _$AuthSettingsImpl.fromJson;

  /// The phone number of the user who enabled the quick login feature.
  @override
  String? get quickLoginUserPhoneNumber;

  /// The phone number of the user who enabled the quick login feature.
  set quickLoginUserPhoneNumber(String? value);

  /// Is the user who enabled the quick login feature is the owner of the salon?
  @override
  bool get isQuickLoginOwner;

  /// Is the user who enabled the quick login feature is the owner of the salon?
  set isQuickLoginOwner(bool value);

  /// The user who active on the device.
  @override
  String? get activeUserId;

  /// The user who active on the device.
  set activeUserId(String? value);

  /// The salon id of the active user.
  @override
  String? get activeSalonId;

  /// The salon id of the active user.
  set activeSalonId(String? value);

  /// Is switch user feature enabled on the device.
  @override
  bool get isSwitchUserEnable;

  /// Is switch user feature enabled on the device.
  set isSwitchUserEnable(bool value);

  /// The user who logged in to the device.
  /// key: user id,
  /// value: is Map<String, dynamic> of user data => {token, lastUpdated}}
  @override
  Map<String, UserToken> get loggedUserData;

  /// The user who logged in to the device.
  /// key: user id,
  /// value: is Map<String, dynamic> of user data => {token, lastUpdated}}
  set loggedUserData(Map<String, UserToken> value);

  /// Create a copy of AuthSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthSettingsImplCopyWith<_$AuthSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
