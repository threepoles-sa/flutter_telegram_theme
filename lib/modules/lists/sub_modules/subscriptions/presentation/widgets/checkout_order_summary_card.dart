import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/coupon_validation_result.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

/// Order Summary card (right column) with a creative, modern design.
class CheckoutOrderSummaryCard extends StatelessWidget {
  const CheckoutOrderSummaryCard({required this.plan, super.key});

  final SubscriptionPlan plan;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return BlocBuilder<
      SubscriptionManagementCubit,
      SubscriptionManagementState
    >(
      builder: (BuildContext context, SubscriptionManagementState state) {
        final double displayPrice = _calculateDisplayPrice(plan, state);
        final bool hasCoupon =
            state.appliedCoupon != null &&
            state.appliedCoupon!.discountAmount != null;

        return Container(
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: BorderRadius.circular(kBorderRadius),
            border: Border.all(color: context.appColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Header Region
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(kBorderRadius),
                    topRight: Radius.circular(kBorderRadius),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      LocaleKeys.order_summary.tr(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.appColors.onSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: context.appColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: context.appColors.primaryVariant.withValues(
                            alpha: 0.2,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: context.appColors.primaryVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            LocaleKeys.secure.tr(),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: context.appColors.primaryVariant,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Content Region
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: <Widget>[
                    // Plan Item
                    _SummaryItem(
                      label: LocaleKeys.plan.tr(),
                      value: plan.planName,
                      price: plan.price,
                      currency: plan.currency,
                      theme: theme,
                    ),

                    // Coupon Item
                    if (hasCoupon) ...<Widget>[
                      const SizedBox(height: 12),
                      _SummaryItem(
                        label:
                            '${LocaleKeys.coupon.tr()} (${state.couponCode})',
                        // value: state.couponCode,
                        price: -(_calculateDiscountAmount(
                          plan,
                          state.appliedCoupon!,
                        )),
                        currency: plan.currency,
                        isDiscount: true,
                        theme: theme,
                      ),
                    ],

                    const SizedBox(height: 24),
                    Divider(height: 1, color: context.appColors.outline),
                    const SizedBox(height: 24),

                    // Total
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          LocaleKeys.total.tr(),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.appColors.onSurface,
                          ),
                        ),
                        MoneyText(
                          value: displayPrice,
                          currency: plan.currency,
                          valueStyle: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.appColors.primaryVariant,
                            height: 1,
                          ),
                          currencyStyle: theme.textTheme.titleMedium?.copyWith(
                            color: context.appColors.primaryVariant,
                            fontWeight: FontWeight.bold,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Auto Renew Toggle Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.appColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.appColors.outline),
                      ),
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: context.appColors.primaryVariant
                                      .withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.autorenew_rounded,
                                  color: context.appColors.primaryVariant,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.auto_renewal.tr(),
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      LocaleKeys.renews_automatically.tr(),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: context
                                                .appColors
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch.adaptive(
                                value: state.autoRenew,
                                onChanged: (bool value) => context
                                    .read<SubscriptionManagementCubit>()
                                    .toggleAutoRenew(),
                                activeThumbColor:
                                    context.appColors.primaryVariant,
                              ),
                            ],
                          ),
                          if (state.autoRenew) ...<Widget>[
                            const SizedBox(height: 12),
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: context.appColors.info,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    LocaleKeys.notify_before_renew.tr(),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: context.appColors.info,
                                      fontSize: 12, // Increased from 11
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Security Badges
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _SecurityPill(
                          icon: Icons.shield_outlined,
                          title: LocaleKeys.secure_data_title.tr(),
                          subtitle: LocaleKeys.secure_data_subtitle.tr(),
                          theme: theme,
                        ),
                        const SizedBox(height: 16),
                        _SecurityPill(
                          icon: Icons.cancel_presentation_rounded,
                          title: LocaleKeys.stop_auto_renew_title.tr(),
                          subtitle: LocaleKeys.stop_auto_renew_subtitle.tr(),
                          theme: theme,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  double _calculateDisplayPrice(
    SubscriptionPlan plan,
    SubscriptionManagementState state,
  ) {
    if (state.appliedCoupon == null) {
      return plan.price;
    }

    final CouponValidationResult coupon = state.appliedCoupon!;
    if (coupon.discountAmount == null) {
      return plan.price;
    }

    if (coupon.isPercentage) {
      return plan.price * (1 - coupon.discountAmount! / 100);
    } else {
      return (plan.price - coupon.discountAmount!).clamp(0, plan.price);
    }
  }

  double _calculateDiscountAmount(
    SubscriptionPlan plan,
    CouponValidationResult coupon,
  ) {
    if (coupon.discountAmount == null) {
      return 0;
    }
    if (coupon.isPercentage) {
      return plan.price * (coupon.discountAmount! / 100);
    } else {
      return coupon.discountAmount!;
    }
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.theme,
    this.value,
    this.price,
    this.currency,
    this.isDiscount = false,
  });

  final String label;
  final String? value;
  final double? price;
  final String? currency;
  final bool isDiscount;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: <Widget>[
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: isDiscount
                  ? context.appColors.statusSuccess
                  : context.appColors.onSurface,
              fontWeight: isDiscount ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          if (value != null && !isDiscount)
            Text(
              value!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.appColors.onSurfaceVariant,
              ),
            ),
        ],
      ),
      if (price != null)
        MoneyText(
          value: price,
          currency: currency ?? '',
          valueStyle: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isDiscount
                ? context.appColors.statusSuccess
                : context.appColors.onSurface,
            fontSize: 18,
          ),
          currencyStyle: theme.textTheme.bodyMedium?.copyWith(
            color: isDiscount
                ? context.appColors.statusSuccess
                : context.appColors.onSurfaceVariant,
            fontWeight: FontWeight.bold,
          ),
        ),
    ],
  );
}

class _SecurityPill extends StatelessWidget {
  const _SecurityPill({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.theme,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: context.appColors.unselectedIndicatorColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: context.appColors.onSurfaceSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: context.appColors.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
