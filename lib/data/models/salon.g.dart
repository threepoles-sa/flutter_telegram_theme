// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salon.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SalonImpl _$$SalonImplFromJson(Map<String, dynamic> json) => _$SalonImpl(
      name: json['name'] as String,
      specialists: (json['specialists'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      services:
          (json['services'] as List<dynamic>).map((e) => e as String).toList(),
      servicesPackages: (json['servicesPackages'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      weekDays: (json['weekDays'] as List<dynamic>)
          .map((e) => WeekDay.fromJson(e as String))
          .toList(),
      id: json['id'] as String?,
      status: $enumDecodeNullable(_$SalonStatusEnumMap, json['status']) ??
          SalonStatus.demo,
      imagePath: json['imagePath'] as String?,
      commercialRegisterUrl: json['commercialRegisterUrl'] as String?,
      placeGeometry: json['placeGeometry'] == null
          ? null
          : PlaceGeometry.fromJson(
              json['placeGeometry'] as Map<String, dynamic>),
      subscription: json['subscription'] == null
          ? null
          : SubscriptionRecord.fromJson(
              json['subscription'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$SalonImplToJson(_$SalonImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'specialists': instance.specialists,
      'services': instance.services,
      'servicesPackages': instance.servicesPackages,
      'weekDays': instance.weekDays,
      'id': instance.id,
      'status': _$SalonStatusEnumMap[instance.status]!,
      'imagePath': instance.imagePath,
      'commercialRegisterUrl': instance.commercialRegisterUrl,
      'placeGeometry': instance.placeGeometry,
      'subscription': instance.subscription,
    };

const _$SalonStatusEnumMap = {
  SalonStatus.active: 'active',
  SalonStatus.suspended: 'suspended',
  SalonStatus.subscriptionExpired: 'subscriptionExpired',
  SalonStatus.demo: 'demo',
};
