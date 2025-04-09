// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stage_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

StageSettings _$StageSettingsFromJson(Map<String, dynamic> json) {
  return _StageSettings.fromJson(json);
}

/// @nodoc
mixin _$StageSettings {
  Map<String, double> get countriesTax => throw _privateConstructorUsedError;

  /// Serializes this StageSettings to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of StageSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StageSettingsCopyWith<StageSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StageSettingsCopyWith<$Res> {
  factory $StageSettingsCopyWith(
          StageSettings value, $Res Function(StageSettings) then) =
      _$StageSettingsCopyWithImpl<$Res, StageSettings>;
  @useResult
  $Res call({Map<String, double> countriesTax});
}

/// @nodoc
class _$StageSettingsCopyWithImpl<$Res, $Val extends StageSettings>
    implements $StageSettingsCopyWith<$Res> {
  _$StageSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StageSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? countriesTax = null,
  }) {
    return _then(_value.copyWith(
      countriesTax: null == countriesTax
          ? _value.countriesTax
          : countriesTax // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$StageSettingsImplCopyWith<$Res>
    implements $StageSettingsCopyWith<$Res> {
  factory _$$StageSettingsImplCopyWith(
          _$StageSettingsImpl value, $Res Function(_$StageSettingsImpl) then) =
      __$$StageSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Map<String, double> countriesTax});
}

/// @nodoc
class __$$StageSettingsImplCopyWithImpl<$Res>
    extends _$StageSettingsCopyWithImpl<$Res, _$StageSettingsImpl>
    implements _$$StageSettingsImplCopyWith<$Res> {
  __$$StageSettingsImplCopyWithImpl(
      _$StageSettingsImpl _value, $Res Function(_$StageSettingsImpl) _then)
      : super(_value, _then);

  /// Create a copy of StageSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? countriesTax = null,
  }) {
    return _then(_$StageSettingsImpl(
      countriesTax: null == countriesTax
          ? _value._countriesTax
          : countriesTax // ignore: cast_nullable_to_non_nullable
              as Map<String, double>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$StageSettingsImpl implements _StageSettings {
  const _$StageSettingsImpl(
      {final Map<String, double> countriesTax = const <String, double>{}})
      : _countriesTax = countriesTax;

  factory _$StageSettingsImpl.fromJson(Map<String, dynamic> json) =>
      _$$StageSettingsImplFromJson(json);

  final Map<String, double> _countriesTax;
  @override
  @JsonKey()
  Map<String, double> get countriesTax {
    if (_countriesTax is EqualUnmodifiableMapView) return _countriesTax;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_countriesTax);
  }

  @override
  String toString() {
    return 'StageSettings(countriesTax: $countriesTax)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StageSettingsImpl &&
            const DeepCollectionEquality()
                .equals(other._countriesTax, _countriesTax));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_countriesTax));

  /// Create a copy of StageSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StageSettingsImplCopyWith<_$StageSettingsImpl> get copyWith =>
      __$$StageSettingsImplCopyWithImpl<_$StageSettingsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$StageSettingsImplToJson(
      this,
    );
  }
}

abstract class _StageSettings implements StageSettings {
  const factory _StageSettings({final Map<String, double> countriesTax}) =
      _$StageSettingsImpl;

  factory _StageSettings.fromJson(Map<String, dynamic> json) =
      _$StageSettingsImpl.fromJson;

  @override
  Map<String, double> get countriesTax;

  /// Create a copy of StageSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StageSettingsImplCopyWith<_$StageSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
