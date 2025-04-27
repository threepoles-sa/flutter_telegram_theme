import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/data/models/product.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:three_poles_core_app/data/extensions/num_x.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

/// The [ProductCard] widget represents a product card of purchased products.
class ProductCard extends StatelessWidget {
  final Product product;
  final String currency;
  final Function()? onPress;
  final Function()? onRemove;
  final EdgeInsetsGeometry margin;

  const ProductCard({
    required this.product,
    required this.currency,
    super.key,
    this.onPress,
    this.onRemove,
    this.margin = const EdgeInsets.symmetric(vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme appTextTheme = context.textTheme;
    final TextStyle? smallTitleStyle =
        appTextTheme.titleSmall?.copyWith(color: kGrayColor);

    return CustomListTile(
      selectable: false,
      leadingHeight: 100,
      onPress: onPress,
      padding: margin,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            product.name,
            style: appTextTheme.titleMedium,
          ),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${LocaleKeys.price.tr()}: ',
                  style: smallTitleStyle,
                ),
                WidgetSpan(
                  child: MoneyText(
                    currency: currency,
                    value: product.cost,
                    valueStyle: smallTitleStyle,
                  ),
                ),
                TextSpan(
                  text: ' - ${LocaleKeys.quantity.tr()}: ${product.quantity}',
                  style: smallTitleStyle,
                ),
              ],
            ),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          GestureDetector(
            onTap: onRemove,
            child: onRemove == null
                ? kEmptyIcon
                : const Icon(
                    Icons.delete_outline,
                    color: kDarkWhiteColor400,
                  ),
          ),
          MoneyText(
            currency: currency,
            value: product.totalCost,
            valueStyle:
                appTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
