// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../place_geometry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

PlaceGeometry _$PlaceGeometryFromJson(Map<String, dynamic> json) {
  return _PlaceGeometry.fromJson(json);
}

/// @nodoc
mixin _$PlaceGeometry {
  String get geohash => throw _privateConstructorUsedError;
  set geohash(String value) => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  set latitude(double value) => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;
  set longitude(double value) => throw _privateConstructorUsedError;

  /// The country code is a two letter value.
  /// Example: SA
  String? get countryCode => throw _privateConstructorUsedError;

  /// The country code is a two letter value.
  /// Example: SA
  set countryCode(String? value) => throw _privateConstructorUsedError;

  /// The name of the city.
  /// Example: Riyadh
  String? get cityCode => throw _privateConstructorUsedError;

  /// The name of the city.
  /// Example: Riyadh
  set cityCode(String? value) => throw _privateConstructorUsedError;

  /// The address in the language of the user device locale.
  String? get address => throw _privateConstructorUsedError;

  /// The address in the language of the user device locale.
  set address(String? value) => throw _privateConstructorUsedError;

  /// The address in Arabic. It is used to send place geometry to the server.
  String? get addressAr => throw _privateConstructorUsedError;

  /// The address in Arabic. It is used to send place geometry to the server.
  set addressAr(String? value) => throw _privateConstructorUsedError;

  /// Serializes this PlaceGeometry to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PlaceGeometry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PlaceGeometryCopyWith<PlaceGeometry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PlaceGeometryCopyWith<$Res> {
  factory $PlaceGeometryCopyWith(
          PlaceGeometry value, $Res Function(PlaceGeometry) then) =
      _$PlaceGeometryCopyWithImpl<$Res, PlaceGeometry>;
  @useResult
  $Res call(
      {String geohash,
      double latitude,
      double longitude,
      String? countryCode,
      String? cityCode,
      String? address,
      String? addressAr});
}

/// @nodoc
class _$PlaceGeometryCopyWithImpl<$Res, $Val extends PlaceGeometry>
    implements $PlaceGeometryCopyWith<$Res> {
  _$PlaceGeometryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PlaceGeometry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? geohash = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? countryCode = freezed,
    Object? cityCode = freezed,
    Object? address = freezed,
    Object? addressAr = freezed,
  }) {
    return _then(_value.copyWith(
      geohash: null == geohash
          ? _value.geohash
          : geohash // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      countryCode: freezed == countryCode
          ? _value.countryCode
          : countryCode // ignore: cast_nullable_to_non_nullable
              as String?,
      cityCode: freezed == cityCode
          ? _value.cityCode
          : cityCode // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      addressAr: freezed == addressAr
          ? _value.addressAr
          : addressAr // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$PlaceGeometryImplCopyWith<$Res>
    implements $PlaceGeometryCopyWith<$Res> {
  factory _$$PlaceGeometryImplCopyWith(
          _$PlaceGeometryImpl value, $Res Function(_$PlaceGeometryImpl) then) =
      __$$PlaceGeometryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String geohash,
      double latitude,
      double longitude,
      String? countryCode,
      String? cityCode,
      String? address,
      String? addressAr});
}

/// @nodoc
class __$$PlaceGeometryImplCopyWithImpl<$Res>
    extends _$PlaceGeometryCopyWithImpl<$Res, _$PlaceGeometryImpl>
    implements _$$PlaceGeometryImplCopyWith<$Res> {
  __$$PlaceGeometryImplCopyWithImpl(
      _$PlaceGeometryImpl _value, $Res Function(_$PlaceGeometryImpl) _then)
      : super(_value, _then);

  /// Create a copy of PlaceGeometry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? geohash = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? countryCode = freezed,
    Object? cityCode = freezed,
    Object? address = freezed,
    Object? addressAr = freezed,
  }) {
    return _then(_$PlaceGeometryImpl(
      geohash: null == geohash
          ? _value.geohash
          : geohash // ignore: cast_nullable_to_non_nullable
              as String,
      latitude: null == latitude
          ? _value.latitude
          : latitude // ignore: cast_nullable_to_non_nullable
              as double,
      longitude: null == longitude
          ? _value.longitude
          : longitude // ignore: cast_nullable_to_non_nullable
              as double,
      countryCode: freezed == countryCode
          ? _value.countryCode
          : countryCode // ignore: cast_nullable_to_non_nullable
              as String?,
      cityCode: freezed == cityCode
          ? _value.cityCode
          : cityCode // ignore: cast_nullable_to_non_nullable
              as String?,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      addressAr: freezed == addressAr
          ? _value.addressAr
          : addressAr // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$PlaceGeometryImpl extends _PlaceGeometry {
  _$PlaceGeometryImpl(
      {required this.geohash,
      required this.latitude,
      required this.longitude,
      this.countryCode,
      this.cityCode,
      this.address,
      this.addressAr})
      : super._();

  factory _$PlaceGeometryImpl.fromJson(Map<String, dynamic> json) =>
      _$$PlaceGeometryImplFromJson(json);

  @override
  String geohash;
  @override
  double latitude;
  @override
  double longitude;

  /// The country code is a two letter value.
  /// Example: SA
  @override
  String? countryCode;

  /// The name of the city.
  /// Example: Riyadh
  @override
  String? cityCode;

  /// The address in the language of the user device locale.
  @override
  String? address;

  /// The address in Arabic. It is used to send place geometry to the server.
  @override
  String? addressAr;

  @override
  String toString() {
    return 'PlaceGeometry(geohash: $geohash, latitude: $latitude, longitude: $longitude, countryCode: $countryCode, cityCode: $cityCode, address: $address, addressAr: $addressAr)';
  }

  /// Create a copy of PlaceGeometry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PlaceGeometryImplCopyWith<_$PlaceGeometryImpl> get copyWith =>
      __$$PlaceGeometryImplCopyWithImpl<_$PlaceGeometryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PlaceGeometryImplToJson(
      this,
    );
  }
}

abstract class _PlaceGeometry extends PlaceGeometry {
  factory _PlaceGeometry(
      {required String geohash,
      required double latitude,
      required double longitude,
      String? countryCode,
      String? cityCode,
      String? address,
      String? addressAr}) = _$PlaceGeometryImpl;
  _PlaceGeometry._() : super._();

  factory _PlaceGeometry.fromJson(Map<String, dynamic> json) =
      _$PlaceGeometryImpl.fromJson;

  @override
  String get geohash;
  set geohash(String value);
  @override
  double get latitude;
  set latitude(double value);
  @override
  double get longitude;
  set longitude(double value);

  /// The country code is a two letter value.
  /// Example: SA
  @override
  String? get countryCode;

  /// The country code is a two letter value.
  /// Example: SA
  set countryCode(String? value);

  /// The name of the city.
  /// Example: Riyadh
  @override
  String? get cityCode;

  /// The name of the city.
  /// Example: Riyadh
  set cityCode(String? value);

  /// The address in the language of the user device locale.
  @override
  String? get address;

  /// The address in the language of the user device locale.
  set address(String? value);

  /// The address in Arabic. It is used to send place geometry to the server.
  @override
  String? get addressAr;

  /// The address in Arabic. It is used to send place geometry to the server.
  set addressAr(String? value);

  /// Create a copy of PlaceGeometry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PlaceGeometryImplCopyWith<_$PlaceGeometryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
