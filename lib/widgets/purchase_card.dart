import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/product.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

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
    final TextTheme textTheme = context.textTheme;
    const BorderRadius radius = BorderRadius.all(Radius.circular(kRadius));
    final DateTime boughtAt = purchase.boughtAt;

    // badge variables
    Color badgeColor = kLightGreenColor;
    String badgeString = LocaleKeys.confirmed.tr();

    // Check the purchase status
    if (purchase.status.isCanceled) {
      badgeColor = kRed300;
      badgeString = LocaleKeys.cancelled.tr();
    }

    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        decoration: const BoxDecoration(
          color: kWhiteColor,
          borderRadius: radius,
        ),
        foregroundDecoration: BoxDecoration(
          border: GradientBoxBorder(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isSelected
                  ? <Color>[kPrimaryColor, kPrimaryColor]
                  : <Color>[kPrimaryColor, kPrimaryColor200],
            ),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: radius,
        ),
        height: 160,
        child: Column(
          children: <Widget>[
            // Header
            Container(
              height: 50,
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: kPrimaryColor100,
                border: Border(
                  bottom: BorderSide(color: kPrimaryColor200, width: 1),
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(kRadius),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Purchase number and time
                  Flexible(
                    child: RichText(
                      maxLines: 1,
                      softWrap: true,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: textTheme.titleLarge!,
                        children: <InlineSpan>[
                          TextSpan(text: purchase.id ?? ''),
                          const TextSpan(text: '#'),
                          const TextSpan(text: '  -  '),

                          if (showDate)
                            // Reservation date
                            TextSpan(
                              text:
                                  '${boughtAt.formatDate(dateFormat: dateFormat)} / ',
                            ),

                          // Reservation time
                          TextSpan(
                            text: boughtAt.formatDateToTime(
                              timeFormat: timeFormat,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Purchase status
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 4.0,
                        ),
                        width: 12,
                        decoration: BoxDecoration(
                          color: badgeColor,
                          shape: BoxShape.circle,
                        ),
                      ),

                      // Status text
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 6),
                        child: Text(badgeString, style: textTheme.titleSmall!),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Body
            Flexible(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  spacing: 8,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Products List
                    Row(
                      spacing: 8,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Flexible(
                          child: OverflowView.flexible(
                            spacing: 6,
                            direction: Axis.horizontal,
                            children: purchase.products
                                .map(
                                  (Product product) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kBlueColor.withAlpha(25),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: kBlueColor.withAlpha(51),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      spacing: 4,
                                      children: <Widget>[
                                        const Icon(
                                          Icons.local_offer,
                                          size: 14,
                                          color: kBlueColor,
                                        ),
                                        Text(
                                          product.name,
                                          style: textTheme.labelLarge!.copyWith(
                                            color: kBlueColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            builder:
                                (
                                  BuildContext context,
                                  int remainingItemCount,
                                ) => Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: <Color>[
                                        kPrimaryColor.withAlpha(25),
                                        kBlueColor.withAlpha(13),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(1000),
                                    border: Border.all(
                                      color: kPrimaryColor.withAlpha(77),
                                      width: 1,
                                    ),
                                    boxShadow: <BoxShadow>[
                                      BoxShadow(
                                        color: kPrimaryColor.withAlpha(20),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    '+$remainingItemCount',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: kPrimaryColorDark,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                          ),
                        ),

                        if (purchase.supplier?.name != null)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 100),
                            child: Text(
                              purchase.supplier!.name,
                              style: textTheme.bodyLarge,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                      ],
                    ),

                    // Specialist name
                    Row(
                      spacing: 8,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: <Widget>[
                        // Specialist image
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: kWhiteColor100,
                          backgroundImage: user.imgUrl.isBlank
                              ? kPersonPlaceholder.image
                              : CachedNetworkImageProvider(user.imgUrl!),
                        ),

                        // Specialist data
                        Text(user.name, style: textTheme.bodyLarge),
                        const Spacer(),

                        // Total price
                        MoneyText(
                          currency: currency,
                          value: purchase.totalPrice,
                          valueStyle: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
