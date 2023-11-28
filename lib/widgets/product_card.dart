import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/l10n/l10n_extension.dart';
import 'package:salon_template/widgets/CustomListTile.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final Function()? onPress;

  const ProductCard({super.key, required this.product, this.onPress});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = context.locale.languageCode;

    final TextTheme appTextTheme = Theme.of(context).textTheme;

    return CustomListTile(
      selectable: false,
      leadingHeight: 70,
      onPress: onPress,
      padding: const EdgeInsets.symmetric(vertical: 8),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            product.name(locale),
            style: appTextTheme.titleMedium,
          ),
          Text(
            '${product.quantity} x ${product.cost}',
            textDirection: TextDirection.ltr,
            style: appTextTheme.titleSmall?.copyWith(color: kGrayColor),
          ),
        ],
      ),
      trailing: Text(
        '${product.totalCost} ${l10n.sar}',
        style: appTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
