// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_geometry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$_PlaceGeometry _$$_PlaceGeometryFromJson(Map<String, dynamic> json) =>
    _$_PlaceGeometry(
      geohash: json['geohash'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
    );

Map<String, dynamic> _$$_PlaceGeometryToJson(_$_PlaceGeometry instance) =>
    <String, dynamic>{
      'geohash': instance.geohash,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'address': instance.address,
    };
