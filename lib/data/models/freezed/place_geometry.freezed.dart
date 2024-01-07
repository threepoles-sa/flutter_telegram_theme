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
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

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

  /// Country code top-level domain (ccTLD) of the country/region associated with the place.
  /// The country code is a two letter value.
  /// Example: SA
  String? get countryCode => throw _privateConstructorUsedError;

  /// Country code top-level domain (ccTLD) of the country/region associated with the place.
  /// The country code is a two letter value.
  /// Example: SA
  set countryCode(String? value) => throw _privateConstructorUsedError;
  String? get cityCode => throw _privateConstructorUsedError;
  set cityCode(String? value) => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  set address(String? value) => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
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
      String? address});
}

/// @nodoc
class _$PlaceGeometryCopyWithImpl<$Res, $Val extends PlaceGeometry>
    implements $PlaceGeometryCopyWith<$Res> {
  _$PlaceGeometryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? geohash = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? countryCode = freezed,
    Object? cityCode = freezed,
    Object? address = freezed,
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
      String? address});
}

/// @nodoc
class __$$PlaceGeometryImplCopyWithImpl<$Res>
    extends _$PlaceGeometryCopyWithImpl<$Res, _$PlaceGeometryImpl>
    implements _$$PlaceGeometryImplCopyWith<$Res> {
  __$$PlaceGeometryImplCopyWithImpl(
      _$PlaceGeometryImpl _value, $Res Function(_$PlaceGeometryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? geohash = null,
    Object? latitude = null,
    Object? longitude = null,
    Object? countryCode = freezed,
    Object? cityCode = freezed,
    Object? address = freezed,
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
      this.address})
      : super._();

  factory _$PlaceGeometryImpl.fromJson(Map<String, dynamic> json) =>
      _$$PlaceGeometryImplFromJson(json);

  @override
  String geohash;
  @override
  double latitude;
  @override
  double longitude;

  /// Country code top-level domain (ccTLD) of the country/region associated with the place.
  /// The country code is a two letter value.
  /// Example: SA
  @override
  String? countryCode;
  @override
  String? cityCode;
  @override
  String? address;

  @override
  String toString() {
    return 'PlaceGeometry(geohash: $geohash, latitude: $latitude, longitude: $longitude, countryCode: $countryCode, cityCode: $cityCode, address: $address)';
  }

  @JsonKey(ignore: true)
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
      String? address}) = _$PlaceGeometryImpl;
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
  @override

  /// Country code top-level domain (ccTLD) of the country/region associated with the place.
  /// The country code is a two letter value.
  /// Example: SA
  String? get countryCode;

  /// Country code top-level domain (ccTLD) of the country/region associated with the place.
  /// The country code is a two letter value.
  /// Example: SA
  set countryCode(String? value);
  @override
  String? get cityCode;
  set cityCode(String? value);
  @override
  String? get address;
  set address(String? value);
  @override
  @JsonKey(ignore: true)
  _$$PlaceGeometryImplCopyWith<_$PlaceGeometryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
