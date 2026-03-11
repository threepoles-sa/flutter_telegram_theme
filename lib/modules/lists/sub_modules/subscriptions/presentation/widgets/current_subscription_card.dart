import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/widgets/subscription_status_badge.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

/// Card widget for displaying current subscription details.
class CurrentSubscriptionCard extends StatelessWidget {
  const CurrentSubscriptionCard({
    required this.subscription,
    this.availablePlans = const <SubscriptionPlan>[],
    this.onRequestRefund,
    super.key,
  });

  final Subscription subscription;
  final List<SubscriptionPlan> availablePlans;
  final VoidCallback? onRequestRefund;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateFormat dateFormatter = DateFormat('yyyy/MM/dd');
    final bool isDesktop =
        !context.isMobile; // specific check for this card layout

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(color: context.appColors.outline),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: context.appColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            LocaleKeys.current_subscription.tr(),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          if (isDesktop)
            _buildDesktopLayout(context, dateFormatter)
          else
            _buildMobileLayout(context, dateFormatter),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, DateFormat dateFormatter) {
    final ThemeData theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _InfoItem(
                label: LocaleKeys.plan.tr(),
                value: _getPlanName(subscription),
              ),
              const SizedBox(height: 24),
              if (subscription.startDate != null)
                _InfoItem(
                  label: LocaleKeys.start_date.tr(),
                  value: dateFormatter.format(subscription.startDate!),
                ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _InfoItem(
                label: LocaleKeys.status.tr(),
                valueWidget: SubscriptionStatusBadge(
                  status: subscription.status,
                ),
              ),
              const SizedBox(height: 24),
              if (subscription.endDate != null)
                _InfoItem(
                  label: LocaleKeys.end_date.tr(),
                  value: dateFormatter.format(subscription.endDate!),
                ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _InfoItem(
                label: LocaleKeys.amount.tr(),
                valueWidget: MoneyText(
                  value: subscription.amount,
                  currency: subscription.currency,
                  valueStyle: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _InfoItem(
                label: LocaleKeys.next_billing.tr(),
                valueWidget: subscription.nextBillingDate != null
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          MoneyText(
                            value: subscription.amount,
                            currency: subscription.currency,
                            valueStyle: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '(${dateFormatter.format(subscription.nextBillingDate!)})',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: context.appColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        '-',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _InfoItem(
                label: LocaleKeys.auto_renew.tr(),
                valueWidget: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: subscription.autoRenewEnabled
                        ? context.appColors.successIndicatorContainer
                        : context.appColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        subscription.autoRenewEnabled
                            ? Icons.autorenew
                            : Icons.cancel_outlined,
                        size: 14,
                        color: subscription.autoRenewEnabled
                            ? context.appColors.statusSuccess
                            : context.appColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        subscription.autoRenewEnabled
                            ? LocaleKeys.enabled.tr()
                            : LocaleKeys.disabled.tr(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: subscription.autoRenewEnabled
                              ? context.appColors.statusSuccess
                              : context.appColors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context, DateFormat dateFormatter) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _InfoItem(
                label: LocaleKeys.plan.tr(),
                value: _getPlanName(subscription),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _InfoItem(
                label: LocaleKeys.status.tr(),
                valueWidget: SubscriptionStatusBadge(
                  status: subscription.status,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _InfoItem(
                label: LocaleKeys.amount.tr(),
                valueWidget: MoneyText(
                  value: subscription.amount,
                  currency: subscription.currency,
                  valueStyle: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: subscription.startDate != null
                  ? _InfoItem(
                      label: LocaleKeys.start_date.tr(),
                      value: dateFormatter.format(subscription.startDate!),
                    )
                  : const SizedBox(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: subscription.endDate != null
                  ? _InfoItem(
                      label: LocaleKeys.end_date.tr(),
                      value: dateFormatter.format(subscription.endDate!),
                    )
                  : const SizedBox(),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _InfoItem(
                label: LocaleKeys.next_billing.tr(),
                valueWidget: subscription.nextBillingDate != null
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          MoneyText(
                            value: subscription.amount,
                            currency: subscription.currency,
                            valueStyle: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '(${dateFormatter.format(subscription.nextBillingDate!)})',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: context.appColors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        '-',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _InfoItem(
                label: LocaleKeys.auto_renew.tr(),
                valueWidget: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: subscription.autoRenewEnabled
                        ? context.appColors.successIndicatorContainer
                        : context.appColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        subscription.autoRenewEnabled
                            ? Icons.autorenew
                            : Icons.cancel_outlined,
                        size: 14,
                        color: subscription.autoRenewEnabled
                            ? context.appColors.statusSuccess
                            : context.appColors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        subscription.autoRenewEnabled
                            ? LocaleKeys.enabled.tr()
                            : LocaleKeys.disabled.tr(),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: subscription.autoRenewEnabled
                              ? context.appColors.statusSuccess
                              : context.appColors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getPlanName(Subscription sub) {
    if (availablePlans.isEmpty) {
      return sub.amount == 0
          ? LocaleKeys.free.tr().toUpperCase()
          : sub.planName;
    }

    // Try to find by subscriptionPlanId first
    if (sub.subscriptionPlanId != null) {
      final SubscriptionPlan? planById = availablePlans.firstWhereOrNull(
        (SubscriptionPlan p) =>
            p.id.toString() == sub.subscriptionPlanId.toString(),
      );
      if (planById != null && planById.planName.isNotEmpty) {
        return planById.planName;
      }
    }

    // Try to find by planName (in case it's actually a name, not an ID)
    final SubscriptionPlan? planByName = availablePlans.firstWhereOrNull(
      (SubscriptionPlan p) =>
          p.planName.toLowerCase() == sub.planName.toLowerCase(),
    );
    if (planByName != null) {
      return planByName.planName;
    }

    // Finally, try matching planName as ID
    final SubscriptionPlan? planByIdFallback = availablePlans.firstWhereOrNull(
      (SubscriptionPlan p) => p.id.toString() == sub.planName,
    );
    if (planByIdFallback != null && planByIdFallback.planName.isNotEmpty) {
      return planByIdFallback.planName;
    }

    return sub.amount == 0 ? LocaleKeys.free.tr().toUpperCase() : sub.planName;
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, this.value, this.valueWidget});

  final String label;
  final String? value;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: context.appColors.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        valueWidget ??
            Text(
              value ?? '-',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
      ],
    );
  }
}
