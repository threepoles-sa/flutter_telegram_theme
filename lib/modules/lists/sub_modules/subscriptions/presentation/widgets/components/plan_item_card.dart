import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/most_popular_flag.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/plan_benefit_item.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/price_text.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

class PlanItemCard extends StatelessWidget {
  final SubscriptionModel subscriptionModel;

  const PlanItemCard({
    required this.subscriptionModel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              borderRadius: kDefaultRadius,
              color: theme.colorScheme.surface,
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.all(
              20,
            ),
            child: Column(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    // Duration
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.schedule_rounded,
                          color: theme.colorScheme.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${subscriptionModel.months} ${subscriptionModel.months > 10 ? LocaleKeys.month.tr() : LocaleKeys.months_single.tr()}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    // Save percentage
                    Skeleton.shade(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(kRadius),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.local_offer_rounded,
                              color: theme.colorScheme.onPrimary,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${LocaleKeys.save.tr()} ${subscriptionModel.savePercent.toInt()}%',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Price section
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: PriceText(
                      subscriptionModel: subscriptionModel,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Benefits section header
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.star_rounded,
                      color: theme.colorScheme.primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        LocaleKeys.premium_benefits_header.tr(),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    // Benefits count
                    if (subscriptionModel.benefits.length > 4)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(kRadius),
                        ),
                        child: Text(
                          '${subscriptionModel.benefits.length}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Benefits list
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: subscriptionModel.benefits.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) =>
                        PlanBenefitItem(
                      benefit: subscriptionModel.benefits[index],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (subscriptionModel.mostPopular)
            // Most popular flag
            const Positioned(
              top: -8,
              left: 0,
              right: 0,
              child: MostPopularFlag(),
            ),
        ],
      ),
    );
  }
}
