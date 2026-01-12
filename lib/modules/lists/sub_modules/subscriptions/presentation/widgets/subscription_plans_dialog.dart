import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscription_management_cubit.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:url_launcher/url_launcher.dart';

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
  String? _selectedPlanId;
  bool _isLoading = false;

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
              constraints: const BoxConstraints(maxWidth: 400),
              child: Padding(
                padding: const EdgeInsets.all(24),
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
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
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
                    else
                      ...state.plans.map((SubscriptionPlan plan) {
                        final bool isSelected = _selectedPlanId == plan.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _PlanOptionCard(
                            plan: plan,
                            isSelected: isSelected,
                            onTap: () =>
                                setState(() => _selectedPlanId = plan.id),
                          ),
                        );
                      }),
                    const SizedBox(height: 16),
                    // Actions
                    if (_selectedPlanId != null)
                      IndicatorButton(
                        onPressed: _handleCheckout,
                        isLoading: _isLoading,
                        text: LocaleKeys.proceed_to_checkout.tr(),
                      ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(LocaleKeys.cancel.tr()),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Future<void> _handleCheckout() async {
    if (_selectedPlanId == null) return;

    setState(() => _isLoading = true);

    context.read<SubscriptionManagementCubit>().selectPlan(_selectedPlanId!);
    final String? checkoutUrl = await context
        .read<SubscriptionManagementCubit>()
        .createCheckout();

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (checkoutUrl != null) {
      final Uri uri = Uri.parse(checkoutUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

class _PlanOptionCard extends StatelessWidget {
  const _PlanOptionCard({
    required this.plan,
    required this.isSelected,
    required this.onTap,
  });

  final SubscriptionPlan plan;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isYearly = plan.isYearly;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kBorderRadius),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? kDarkGreenColor : Colors.white,
          borderRadius: BorderRadius.circular(kBorderRadius),
          border: Border.all(
            color: isSelected ? kDarkGreenColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            // Price and details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        _formatPrice(plan.price),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : kDarkGreenColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        plan.currency,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isSelected ? Colors.white70 : kDarkGreenColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isYearly ? LocaleKeys.year.tr() : LocaleKeys.monthly.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isSelected ? Colors.white70 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            // Plan name
            Text(
              plan.planName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    final NumberFormat formatter = NumberFormat.decimalPattern();
    return formatter.format(price);
  }
}
