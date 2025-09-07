import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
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
  final Function()? onTap;

  const PurchaseCard({
    required this.purchase,
    required this.user,
    required this.currency,
    required this.timeFormat,
    required this.dateFormat,
    super.key,
    this.showDate = false,
    this.onTap,
  });

  final EdgeInsets horizontalPadding = const EdgeInsets.symmetric(
    horizontal: 8.0,
  );
  final EdgeInsets defaultPadding = const EdgeInsets.all(8.0);

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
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
      child: Material(
        // color: kItemBackgroundColor,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: kCardBorderColor, width: 1),
        ),
        child: Container(
          constraints: BoxConstraints(
            minHeight: kMinCardHeight,
            maxHeight: kMinCardHeight,
            maxWidth: size.width - 16,
          ),
          child: Column(
            children: <Widget>[
              // Header
              Expanded(
                flex: 2,
                child: Container(
                  decoration: const BoxDecoration(
                    color: kPrimaryColor200,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(kRadius),
                    ),
                  ),
                  padding: const EdgeInsets.all(12),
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
                            child: Text(
                              badgeString,
                              style: textTheme.titleSmall!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Body
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12.0, 0, 12.0, 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      // Products title
                      SizedBox(
                        width: size.width * 0.7,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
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
                                          color: kPrimaryColor.withAlpha(25),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: kPrimaryColor.withAlpha(25),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          spacing: 4,
                                          children: <Widget>[
                                            const Icon(
                                              Icons.local_offer,
                                              size: 14,
                                              color: kPrimaryColor,
                                            ),
                                            Text(
                                              product.name,
                                              style: textTheme.labelLarge!
                                                  .copyWith(
                                                    color: kPrimaryColor,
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
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: <Color>[
                                            kGrayColor500.withAlpha(25),
                                            kGrayColor500.withAlpha(13),
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: kGrayColor500.withAlpha(77),
                                          width: 1,
                                        ),
                                        boxShadow: <BoxShadow>[
                                          BoxShadow(
                                            color: kGrayColor500.withAlpha(20),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          const Icon(
                                            Icons.more_horiz,
                                            size: 14,
                                            color: kGrayColor500,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(
                                            '+$remainingItemCount',
                                            style: textTheme.labelMedium
                                                ?.copyWith(
                                                  color: kGrayColor500,
                                                  fontWeight: FontWeight.w500,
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

                      // Specialist name
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            // Specialist image
                            Padding(
                              padding: horizontalPadding,
                              child: CircleAvatar(
                                radius: 20,
                                backgroundColor: kWhiteColor100,
                                backgroundImage: user.imgUrl.isBlank
                                    ? kPersonPlaceholder.image
                                    : CachedNetworkImageProvider(user.imgUrl!),
                              ),
                            ),

                            // Specialist data
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(user.name, style: textTheme.bodyLarge),

                                // Specialist position
                                Text(
                                  user.fullPhoneNumber.formatPhoneNumber,
                                  textDirection: TextDirection.ltr,
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kGrayColor500,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),

                            // Total price
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: MoneyText(
                                currency: currency,
                                value: purchase.totalPrice,
                                valueStyle: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
