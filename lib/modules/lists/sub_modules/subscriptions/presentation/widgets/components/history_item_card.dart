import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/most_popular_flag.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:skeletonizer/skeletonizer.dart';

class HistoryItemCard extends StatelessWidget {
  final SubscriptionModel subscriptionModel;
  const HistoryItemCard({
    required this.subscriptionModel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isActive = subscriptionModel.status.isActive;
    final bool isExpired = subscriptionModel.status.isExpired;
    final Color statusColor = isActive
        ? theme.colorScheme.primary
        : isExpired
            ? theme.colorScheme.outline
            : theme.colorScheme.error;
    final String statusText = isActive
        ? LocaleKeys.active.tr()
        : isExpired
            ? LocaleKeys.expired.tr()
            : LocaleKeys.canceled.tr();

    final String dateRange =
        '${subscriptionModel.startDate.formatDateToNumbersType}'
        ' - '
        '${subscriptionModel.endDate.formatDateToNumbersType}';

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: theme.colorScheme.surface,
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2),
              width: 2,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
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
                  Text(
                    '${subscriptionModel.months} ${LocaleKeys.months.tr()}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    dateRange,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.65),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Skeleton.shade(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: statusColor.withOpacity(0.35)),
                  ),
                  child: Text(
                    statusText,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: statusColor),
                  ),
                ),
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
