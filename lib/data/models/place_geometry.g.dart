// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_geometry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PlaceGeometryImpl _$$PlaceGeometryImplFromJson(Map<String, dynamic> json) =>
    _$PlaceGeometryImpl(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
    );

Map<String, dynamic> _$$PlaceGeometryImplToJson(_$PlaceGeometryImpl instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'address': instance.address,
    };
