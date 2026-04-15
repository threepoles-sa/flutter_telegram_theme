import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/product.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:salon_template/themes/v2/app_colors.dart';

/// The [PurchaseCard] widget represents a purchase card of a purchased invoice.
class PurchaseCard extends StatelessWidget {
  final Purchase purchase;
  final User user;
  final String currency;
  final String timeFormat;
  final String dateFormat;
  final bool showDate;
  final bool isSelected;
  final Function()? onTap;

  const PurchaseCard({
    required this.purchase,
    required this.user,
    required this.currency,
    required this.timeFormat,
    required this.dateFormat,
    super.key,
    this.showDate = false,
    this.isSelected = false,
    this.onTap,
  });

  final EdgeInsets horizontalPadding = const EdgeInsets.symmetric(
    horizontal: 8.0,
  );
  final EdgeInsets defaultPadding = const EdgeInsets.all(8.0);

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final AppColors colors = context.appColors;
    const BorderRadius radius = BorderRadius.all(Radius.circular(12));
    final ElementStatus requestState = purchase.status;
    final DateTime boughtAt = purchase.boughtAt;

    // badge variables
    Color badgeColor = colors.success;
    String badgeString = LocaleKeys.confirmed.tr();

    // Check the purchase status
    if (requestState.isCanceled) {
      badgeColor = colors.error;
      badgeString = LocaleKeys.cancelled.tr();
    }

    final TextStyle productsTextStyle = TextStyle(
      color: colors.onSurfaceSecondary,
      fontSize: 11,
      fontWeight: FontWeight.normal,
    );

    final Widget separator = Container(
      width: 2,
      height: 20,
      color: colors.outlineVariant,
    );

    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: radius,
        ),
        foregroundDecoration: BoxDecoration(
          border: GradientBoxBorder(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isSelected
                  ? <Color>[colors.primary, colors.primary]
                  : <Color>[colors.outline, colors.outlineVariant],
            ),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: radius,
        ),
        child: Column(
          spacing: 20,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Header
            Row(
              spacing: 12,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Skeleton.shade(
                  shade: true,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.surfaceContainerHigh, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          purchase.id.toString(),
                          style: textTheme.titleLarge!.copyWith(height: 1),
                        ),
                        Text(
                          '#',
                          style: textTheme.titleLarge!.copyWith(height: 1),
                        ),
                        kGap8,

                        // Vertical divider (simple container for consistent layout)
                        separator,
                        kGap8,

                        // Date and time
                        if (showDate) ...<Widget>[
                          Text(
                            boughtAt.formatDate(dateFormat: dateFormat),
                            style: textTheme.titleLarge!.copyWith(height: 1),
                          ),
                          kGap8,
                          separator,
                          kGap8,
                        ],

                        Text(
                          boughtAt.formatDateToTime(timeFormat: timeFormat),
                          style: textTheme.titleLarge!.copyWith(height: 1),
                        ),
                      ],
                    ),
                  ),
                ),

                // Purchase status (match ReservationCard header pattern)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: <Widget>[
                      Flexible(
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 90),
                          child: Skeleton.unite(
                            child: Row(
                              spacing: 6,
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                // Status text
                                Flexible(
                                  fit: FlexFit.loose,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      badgeString,
                                      style: textTheme.titleSmall?.copyWith(
                                        height: 1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),

                                // Status badge (small)
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: badgeColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Body - User (left), Supplier info, and Price
            Row(
              spacing: 12,
              children: <Widget>[
                // Supplier Avatar
                CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.surfaceContainerHigh,
                  child: Icon(
                    Icons.store_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                ),

                // Supplier Info (kept next to user)
                _buildSupplierInfo(context, textTheme),

                // Spacer
                const Spacer(),

                // Total price
                MoneyText(
                  currency: currency,
                  value: purchase.totalPrice,
                  valueStyle: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            // Specialist Image and products
            Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                // Products section
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _buildProductsSection(context, productsTextStyle),
                  ),
                ),

                // User image
                CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.surfaceContainerHigh,
                  backgroundImage: user.imgUrl.isBlank
                      ? kPersonPlaceholder.image
                      : CachedNetworkImageProvider(user.imgUrl!),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupplierInfo(BuildContext context, TextTheme textTheme) {
    if (purchase.supplier == null) {
      return Text(
        LocaleKeys.no_supplier_data.tr(),
        style: textTheme.bodyMedium?.copyWith(color: context.appColors.onSurfaceTertiary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(purchase.supplier!.name, style: textTheme.bodyMedium),
        if (purchase.supplier!.phoneNumber.isNotBlank)
          Text(
            purchase.supplier!.fullPhoneNumber.formatPhoneNumber,
            style: textTheme.bodyMedium?.copyWith(color: context.appColors.onSurfaceTertiary),
            textDirection: TextDirection.ltr,
          ),
      ],
    );
  }

  Widget _buildProductsSection(
    BuildContext context,
    TextStyle productsTextStyle,
  ) {
    if (purchase.products.isNotEmpty) {
      return SizedBox(
        height: 24,
        child: OverflowView.flexible(
          spacing: 8,
          direction: Axis.horizontal,
          children: purchase.products
              .map(
                (Product product) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: context.appColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      '${product.name} x${product.quantity}',
                      style: productsTextStyle,
                    ),
                  ),
                ),
              )
              .toList(),
          builder: (BuildContext context, int remainingItemCount) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: context.appColors.surfaceContainerHigh, width: 1),
            ),
            child: Text('+$remainingItemCount', style: productsTextStyle),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: context.appColors.surfaceContainerHigh, width: 1),
      ),
      child: Text(LocaleKeys.no_products_added.tr(), style: productsTextStyle),
    );
  }
}
