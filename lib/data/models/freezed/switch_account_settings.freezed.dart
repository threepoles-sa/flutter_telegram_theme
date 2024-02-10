// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../switch_account_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SwitchAccountSettings _$SwitchAccountSettingsFromJson(
    Map<String, dynamic> json) {
  return _SwitchAccountSettings.fromJson(json);
}

/// @nodoc
mixin _$SwitchAccountSettings {
  String get mainAccountId => throw _privateConstructorUsedError;
  bool get isMainAccountSpecialist => throw _privateConstructorUsedError;
  String? get switchedAccountId => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SwitchAccountSettingsCopyWith<SwitchAccountSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SwitchAccountSettingsCopyWith<$Res> {
  factory $SwitchAccountSettingsCopyWith(SwitchAccountSettings value,
          $Res Function(SwitchAccountSettings) then) =
      _$SwitchAccountSettingsCopyWithImpl<$Res, SwitchAccountSettings>;
  @useResult
  $Res call(
      {String mainAccountId,
      bool isMainAccountSpecialist,
      String? switchedAccountId});
}

/// @nodoc
class _$SwitchAccountSettingsCopyWithImpl<$Res,
        $Val extends SwitchAccountSettings>
    implements $SwitchAccountSettingsCopyWith<$Res> {
  _$SwitchAccountSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mainAccountId = null,
    Object? isMainAccountSpecialist = null,
    Object? switchedAccountId = freezed,
  }) {
    return _then(_value.copyWith(
      mainAccountId: null == mainAccountId
          ? _value.mainAccountId
          : mainAccountId // ignore: cast_nullable_to_non_nullable
              as String,
      isMainAccountSpecialist: null == isMainAccountSpecialist
          ? _value.isMainAccountSpecialist
          : isMainAccountSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      switchedAccountId: freezed == switchedAccountId
          ? _value.switchedAccountId
          : switchedAccountId // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SwitchAccountSettingsImplCopyWith<$Res>
    implements $SwitchAccountSettingsCopyWith<$Res> {
  factory _$$SwitchAccountSettingsImplCopyWith(
          _$SwitchAccountSettingsImpl value,
          $Res Function(_$SwitchAccountSettingsImpl) then) =
      __$$SwitchAccountSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String mainAccountId,
      bool isMainAccountSpecialist,
      String? switchedAccountId});
}

/// @nodoc
class __$$SwitchAccountSettingsImplCopyWithImpl<$Res>
    extends _$SwitchAccountSettingsCopyWithImpl<$Res,
        _$SwitchAccountSettingsImpl>
    implements _$$SwitchAccountSettingsImplCopyWith<$Res> {
  __$$SwitchAccountSettingsImplCopyWithImpl(_$SwitchAccountSettingsImpl _value,
      $Res Function(_$SwitchAccountSettingsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mainAccountId = null,
    Object? isMainAccountSpecialist = null,
    Object? switchedAccountId = freezed,
  }) {
    return _then(_$SwitchAccountSettingsImpl(
      mainAccountId: null == mainAccountId
          ? _value.mainAccountId
          : mainAccountId // ignore: cast_nullable_to_non_nullable
              as String,
      isMainAccountSpecialist: null == isMainAccountSpecialist
          ? _value.isMainAccountSpecialist
          : isMainAccountSpecialist // ignore: cast_nullable_to_non_nullable
              as bool,
      switchedAccountId: freezed == switchedAccountId
          ? _value.switchedAccountId
          : switchedAccountId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SwitchAccountSettingsImpl implements _SwitchAccountSettings {
  const _$SwitchAccountSettingsImpl(
      {required this.mainAccountId,
      required this.isMainAccountSpecialist,
      required this.switchedAccountId});

  factory _$SwitchAccountSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$SwitchAccountSettingsImplFromJson(json);

  @override
  final String mainAccountId;
  @override
  final bool isMainAccountSpecialist;
  @override
  final String? switchedAccountId;

  @override
  String toString() {
    return 'SwitchAccountSettings(mainAccountId: $mainAccountId, isMainAccountSpecialist: $isMainAccountSpecialist, switchedAccountId: $switchedAccountId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SwitchAccountSettingsImpl &&
            (identical(other.mainAccountId, mainAccountId) ||
                other.mainAccountId == mainAccountId) &&
            (identical(
                    other.isMainAccountSpecialist, isMainAccountSpecialist) ||
                other.isMainAccountSpecialist == isMainAccountSpecialist) &&
            (identical(other.switchedAccountId, switchedAccountId) ||
                other.switchedAccountId == switchedAccountId));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, mainAccountId, isMainAccountSpecialist, switchedAccountId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SwitchAccountSettingsImplCopyWith<_$SwitchAccountSettingsImpl>
      get copyWith => __$$SwitchAccountSettingsImplCopyWithImpl<
          _$SwitchAccountSettingsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SwitchAccountSettingsImplToJson(
      this,
    );
  }
}

abstract class _SwitchAccountSettings implements SwitchAccountSettings {
  const factory _SwitchAccountSettings(
      {required final String mainAccountId,
      required final bool isMainAccountSpecialist,
      required final String? switchedAccountId}) = _$SwitchAccountSettingsImpl;

  factory _SwitchAccountSettings.fromJson(Map<String, dynamic> json) =
      _$SwitchAccountSettingsImpl.fromJson;

  @override
  String get mainAccountId;
  @override
  bool get isMainAccountSpecialist;
  @override
  String? get switchedAccountId;
  @override
  @JsonKey(ignore: true)
  _$$SwitchAccountSettingsImplCopyWith<_$SwitchAccountSettingsImpl>
      get copyWith => throw _privateConstructorUsedError;
}
