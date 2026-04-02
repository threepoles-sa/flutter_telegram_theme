import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

/// Left column form section matching website design.
/// Shows: Plan details card, coupon input, action button, info card.
class CheckoutFormSection extends StatefulWidget {
  const CheckoutFormSection({required this.plan, super.key});

  final SubscriptionPlan plan;

  @override
  State<CheckoutFormSection> createState() => _CheckoutFormSectionState();
}

class _CheckoutFormSectionState extends State<CheckoutFormSection> {
  final TextEditingController _couponController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final SubscriptionManagementState state = context
        .read<SubscriptionManagementCubit>()
        .state;
    _couponController.text = state.couponCode;
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SubscriptionManagementCubit, SubscriptionManagementState>(
        builder: (BuildContext context, SubscriptionManagementState state) =>
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: context.appColors.surface,
                borderRadius: BorderRadius.circular(kBorderRadius),
                border: Border.all(color: context.appColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Plan details header
                  _PlanDetailsCard(plan: widget.plan),
                  const SizedBox(height: 24),

                  // Coupon section
                  _CouponSection(controller: _couponController, state: state),
                  const SizedBox(height: 24),

                  // Checkout Button
                  IndicatorButton(
                    onPressed: () => context
                        .read<SubscriptionManagementCubit>()
                        .createCheckout(),
                    isLoading: state.checkoutStatus.isLoading,
                    text: LocaleKeys.proceed_to_checkout.tr(),
                  ),
                ],
              ),
            ),
      );
}

/// Plan details card matching website design.
class _PlanDetailsCard extends StatelessWidget {
  const _PlanDetailsCard({required this.plan});

  final SubscriptionPlan plan;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isFree = plan.price == 0;
    final double? monthlyEquivalent = plan.isYearly && plan.price > 0
        ? plan.price / 12
        : null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                LocaleKeys.plan_details.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: context.appColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                plan.planName,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  MoneyText(
                    value: plan.price,
                    currency: plan.currency,
                    valueStyle: theme.textTheme.headlineSmall?.copyWith(
                      color: context.appColors.primaryVariant,
                      fontWeight: FontWeight.bold,
                    ),
                    currencyStyle: theme.textTheme.titleMedium?.copyWith(
                      color: context.appColors.primaryVariant,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    plan.isYearly
                        ? LocaleKeys.per_year.tr()
                        : LocaleKeys.per_month.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: context.appColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (monthlyEquivalent != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: <Widget>[
                      Text(
                        '~ ',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.appColors.unselectedIndicatorColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      MoneyText(
                        value: monthlyEquivalent,
                        currency: plan.currency,
                        valueStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: context.appColors.unselectedIndicatorColor,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.bold,
                        ),
                        currencyStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: context.appColors.unselectedIndicatorColor,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        ' / ${LocaleKeys.month.tr().toLowerCase()}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: context.appColors.unselectedIndicatorColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isFree
                ? context.appColors.surfaceContainerHigh
                : context.appColors.primaryVariant.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            isFree ? LocaleKeys.free_plan.tr() : LocaleKeys.premium_plan.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isFree
                  ? context.appColors.onSurfaceHint
                  : context.appColors.primaryVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Coupon section matching website design.
class _CouponSection extends StatelessWidget {
  const _CouponSection({required this.controller, required this.state});

  final TextEditingController controller;
  final SubscriptionManagementState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            children: <Widget>[
              Expanded(
                flex: 4,
                child: BorderlessTextField(
                  height: kButtonHeight,
                  prefixWidget: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      LocaleKeys.coupon.tr(),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  controller: controller,
                  labelWidget: Text(
                    LocaleKeys.enter_promo_code.tr(),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: context.appColors.onSurfaceVariant,
                    ),
                  ),
                  onChanged: (String value) => context
                      .read<SubscriptionManagementCubit>()
                      .updateCouponCode(value),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 1,
                child: IndicatorButton(
                  text: LocaleKeys.validate.tr(),
                  isLoading: state.couponStatus.isLoading,
                  isEnabled: state.couponCode.isNotEmpty,
                  onPressed: () => context
                      .read<SubscriptionManagementCubit>()
                      .validateCoupon(),
                ),
              ),
            ],
          ),
        ),
        if (state.couponStatus.isFailure && state.couponError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              state.couponError!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        if (state.appliedCoupon != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: context.appColors.primaryVariant.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.check_circle,
                    color: context.appColors.primaryVariant,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    LocaleKeys.coupon_applied_successfully.tr(),
                    style: context.appTextStyles.labelLarge.copyWith(
                      color: context.appColors.primaryVariant,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => context
                        .read<SubscriptionManagementCubit>()
                        .clearCoupon(),
                    child: Icon(
                      Icons.close,
                      color: context.appColors.primaryVariant.withValues(
                        alpha: 0.7,
                      ),
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
