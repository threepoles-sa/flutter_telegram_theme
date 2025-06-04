import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class ReservationCard extends StatelessWidget {
  final Reservation reservation;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;
  final User specialist;
  final String currency;
  final String timeFormat;
  final String dateFormat;
  final bool showDate;
  final Function()? onPress;

  const ReservationCard({
    required this.reservation,
    required this.specialist,
    required this.services,
    required this.servicesPackages,
    required this.currency,
    required this.timeFormat,
    required this.dateFormat,
    this.showDate = false,
    super.key,
    this.onPress,
  });

  final EdgeInsets horizontalPadding =
      const EdgeInsets.symmetric(horizontal: 8.0);
  final EdgeInsets defaultPadding = const EdgeInsets.all(8.0);

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    const BorderRadius radius = BorderRadius.all(Radius.circular(kRadius));

    // badge variables
    Color badgeColor = kGreenColor;
    String badgeString = LocaleKeys.completed.tr();

    switch (reservation.status) {
      case ElementStatus.active:
        if (reservation.isLate()) {
          badgeColor = kRedColor;
          badgeString = LocaleKeys.late.tr();
        } else {
          badgeColor = kPrimaryColorBrighter;
          badgeString = LocaleKeys.new_word.tr();
        }
        break;
      case ElementStatus.completed:
        badgeColor = kGreenColor;
        badgeString = LocaleKeys.completed.tr();
        break;
      case ElementStatus.canceled:
        badgeColor = kRed300;
        badgeString = LocaleKeys.cancelled.tr();
        break;
      default:
        break;
    }

    return GestureDetector(
      onTap: onPress ?? () {},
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
                  color: kPrimaryColor100,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    spacing: 8,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      // Reservation number and time
                      Flexible(
                        child: RichText(
                          maxLines: 1,
                          softWrap: true,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            style: textTheme.titleLarge!,
                            children: <InlineSpan>[
                              TextSpan(
                                text: reservation.id.toString(),
                              ),
                              const TextSpan(text: '#'),
                              const TextSpan(text: '  -  '),
                        
                        
                              if (showDate)
                                // Reservation date
                                TextSpan(
                                  text: '${reservation.startTime.formatDate(
                                    dateFormat: dateFormat,
                                  )} / ',
                                ),
                        
                              // Reservation time
                              TextSpan(
                                text: reservation.startTime
                                    .formatDateToTime(timeFormat: timeFormat),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Reservation status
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
                      // Services title
                      SizedBox(
                        width: size.width * 0.7,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: <Widget>[
                            Flexible(
                              child: OverflowView.flexible(
                                spacing: 6,
                                direction: Axis.horizontal,
                                children: <Widget>[
                                  for (ServicesPackage service
                                      in servicesPackages)
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: kWhiteColor50,
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Text(
                                        service.name,
                                        style: textTheme.labelLarge!
                                            .copyWith(color: kGrayColor500),
                                      ),
                                    ),
                                  for (Service service in services)
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: kWhiteColor50,
                                        borderRadius: BorderRadius.circular(50),
                                      ),
                                      child: Text(
                                        service.name,
                                        style: textTheme.labelLarge!
                                            .copyWith(color: kGrayColor500),
                                      ),
                                    ),
                                ],
                                builder: (
                                  BuildContext context,
                                  int remainingItemCount,
                                ) =>
                                    Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: kWhiteColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: kCardBorderColor,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    '+$remainingItemCount',
                                    style: textTheme.labelLarge!
                                        .copyWith(color: kGrayColor500),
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
                                backgroundImage: specialist.imgUrl.isBlank
                                    ? kPersonPlaceholder.image
                                    : CachedNetworkImageProvider(
                                        specialist.imgUrl!,
                                      ),
                              ),
                            ),

                            // Specialist data
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  specialist.name,
                                  style: textTheme.bodyLarge,
                                ),

                                // Specialist position
                                Text(
                                  specialist.role.isSupervisor
                                      ? LocaleKeys.supervisor.tr()
                                      : LocaleKeys.specialist.tr(),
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
                                value: reservation.totalPrice,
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
