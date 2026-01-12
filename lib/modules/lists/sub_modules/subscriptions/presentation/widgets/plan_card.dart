import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/subscription_plan_model.dart';
import 'package:salon_template/widgets/indicator_button.dart';

/// Enhanced card widget for displaying a subscription plan matching Sharik site design.
class PlanCard extends StatelessWidget {
  const PlanCard({
    required this.plan,
    required this.isSelected,
    required this.onTap,
    this.isRecommended = false,
    super.key,
  });

  final SubscriptionPlan plan;
  final bool isSelected;
  final bool isRecommended;
  final VoidCallback onTap;

  static const Color _tealColor = Color(0xFF599F95);
  static const Color _gradientStart = Color(0xFF599F95);
  static const Color _gradientEnd = Color(0xFF6B8DD6);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRecommended || isSelected
                ? _tealColor
                : Colors.grey.shade200,
            width: isRecommended || isSelected ? 2 : 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: (isSelected ? _tealColor : Colors.black)
                  .withValues(alpha: isSelected ? 0.15 : 0.05),
              blurRadius: isSelected ? 12 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            children: <Widget>[
              if (isRecommended) _buildGradientBorder(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _getPlanDisplayName(plan),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: _tealColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (plan.isFree)
                                _buildFreeLabel()
                              else
                                _buildPriceDisplay(theme),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: _tealColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildFeaturesList(theme),
                    const SizedBox(height: 16),
                    _buildSelectButton(theme),
                  ],
                ),
              ),
              if (isRecommended) _buildBestValueBadge(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGradientBorder() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              _gradientStart.withValues(alpha: 0.1),
              _gradientEnd.withValues(alpha: 0.1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFreeLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Text(
        LocaleKeys.free.tr(),
        style: TextStyle(
          color: Colors.green.shade700,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildPriceDisplay(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        RichText(
          text: TextSpan(
            children: <TextSpan>[
              TextSpan(
                text: _formatPrice(plan.price, plan.currency),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              TextSpan(
                text: ' / ${_getBillingPeriod(plan)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (plan.isYearly) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            '${_formatPrice(plan.monthlyEquivalent, plan.currency)} ${LocaleKeys.per_month.tr()}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFeaturesList(ThemeData theme) {
    final List<String> features = _getFeatures();

    return Column(
      children: features.map((String feature) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check,
                  size: 14,
                  color: Colors.green.shade600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  feature,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  List<String> _getFeatures() {
    if (plan.isFree) {
      return <String>[
        LocaleKeys.basic_features.tr(),
        LocaleKeys.limited_reservations.tr(),
      ];
    }
    return <String>[
      LocaleKeys.unlimited_reservations.tr(),
      LocaleKeys.advanced_reports.tr(),
      LocaleKeys.priority_support.tr(),
      if (plan.isYearly) LocaleKeys.save_with_annual.tr(),
    ];
  }

  Widget _buildSelectButton(ThemeData theme) {
    return IndicatorButton(
      onPressed: onTap,
      isLoading: false,
      text: isSelected
          ? LocaleKeys.selected.tr()
          : LocaleKeys.select_plan.tr(),
      buttonRadius: 25,
      isEnabled: true,
    );
  }

  Widget _buildBestValueBadge(ThemeData theme) {
    return Positioned(
      top: 12,
      right: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: <Color>[_gradientStart, _gradientEnd],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          LocaleKeys.best_value.tr(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  String _getPlanDisplayName(SubscriptionPlan plan) {
    final String nameLower = plan.planName.toLowerCase();
    if (nameLower.contains('basic') || nameLower.contains('أساسي')) {
      return LocaleKeys.basic_plan.tr();
    } else if (nameLower.contains('plus') || nameLower.contains('بلس')) {
      return LocaleKeys.plus_plan.tr();
    } else if (nameLower.contains('monthly')) {
      return LocaleKeys.monthly.tr();
    } else if (nameLower.contains('annual') || nameLower.contains('yearly')) {
      return LocaleKeys.annually.tr();
    }
    return plan.planName;
  }

  String _getBillingPeriod(SubscriptionPlan plan) {
    if (plan.isMonthly) {
      return LocaleKeys.month.tr();
    } else if (plan.isYearly) {
      return LocaleKeys.year.tr();
    }
    return plan.billingCycle;
  }

  String _formatPrice(double price, String currency) {
    final NumberFormat formatter = NumberFormat.decimalPattern();
    final String formattedPrice = formatter.format(price);

    if (currency.toUpperCase() == 'SAR') {
      return '$formattedPrice ر.س';
    } else if (currency.toUpperCase() == 'EGP') {
      return '$formattedPrice ج.م';
    }
    return '$formattedPrice $currency';
  }
}
