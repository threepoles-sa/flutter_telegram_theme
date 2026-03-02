import 'package:freezed_annotation/freezed_annotation.dart';

part '../freezed/reports/campaign_stats.freezed.dart';
part 'campaign_stats.g.dart';

@freezed
abstract class CampaignStats with _$CampaignStats {
  const factory CampaignStats({
    required int visitsCount,
    required int bookingsCount,
    required double revenueTotal,
  }) = _CampaignStats;

  factory CampaignStats.fromJson(Map<String, dynamic> json) =>
      _$CampaignStatsFromJson(json);
}
