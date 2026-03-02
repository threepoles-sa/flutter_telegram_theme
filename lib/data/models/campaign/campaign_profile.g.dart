// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CampaignProfile _$CampaignProfileFromJson(
  Map<String, dynamic> json,
) => _CampaignProfile(
  enabled: json['enabled'] as bool,
  type: $enumDecode(_$CampaignTypeEnumMap, json['type']),
  remainingTime: Duration(microseconds: (json['remainingTime'] as num).toInt()),
  totalDuration: Duration(microseconds: (json['totalDuration'] as num).toInt()),
);

Map<String, dynamic> _$CampaignProfileToJson(_CampaignProfile instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'type': _$CampaignTypeEnumMap[instance.type]!,
      'remainingTime': instance.remainingTime.inMicroseconds,
      'totalDuration': instance.totalDuration.inMicroseconds,
    };

const _$CampaignTypeEnumMap = {
  CampaignType.premium: 100,
  CampaignType.standard: 50,
  CampaignType.basic: 25,
};
