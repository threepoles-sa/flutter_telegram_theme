// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promo_resource.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PromoResource _$PromoResourceFromJson(Map<String, dynamic> json) =>
    PromoResource(
      path: json['path'] as String,
      actionType:
          $enumDecodeNullable(_$PromoActionTypeEnumMap, json['actionType']) ??
          PromoActionType.none,
      actionValue: json['actionValue'] as String?,
      title: json['title'] as String?,
      minAppVersion: json['minAppVersion'] as String?,
      maxAppVersion: json['maxAppVersion'] as String?,
      endsAt: json['endsAt'] == null
          ? null
          : DateTime.parse(json['endsAt'] as String),
      userRoles: (json['userRoles'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      salonStatuses: (json['salonStatuses'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      subscriptionRequired: json['subscriptionRequired'] as bool?,
      showPermissions: (json['showPermissions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      interactPermissions: (json['interactPermissions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$PromoResourceToJson(PromoResource instance) =>
    <String, dynamic>{
      'path': instance.path,
      'actionType': _$PromoActionTypeEnumMap[instance.actionType]!,
      'actionValue': instance.actionValue,
      'title': instance.title,
      'minAppVersion': instance.minAppVersion,
      'maxAppVersion': instance.maxAppVersion,
      'endsAt': instance.endsAt?.toIso8601String(),
      'userRoles': instance.userRoles,
      'salonStatuses': instance.salonStatuses,
      'subscriptionRequired': instance.subscriptionRequired,
      'showPermissions': instance.showPermissions,
      'interactPermissions': instance.interactPermissions,
    };

const _$PromoActionTypeEnumMap = {
  PromoActionType.none: 'none',
  PromoActionType.internal: 'internal',
  PromoActionType.external: 'external',
};
