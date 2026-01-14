import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:salon_template/widgets/web_reservation_flag.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class ReservationCard extends StatelessWidget {
  final RequestStatus requestState;
  final Reservation reservation;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;
  final User specialist;
  final String currency;
  final String timeFormat;
  final String dateFormat;
  final bool showDate;
  final bool isSelected;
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
    this.isSelected = false,
    this.requestState = RequestStatus.initial,
    super.key,
    this.onPress,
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
    final DateTime currentSalonTime =
        DateTimeUtils.getCurrentTimeInSalonTimezone();

    // badge variables
    final Color badgeColor = reservation.badgeColor(referenceTime: currentSalonTime);
    final String badgeString = reservation.badgeString(referenceTime: currentSalonTime);

    return GestureDetector(
      onTap: onPress ?? () {},
      // Note: Using Container instead of AnimatedContainer because
      // GradientBoxBorder doesn't support lerping (BoxBorder.lerp error)
      child: Container(
        decoration: const BoxDecoration(
          color: kWhiteColor,
          borderRadius: radius,
        ),
        foregroundDecoration: BoxDecoration(
          // color: kWhiteColor,
          border: GradientBoxBorder(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isSelected
                  ? <Color>[kPrimaryColor, kPrimaryColor]
                  : <Color>[kPrimaryColor, kPrimaryColor200],
            ),
            // Thicker border when selected
            width: isSelected ? 2 : 1,
          ),
          borderRadius: radius,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Header
            Container(
              decoration: const BoxDecoration(
                color: kPrimaryColor100,
                border: Border(
                  bottom: BorderSide(color: kPrimaryColor200, width: 1),
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(kRadius),
                ),
              ),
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
                          ...requestState.isFailure
                              ? <InlineSpan>[
                                  const WidgetSpan(
                                    child: Icon(
                                      Icons.error_outline_rounded,
                                      size: 30,
                                      color: kOrangeColor,
                                    ),
                                  ),
                                ]
                              : <InlineSpan>[
                                  TextSpan(text: reservation.id.toString()),
                                  const TextSpan(text: '#'),
                                ],
                          const TextSpan(text: '  -  '),

                          if (showDate)
                            // Reservation date
                            TextSpan(
                              text:
                                  '${reservation.startTime.formatDate(dateFormat: dateFormat)} / ',
                            ),

                          // Reservation time
                          TextSpan(
                            text: reservation.startTime.formatDateToTime(
                              timeFormat: timeFormat,
                            ),
                          ),

                          if (reservation.isPaidSmart)
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 8,
                                ),
                                child: CustomTooltip(
                                  message: LocaleKeys.smart_payment_tooltip
                                      .tr(),
                                  preferBelow: false,
                                  showDuration: const Duration(seconds: 10),
                                  size: 16,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  icon: const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: kDarkGreenColor,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Reservation status
                  requestState.isFailure
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(start: 8),
                          child: TextButton.icon(
                            onPressed: onPress,
                            icon: const Icon(
                              Icons.refresh_rounded,
                              size: 16,
                              color: kOrangeColor,
                            ),
                            label: Text(
                              LocaleKeys.retry.tr(),
                              style: textTheme.labelSmall?.copyWith(
                                color: kOrangeColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: const Size(0, 0),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                              foregroundColor: kOrangeColor,
                            ),
                          ),
                        )
                      : Row(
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
                                color: requestState.isFailure
                                    ? kOrangeColor
                                    : badgeColor,
                                shape: BoxShape.circle,
                              ),
                            ),

                            // Status text
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: 6,
                              ),
                              child: Text(
                                requestState.isFailure
                                    ? LocaleKeys.request_failed.tr()
                                    : badgeString,
                                style: textTheme.titleSmall!,
                              ),
                            ),
                          ],
                        ),
                ],
              ),
            ),

            // Body
            Padding(
              padding: const EdgeInsets.fromLTRB(12.0, 8, 12, 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  // Services section
                  if (servicesPackages.isNotEmpty || services.isNotEmpty)
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Container(
                            width: size.width,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            alignment: AlignmentDirectional.topStart,
                            child: SizedBox(
                              height: 30,
                              child: OverflowView.flexible(
                                spacing: 8,
                                direction: Axis.horizontal,
                                children:
                                    <AbstractService>[
                                      ...servicesPackages,
                                      ...services,
                                    ].map((AbstractService service) {
                                      final bool isPackage =
                                          service is ServicesPackage;

                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isPackage
                                              ? kPrimaryColor.withAlpha(25)
                                              : kBlueColor.withAlpha(25),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: isPackage
                                                ? kPrimaryColor.withAlpha(25)
                                                : kBlueColor.withAlpha(51),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          spacing: 4,
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            isPackage
                                                ? const Icon(
                                                    Icons.redeem_rounded,
                                                    size: 14,
                                                    color: kPrimaryColor,
                                                  )
                                                : const Icon(
                                                    Icons.content_cut_rounded,
                                                    size: 14,
                                                    color: kBlueColor,
                                                  ),
                                            Text(
                                              service.name,
                                              style: textTheme.labelMedium
                                                  ?.copyWith(
                                                    color: isPackage
                                                        ? kPrimaryColor
                                                        : kBlueColor,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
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
                          ),
                        ),
                        if (reservation.isByCustomer)
                          const Row(
                            children: <Widget>[kGap20, WebReservationFlag()],
                          ),
                      ],
                    ),

                  // Specialist name
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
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
                          spacing: 8,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(specialist.name, style: textTheme.bodyLarge),

                            // Specialist position
                            SizedBox(
                              height: 30,
                              child: RoleChips(
                                roles: specialist.roles,
                                maxVisible: 1,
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
                            value: reservation.status.isCompleted
                                ? reservation.totalPrice
                                : (services.getTotalPrice +
                                      servicesPackages.getTotalPrice),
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
          ],
        ),
      ),
    );
  }
}
