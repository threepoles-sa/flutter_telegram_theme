import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/modules/campaign/widgets/campaign_type_card.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CampaignLoadingSkeleton extends StatelessWidget {
  const CampaignLoadingSkeleton({super.key, required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Banner placeholder
          ClipRRect(
            borderRadius: kDefaultRadius,
            child: Container(
              width: double.infinity,
              height: 140,
              color: Colors.white,
            ),
          ),
          kGap10,

          // Description text placeholders
          Container(width: double.infinity, height: 16, color: Colors.white),
          kGap5,
          Container(width: 200, height: 16, color: Colors.white),
          kGap20,

          // Progress duration title
          Container(width: 120, height: 22, color: Colors.white),
          kGap8,

          // Progress bar
          Container(
            width: double.infinity,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          kGap20,

          // "Choose discount type" title
          Container(width: 160, height: 22, color: Colors.white),
          kGap10,

          // Campaign card placeholders: premium full-width, then 2 small side-by-side
          CampaignTypeCard(
            isSmall: false,
            type: CampaignType.premium,
            currency: currency,
            isSelected: false,
          ),
          const Gap(12),

          Row(
            spacing: 12,
            children: <Widget>[
              Flexible(
                child: CampaignTypeCard(
                  isSmall: true,
                  type: CampaignType.basic,
                  currency: currency,
                  isSelected: false,
                ),
              ),
              Flexible(
                child: CampaignTypeCard(
                  isSmall: true,
                  type: CampaignType.standard,
                  currency: currency,
                  isSelected: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
