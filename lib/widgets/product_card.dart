import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/CustomListTile.dart';

/// The [ProductCard] widget represents a product card of purchased products.
class ProductCard extends StatelessWidget {
  final Product product;
  final Function()? onPress;
  final Function()? onRemove;
  final EdgeInsetsGeometry margin;

  const ProductCard({
    required this.product,
    super.key,
    this.onPress,
    this.onRemove,
    this.margin = const EdgeInsets.symmetric(vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final String languagesCode = context.languageCode;

    final TextTheme appTextTheme = Theme.of(context).textTheme;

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
            product.name(languagesCode),
            style: appTextTheme.titleMedium,
          ),
          Text(
            '${LocaleKeys.price.tr()}: ${product.cost} ${LocaleKeys.sar.tr()} - ${LocaleKeys.quantity.tr()}: ${product.quantity}',
            textDirection: TextDirection.ltr,
            style: appTextTheme.titleSmall?.copyWith(color: kGrayColor),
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
          Text(
            '${product.totalCost} ${LocaleKeys.sar.tr()}',
            style:
                appTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
