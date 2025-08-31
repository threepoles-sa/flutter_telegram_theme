import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/most_popular_flag.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/price_text.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

class PlanItemCard extends StatelessWidget {
  final SubscriptionModel subscriptionModel;
  final bool isSelected;

  const PlanItemCard({
    required this.subscriptionModel,
    required this.isSelected,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            borderRadius: kDefaultRadius,
            color: theme.colorScheme.surface,
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline.withValues(alpha: 0.1),
              width: 2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Row(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(Icons.access_time),
                      const SizedBox(width: 8),
                      Text(
                        '${subscriptionModel.months} ${subscriptionModel.months > 10 ? LocaleKeys.month.tr() : LocaleKeys.months_single.tr()}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Skeleton.shade(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${LocaleKeys.save.tr()} ${subscriptionModel.savePercent.toInt()} %',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              PriceText(
                subscriptionModel: subscriptionModel,
              ),
            ],
          ),
        ),
        if (subscriptionModel.mostPopular)
          const Positioned(
            top: -14,
            left: 0,
            right: 0,
            child: MostPopularFlag(),
          ),
      ],
    );
  }
}
