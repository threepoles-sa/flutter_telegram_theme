// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'specialist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SpecialistImpl _$$SpecialistImplFromJson(Map<String, dynamic> json) =>
    _$SpecialistImpl(
      name: json['name'] as String,
      id: json['id'] as String,
      nationality: json['nationality'] as String,
      avgWaitTime: json['avgWaitTime'] as int,
      phoneNumber: json['phoneNumber'] as String,
      active: json['active'] as bool,
      salonId: json['salonId'] as String,
      imageUrl: json['imageUrl'] as String?,
    );

Map<String, dynamic> _$$SpecialistImplToJson(_$SpecialistImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'id': instance.id,
      'nationality': instance.nationality,
      'avgWaitTime': instance.avgWaitTime,
      'phoneNumber': instance.phoneNumber,
      'active': instance.active,
      'salonId': instance.salonId,
      'imageUrl': instance.imageUrl,
    };
