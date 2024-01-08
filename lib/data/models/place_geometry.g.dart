// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_geometry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PlaceGeometryImpl _$$PlaceGeometryImplFromJson(Map<String, dynamic> json) =>
    _$PlaceGeometryImpl(
      geohash: json['geohash'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      countryCode: json['countryCode'] as String?,
      cityCode: json['cityCode'] as String?,
      address: json['address'] as String?,
      addressAr: json['addressAr'] as String?,
    );

Map<String, dynamic> _$$PlaceGeometryImplToJson(_$PlaceGeometryImpl instance) =>
    <String, dynamic>{
      'geohash': instance.geohash,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'countryCode': instance.countryCode,
      'cityCode': instance.cityCode,
      'address': instance.address,
      'addressAr': instance.addressAr,
    };
