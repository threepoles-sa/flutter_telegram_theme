// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'campaign_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CampaignStats _$CampaignStatsFromJson(Map<String, dynamic> json) =>
    _CampaignStats(
      visitsCount: (json['customer_visits'] as num).toInt(),
      bookingsCount: (json['campaign_orders_count'] as num).toInt(),
      revenueTotal: (json['campaign_orders_total_amount'] as num).toDouble(),
    );

Map<String, dynamic> _$CampaignStatsToJson(_CampaignStats instance) =>
    <String, dynamic>{
      'customer_visits': instance.visitsCount,
      'campaign_orders_count': instance.bookingsCount,
      'campaign_orders_total_amount': instance.revenueTotal,
    };
