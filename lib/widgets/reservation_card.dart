import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class ReservationCard extends StatelessWidget {
  final RequestStatus requestState;
  final Reservation reservation;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;
  final Map<User, List<AbstractService>>? specialistServicesMap;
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
    this.specialistServicesMap,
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
    final bool isLtr = context.isLtr;
    final bool isFromWeb = reservation.byCustomer;
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    const BorderRadius radius = BorderRadius.all(Radius.circular(12));
    // Use TimezoneService to compare dates in the salon's timezone
    final ITimezoneService _timezoneService = GetIt.I<ITimezoneService>();
    final String? salonCountry = GetIt.I<AppServices>().salon?.countryCode;

    final DateTime currentSalonTime = _timezoneService.nowInTimezone(
      salonCountry,
    );
    final DateTime currentSalonDate = DateTime(
      currentSalonTime.year,
      currentSalonTime.month,
      currentSalonTime.day,
    );

    final DateTime reservationSalonTime = _timezoneService.utcToLocalTime(
      reservation.startTime,
      salonCountry,
    );

    final DateTime reservationDate = DateTime(
      reservationSalonTime.year,
      reservationSalonTime.month,
      reservationSalonTime.day,
    );

    // True if reservation is on any future day (tomorrow or later) and isn't completed.
    final bool isReservationInNextDays =
        reservationDate.isAfter(currentSalonDate) &&
        !reservation.status.isCompleted;

    // badge variables
    final Color badgeColor = reservation.badgeColor(
      referenceTime: currentSalonTime,
    );
    final String badgeString = reservation.badgeString(
      referenceTime: currentSalonTime,
    );

    final TextStyle servicesTextStyle = TextStyle(
      color: context.appColors.onSurfaceTertiary,
      fontSize: 11,
      fontWeight: FontWeight.normal,
    );

    final Widget separator = Container(
      width: 2,
      height: 20,
      color: isReservationInNextDays ? context.appColors.primaryContainer : context.appColors.surface,
    );

    return GestureDetector(
      onTap: onPress ?? () {},
      // Note: Using Container instead of AnimatedContainer because
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: radius,
        ),
        foregroundDecoration: BoxDecoration(
          // color: kWhiteColor,
          border: GradientBoxBorder(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isSelected
                  ? <Color>[context.appColors.primary, context.appColors.primary]
                  : <Color>[context.appColors.primary, context.appColors.primary.withOpacity(0.6)],
            ),
            // Thicker border when selected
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
                // Reservation number, time, and web reservation flag
                Skeleton.shade(
                  child: IntrinsicHeight(
                    child: Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: isFromWeb
                              ? isLtr
                                    ? BoxDecoration(
                                        color: isReservationInNextDays
                                            ? kTransparent
                                            : context.appColors.primaryContainer,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(8),
                                          topRight: Radius.circular(0),
                                          bottomLeft: Radius.circular(8),
                                          bottomRight: Radius.circular(0),
                                        ),

                                        border: Border.all(
                                          color: context.appColors.primaryContainer,
                                          width: 1,
                                        ),
                                      )
                                    : BoxDecoration(
                                        color: isReservationInNextDays
                                            ? kTransparent
                                            : context.appColors.primaryContainer,
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(0),
                                          topRight: Radius.circular(8),
                                          bottomLeft: Radius.circular(0),
                                          bottomRight: Radius.circular(8),
                                        ),
                                        border: Border.all(
                                          color: context.appColors.primaryContainer,
                                          width: 1,
                                        ),
                                      )
                              : BoxDecoration(
                                  color: isReservationInNextDays
                                      ? kTransparent
                                      : context.appColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: context.appColors.primaryContainer,
                                    width: 1,
                                  ),
                                ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              if (requestState.isFailure)
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 30,
                                  color: context.appColors.warning,
                                )
                              else ...<Widget>[
                                Text(
                                  reservation.id.toString(),
                                  style: textTheme.titleLarge!.copyWith(
                                    height: 1,
                                  ),
                                ),
                                Text(
                                  '#',
                                  style: textTheme.titleLarge!.copyWith(
                                    height: 1,
                                  ),
                                ),
                              ],
                              kGap8,

                              // Vertical divider (simple container for consistent layout)
                              separator,
                              kGap8,

                              // Date and time
                              if (showDate) ...<Widget>[
                                Text(
                                  reservation.startTime.formatDate(
                                    dateFormat: dateFormat,
                                  ),
                                  style: textTheme.titleLarge!.copyWith(
                                    height: 1,
                                  ),
                                ),
                                kGap8,
                                separator,
                                kGap8,
                              ],

                              Text(
                                reservation.startTime.formatDateToTime(
                                  timeFormat: timeFormat,
                                ),
                                style: textTheme.titleLarge!.copyWith(
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Web reservation flag
                        if (isFromWeb)
                          FractionallySizedBox(
                            heightFactor: 1,
                            child: CustomTooltip(
                              message: LocaleKeys
                                  .reservation_created_from_booking_site
                                  .tr(),
                              icon: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: isLtr
                                    ? BoxDecoration(
                                        // color: kPrimaryColor.withValues(alpha: 0.25),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(0),
                                          topRight: Radius.circular(8),
                                          bottomLeft: Radius.circular(0),
                                          bottomRight: Radius.circular(8),
                                        ),
                                        border: Border(
                                          bottom: BorderSide(
                                            color: context.appColors.primaryContainer,
                                            width: 1,
                                          ),
                                          top: BorderSide(
                                            color: context.appColors.primaryContainer,
                                            width: 1,
                                          ),
                                           right: BorderSide(
                                            color: context.appColors.primaryContainer,
                                            width: 1,
                                          ),
                                        ),
                                      )
                                    : BoxDecoration(
                                        // color: kPrimaryColor.withValues(alpha: 0.25),
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(8),
                                          topRight: Radius.circular(0),
                                          bottomLeft: Radius.circular(8),
                                          bottomRight: Radius.circular(0),
                                        ),
                                        border: Border(
                                          bottom: BorderSide(
                                            color: context.appColors.primaryContainer,
                                            width: 1,
                                          ),
                                          top: BorderSide(
                                            color: context.appColors.primaryContainer,
                                            width: 1,
                                          ),
                                          left: BorderSide(
                                            color: context.appColors.primaryContainer,
                                            width: 1,
                                          ),
                                        ),
                                      ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Center(
                                      child: Icon(
                                        FontAwesomeIcons.link,
                                        size: 14,
                                        color: kDarkGreenColor,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        LocaleKeys.web_reservation.tr(),
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(
                                              color: kDarkGreenColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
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
                ),


                // Smart payment flag
                if (reservation.isPaidSmart)
                  CustomTooltip(
                    message: LocaleKeys.smart_payment_tooltip.tr(),
                    preferBelow: false,
                    showDuration: const Duration(seconds: 10),
                    size: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    icon: const Icon(
                      Icons.verified_rounded,
                      size: 16,
                      color: kDarkGreenColor,
                    ),
                  ),

                // Reservation status
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: <Widget>[
                      Flexible(
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 90),
                          child: Skeleton.unite(
                            child: requestState.isFailure
                                ? Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 8,
                                    ),
                                    child: TextButton.icon(
                                      onPressed: onPress,
                                      icon: Icon(
                                        Icons.refresh_rounded,
                                        size: 16,
                                        color: context.appColors.warning,
                                      ),
                                      label: Text(
                                        LocaleKeys.retry.tr(),
                                        style: textTheme.labelSmall?.copyWith(
                                          color: context.appColors.warning,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        minimumSize: const Size(0, 0),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                        foregroundColor: context.appColors.warning,
                                      ),
                                    ),
                                  )
                                : Row(
                                    spacing: 6,
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      // Status text
                                      Flexible(
                                        fit: FlexFit.loose,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 4,
                                          ),
                                          child: Text(
                                            requestState.isFailure
                                                ? LocaleKeys.request_failed.tr()
                                                : badgeString,
                                            style: textTheme.titleSmall
                                                ?.copyWith(height: 1),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),

                                      // Status badge
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: requestState.isFailure
                                              ? context.appColors.warning
                                              : badgeColor,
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

            // Body
            Row(
              spacing: 12,
              children: <Widget>[
                // Client Image
                CircleAvatar(
                  radius: 18,
                  backgroundColor: context.appColors.surfaceContainer,
                  backgroundImage: reservation.client?.avatarUrl.isBlank ?? true
                      ? kPersonPlaceholder.image
                      : CachedNetworkImageProvider(
                          reservation.client!.avatarUrl!,
                        ),
                ),

                // Client Info
                _buildClientInfo(context, textTheme),

                // Spacer
                const Spacer(),

                // Total price
                MoneyText(
                  currency: currency,
                  value: reservation.totalPrice ?? reservation.actualPrice,
                  valueStyle: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            // Specialist Image and services
            Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                // Services section
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _buildServicesSection(context, servicesTextStyle),
                  ),
                ),

                // Specialist image
                Padding(
                  padding: horizontalPadding,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: context.appColors.surfaceContainer,
                    backgroundImage: specialist.imgUrl.isBlank
                        ? kPersonPlaceholder.image
                        : CachedNetworkImageProvider(specialist.imgUrl!),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientInfo(BuildContext context, TextTheme textTheme) {
    if (reservation.client == null) {
      return Text(
        LocaleKeys.no_client_data.tr(),
        style: textTheme.bodyMedium?.copyWith(color: context.appColors.onSurfaceTertiary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          reservation.client?.name ?? LocaleKeys.there_is_no_client_found.tr(),
          style: textTheme.bodyMedium,
        ),
        if (reservation.client?.phoneNumber.isNotBlank ?? false)
          Text(
            reservation.client?.fullPhoneNumber.formatPhoneNumber ?? '',
            style: textTheme.bodyMedium?.copyWith(color: context.appColors.onSurfaceTertiary),
            textDirection: TextDirection.ltr,
          ),
      ],
    );
  }

  Widget _buildServicesSection(
    BuildContext context,
    TextStyle servicesTextStyle,
  ) {
    if (servicesPackages.isNotEmpty || services.isNotEmpty) {
      return SizedBox(
        height: 24,
        child: OverflowView.flexible(
          spacing: 8,
          direction: Axis.horizontal,
          children: <AbstractService>[...servicesPackages, ...services]
              .map(
                (AbstractService service) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: context.appColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(service.name, style: servicesTextStyle),
                  ),
                ),
              )
              .toList(),
          builder: (BuildContext context, int remainingItemCount) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: context.appColors.surfaceContainer, width: 1),
            ),
            child: Text('+$remainingItemCount', style: servicesTextStyle),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: context.appColors.surfaceContainer, width: 1),
      ),
      child: Text(
        LocaleKeys.no_services_selected.tr(),
        style: servicesTextStyle,
      ),
    );
  }
}
