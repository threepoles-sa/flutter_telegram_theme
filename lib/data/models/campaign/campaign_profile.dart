import 'package:freezed_annotation/freezed_annotation.dart';

part '../freezed/campaign/campaign_profile.freezed.dart';
part 'campaign_profile.g.dart';

/// Defines the available campaign types with associated numeric value.
@JsonEnum(alwaysCreate: true)
enum CampaignType {
  /// 100% discount campaign, typically for premium customers.
  @JsonValue(100)
  premium(100, 30),

  /// 50% discount campaign, typically for standard customers.
  @JsonValue(50)
  standard(50, 15),

  /// 25% discount campaign, typically for basic customers.
  @JsonValue(25)
  basic(25, 10);

  final int discountPercentage;
  final double maxDiscountAmount;

  const CampaignType(this.discountPercentage, this.maxDiscountAmount);
}

@freezed
abstract class CampaignProfile with _$CampaignProfile {
  const factory CampaignProfile({
    required bool enabled,
    required CampaignType type,
    required Duration remainingTime,
    required Duration totalDuration,
  }) = _CampaignProfile;

  factory CampaignProfile.fromJson(Map<String, dynamic> json) =>
      _$CampaignProfileFromJson(json);
}
