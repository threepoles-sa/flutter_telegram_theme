import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:world_countries/world_countries.dart';

class PriceText extends StatelessWidget {
  const PriceText({
    required this.subscriptionModel,
    super.key,
  });

  final SubscriptionModel subscriptionModel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          '${subscriptionModel.price.toStringAsFixed(0)} ${FiatCurrency.fromCode(
                subscriptionModel.currency,
              ).symbol ?? subscriptionModel.currency}',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${(subscriptionModel.price / subscriptionModel.months).toStringAsFixed(2)} ${FiatCurrency.fromCode(
                subscriptionModel.currency,
              ).symbol ?? subscriptionModel.currency} / ${LocaleKeys.month.tr()}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
  
}
