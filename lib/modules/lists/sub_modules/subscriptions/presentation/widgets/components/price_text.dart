import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

class PriceText extends StatelessWidget {
  const PriceText({required this.subscriptionModel, super.key});

  final SubscriptionModel subscriptionModel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        MoneyText(
          currency: subscriptionModel.currency,
          value: subscriptionModel.price,
          valueStyle: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
          currencyStyle: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
          currencySymbolBuilder: (String code) {
            if (code == 'SAR') {
              return null; // Let MoneyText handle SAR
            }
            return FiatCurrency.fromCode(code).symbol ?? code;
          },
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            MoneyText(
              currency: subscriptionModel.currency,
              value: subscriptionModel.price / subscriptionModel.months,
              valueStyle: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              currencyStyle: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              currencySymbolBuilder: (String code) {
                if (code == 'SAR') {
                  return null;
                }
                return FiatCurrency.fromCode(code).symbol ?? code;
              },
            ),
            Text(
              ' / ${LocaleKeys.month.tr()}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
