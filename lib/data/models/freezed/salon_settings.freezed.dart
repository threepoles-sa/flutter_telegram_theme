// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../salon_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SalonSettings {
  bool get isAvailable => throw _privateConstructorUsedError;
  bool get enableBookWithoutService => throw _privateConstructorUsedError;
  bool get autoCheckTax => throw _privateConstructorUsedError;
  double get tax => throw _privateConstructorUsedError;
  ServicesOrderOption get servicesOrderOption =>
      throw _privateConstructorUsedError;

  /// Create a copy of SalonSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SalonSettingsCopyWith<SalonSettings> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SalonSettingsCopyWith<$Res> {
  factory $SalonSettingsCopyWith(
          SalonSettings value, $Res Function(SalonSettings) then) =
      _$SalonSettingsCopyWithImpl<$Res, SalonSettings>;
  @useResult
  $Res call(
      {bool isAvailable,
      bool enableBookWithoutService,
      bool autoCheckTax,
      double tax,
      ServicesOrderOption servicesOrderOption});
}

/// @nodoc
class _$SalonSettingsCopyWithImpl<$Res, $Val extends SalonSettings>
    implements $SalonSettingsCopyWith<$Res> {
  _$SalonSettingsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SalonSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isAvailable = null,
    Object? enableBookWithoutService = null,
    Object? autoCheckTax = null,
    Object? tax = null,
    Object? servicesOrderOption = null,
  }) {
    return _then(_value.copyWith(
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      enableBookWithoutService: null == enableBookWithoutService
          ? _value.enableBookWithoutService
          : enableBookWithoutService // ignore: cast_nullable_to_non_nullable
              as bool,
      autoCheckTax: null == autoCheckTax
          ? _value.autoCheckTax
          : autoCheckTax // ignore: cast_nullable_to_non_nullable
              as bool,
      tax: null == tax
          ? _value.tax
          : tax // ignore: cast_nullable_to_non_nullable
              as double,
      servicesOrderOption: null == servicesOrderOption
          ? _value.servicesOrderOption
          : servicesOrderOption // ignore: cast_nullable_to_non_nullable
              as ServicesOrderOption,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SalonSettingsImplCopyWith<$Res>
    implements $SalonSettingsCopyWith<$Res> {
  factory _$$SalonSettingsImplCopyWith(
          _$SalonSettingsImpl value, $Res Function(_$SalonSettingsImpl) then) =
      __$$SalonSettingsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isAvailable,
      bool enableBookWithoutService,
      bool autoCheckTax,
      double tax,
      ServicesOrderOption servicesOrderOption});
}

/// @nodoc
class __$$SalonSettingsImplCopyWithImpl<$Res>
    extends _$SalonSettingsCopyWithImpl<$Res, _$SalonSettingsImpl>
    implements _$$SalonSettingsImplCopyWith<$Res> {
  __$$SalonSettingsImplCopyWithImpl(
      _$SalonSettingsImpl _value, $Res Function(_$SalonSettingsImpl) _then)
      : super(_value, _then);

  /// Create a copy of SalonSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isAvailable = null,
    Object? enableBookWithoutService = null,
    Object? autoCheckTax = null,
    Object? tax = null,
    Object? servicesOrderOption = null,
  }) {
    return _then(_$SalonSettingsImpl(
      isAvailable: null == isAvailable
          ? _value.isAvailable
          : isAvailable // ignore: cast_nullable_to_non_nullable
              as bool,
      enableBookWithoutService: null == enableBookWithoutService
          ? _value.enableBookWithoutService
          : enableBookWithoutService // ignore: cast_nullable_to_non_nullable
              as bool,
      autoCheckTax: null == autoCheckTax
          ? _value.autoCheckTax
          : autoCheckTax // ignore: cast_nullable_to_non_nullable
              as bool,
      tax: null == tax
          ? _value.tax
          : tax // ignore: cast_nullable_to_non_nullable
              as double,
      servicesOrderOption: null == servicesOrderOption
          ? _value.servicesOrderOption
          : servicesOrderOption // ignore: cast_nullable_to_non_nullable
              as ServicesOrderOption,
    ));
  }
}

/// @nodoc

class _$SalonSettingsImpl extends _SalonSettings {
  const _$SalonSettingsImpl(
      {this.isAvailable = true,
      this.enableBookWithoutService = false,
      this.autoCheckTax = false,
      this.tax = 0,
      this.servicesOrderOption = ServicesOrderOption.mostSelling})
      : super._();

  @override
  @JsonKey()
  final bool isAvailable;
  @override
  @JsonKey()
  final bool enableBookWithoutService;
  @override
  @JsonKey()
  final bool autoCheckTax;
  @override
  @JsonKey()
  final double tax;
  @override
  @JsonKey()
  final ServicesOrderOption servicesOrderOption;

  @override
  String toString() {
    return 'SalonSettings(isAvailable: $isAvailable, enableBookWithoutService: $enableBookWithoutService, autoCheckTax: $autoCheckTax, tax: $tax, servicesOrderOption: $servicesOrderOption)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SalonSettingsImpl &&
            (identical(other.isAvailable, isAvailable) ||
                other.isAvailable == isAvailable) &&
            (identical(
                    other.enableBookWithoutService, enableBookWithoutService) ||
                other.enableBookWithoutService == enableBookWithoutService) &&
            (identical(other.autoCheckTax, autoCheckTax) ||
                other.autoCheckTax == autoCheckTax) &&
            (identical(other.tax, tax) || other.tax == tax) &&
            (identical(other.servicesOrderOption, servicesOrderOption) ||
                other.servicesOrderOption == servicesOrderOption));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isAvailable,
      enableBookWithoutService, autoCheckTax, tax, servicesOrderOption);

  /// Create a copy of SalonSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SalonSettingsImplCopyWith<_$SalonSettingsImpl> get copyWith =>
      __$$SalonSettingsImplCopyWithImpl<_$SalonSettingsImpl>(this, _$identity);
}

abstract class _SalonSettings extends SalonSettings {
  const factory _SalonSettings(
      {final bool isAvailable,
      final bool enableBookWithoutService,
      final bool autoCheckTax,
      final double tax,
      final ServicesOrderOption servicesOrderOption}) = _$SalonSettingsImpl;
  const _SalonSettings._() : super._();

  @override
  bool get isAvailable;
  @override
  bool get enableBookWithoutService;
  @override
  bool get autoCheckTax;
  @override
  double get tax;
  @override
  ServicesOrderOption get servicesOrderOption;

  /// Create a copy of SalonSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SalonSettingsImplCopyWith<_$SalonSettingsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
