// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CampaignStats _$CampaignStatsFromJson(Map<String, dynamic> json) =>
    _CampaignStats(
      visitsCount: (json['visitsCount'] as num).toInt(),
      bookingsCount: (json['bookingsCount'] as num).toInt(),
      revenueTotal: (json['revenueTotal'] as num).toDouble(),
    );

Map<String, dynamic> _$CampaignStatsToJson(_CampaignStats instance) =>
    <String, dynamic>{
      'visitsCount': instance.visitsCount,
      'bookingsCount': instance.bookingsCount,
      'revenueTotal': instance.revenueTotal,
    };
