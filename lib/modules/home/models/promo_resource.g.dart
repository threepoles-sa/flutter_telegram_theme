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
      'showPermissions': instance.showPermissions,
      'interactPermissions': instance.interactPermissions,
    };

const _$PromoActionTypeEnumMap = {
  PromoActionType.none: 'none',
  PromoActionType.internal: 'internal',
  PromoActionType.external: 'external',
};
