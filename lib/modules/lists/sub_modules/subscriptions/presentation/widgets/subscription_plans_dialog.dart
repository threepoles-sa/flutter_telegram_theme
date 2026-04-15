import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

/// Dialog widget for selecting subscription plans.
class SubscriptionPlansDialog extends StatefulWidget {
  const SubscriptionPlansDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) =>
        BlocProvider<SubscriptionManagementCubit>.value(
          value: context.read<SubscriptionManagementCubit>(),
          child: const SubscriptionPlansDialog(),
        ),
  );

  @override
  State<SubscriptionPlansDialog> createState() =>
      _SubscriptionPlansDialogState();
}

class _SubscriptionPlansDialogState extends State<SubscriptionPlansDialog> {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return BlocBuilder<
      SubscriptionManagementCubit,
      SubscriptionManagementState
    >(
      builder: (BuildContext context, SubscriptionManagementState state) =>
          Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Header
                    Text(
                      LocaleKeys.subscription_plans.tr(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      LocaleKeys.select_plan.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: context.appColors.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    // Plans
                    if (state.plansStatus.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      )
                    else if (state.plans.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          LocaleKeys.no_plans_available.tr(),
                          style: theme.textTheme.bodyLarge,
                        ),
                      )
                    else ...<Widget>[
                      ...state.plans.map((SubscriptionPlan plan) {
                        // Calculate savings
                        double savings = 0;
                        if (plan.isYearly) {
                          final SubscriptionPlan? monthlyPlan = state.plans
                              .firstWhereOrNull(
                                (SubscriptionPlan p) => p.isMonthly,
                              );
                          if (monthlyPlan != null) {
                            final double yearlyCostOfMonthly =
                                monthlyPlan.price * 12;
                            savings = yearlyCostOfMonthly - plan.price;
                          }
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _PlanOptionCard(
                            plan: plan,
                            savings: savings > 0 ? savings : null,
                            onTap: () {
                              _handleCheckout(plan);
                            },
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          LocaleKeys.cancel.tr(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: context.appColors.onSurfaceVariant,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Future<void> _handleCheckout(SubscriptionPlan plan) async {
    // Close the dialog
    Navigator.of(context).pop();

    // Navigate to the checkout view
    context.router.navigate(
      SubscriptionCheckoutRoute(planId: plan.id, plan: plan),
    );
  }
}

class _PlanOptionCard extends StatelessWidget {
  const _PlanOptionCard({
    required this.plan,
    required this.onTap,
    this.savings,
  });

  final SubscriptionPlan plan;
  final VoidCallback onTap;
  final double? savings;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppColors appColors = context.appColors;
    final bool isYearly = plan.isYearly;
    final bool isHighlighted = savings != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kBorderRadius),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isHighlighted
              ? appColors.primaryVariant
              : appColors.surfaceSheet,
          borderRadius: BorderRadius.circular(kBorderRadius),
          border: Border.all(
            color: isHighlighted
                ? appColors.primaryVariant
                : appColors.inputBorder,
            width: isHighlighted ? 2 : 1,
          ),
          boxShadow: isHighlighted
              ? <BoxShadow>[
                  BoxShadow(
                    color: appColors.primaryVariant.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: <Widget>[
            // Price and details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    plan.planName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isHighlighted
                          ? appColors.onPrimary
                          : appColors.onSurface.withValues(alpha: 0.87),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isYearly
                        ? LocaleKeys.per_year.tr()
                        : LocaleKeys.per_month.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isHighlighted
                          ? appColors.onPrimary.withValues(alpha: 0.7)
                          : appColors.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                  if (savings != null) ...<Widget>[
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        children: <Widget>[
                          Text(
                            LocaleKeys.save.tr(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: appColors.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          MoneyText(
                            value: savings,
                            currency: plan.currency,
                            valueStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: appColors.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            currencyStyle: theme.textTheme.bodySmall?.copyWith(
                              color: appColors.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            LocaleKeys.per_year.tr(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: appColors.onPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Price
            MoneyText(
              value: plan.price,
              currency: plan.currency,
              valueStyle: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isHighlighted
                    ? appColors.onPrimary
                    : appColors.primaryVariant,
              ),
              currencyStyle: theme.textTheme.titleMedium?.copyWith(
                color: isHighlighted
                    ? appColors.onPrimary.withValues(alpha: 0.7)
                    : appColors.primaryVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
