// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'salon.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Salon _$SalonFromJson(Map<String, dynamic> json) => Salon(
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
      status: $enumDecodeNullable(_$SalonStatusEnumMap, json['status']) ??
          SalonStatus.active,
      placeGeometry: json['placeGeometry'] == null
          ? null
          : PlaceGeometry.fromJson(
              json['placeGeometry'] as Map<String, dynamic>,
            ),
      id: json['id'] as String?,
      imagePath: json['imagePath'] as String?,
      commercialRegisterUrl: json['commercialRegisterUrl'] as String?,
      email: json['email'] as String?,
      subscription: json['subscription'] == null
          ? null
          : SubscriptionRecord.fromJson(
              json['subscription'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$SalonToJson(Salon instance) => <String, dynamic>{
      'id': instance.id,
      'status': _$SalonStatusEnumMap[instance.status]!,
      'email': instance.email,
      'name': instance.name,
      'imagePath': instance.imagePath,
      'commercialRegisterUrl': instance.commercialRegisterUrl,
      'placeGeometry': instance.placeGeometry,
      'specialists': instance.specialists,
      'services': instance.services,
      'servicesPackages': instance.servicesPackages,
      'weekDays': instance.weekDays,
      'subscription': instance.subscription,
    };

const Map<SalonStatus, String> _$SalonStatusEnumMap = <SalonStatus, String>{
  SalonStatus.active: 'active',
  SalonStatus.suspended: 'suspended',
  SalonStatus.subscriptionExpired: 'subscriptionExpired',
  SalonStatus.demo: 'demo',
};
