import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/components/price_text.dart';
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
            borderRadius: kDefaultRadius,
            color: theme.colorScheme.surface,
            border: Border.all(
              color: subscriptionModel.status.isActive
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
                        '${subscriptionModel.months} ${subscriptionModel.months > 10?LocaleKeys.month.tr():LocaleKeys.months_single.tr()}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      const Icon(Icons.calendar_month_outlined),
                      const SizedBox(width: 8),
                      Text(
                        dateRange,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Skeleton.shade(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        statusText,
                        style: theme.textTheme.labelLarge
                            ?.copyWith(color: statusColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  PriceText(subscriptionModel: subscriptionModel),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
