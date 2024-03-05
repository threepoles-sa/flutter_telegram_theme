import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class ReservationDetails extends StatelessWidget {
  final Reservation reservation;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;

  const ReservationDetails(
      {required this.reservation,
      required this.services,
      required this.servicesPackages,
      super.key});

  @override
  Widget build(BuildContext context) {
    final String languageCode = WidgetsBinding.instance.platformDispatcher.views
        .first.platformDispatcher.locale.languageCode;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final TextStyle? textTitleStyle = textTheme.titleLarge;
    final TextStyle? textBodyStyle = textTheme.bodyMedium;
    const SizedBox verticalSpace = SizedBox(height: 10);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Reservation time
          verticalSpace,
          Text(
            LocaleKeys.time.tr(),
            style: textTitleStyle,
          ),
          verticalSpace,
          Text(
            '${LocaleKeys.start_date.tr()}: ${DateTimeUtilities.formatDate(reservation.startTime)}',
            style: textBodyStyle,
          ),
          verticalSpace,
          Text(
            '${LocaleKeys.start_time.tr()}: ${DateTimeUtilities.formatDateToTime(
              date: reservation.startTime,
            )}',
            style: textBodyStyle,
          ),

          // All services
          verticalSpace,
          if (services.isNotEmpty && servicesPackages.isNotEmpty)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                verticalSpace,
                Text(
                  LocaleKeys.services.tr(),
                  style: textTitleStyle,
                ),
                // Services packages
                for (ServicesPackage servicesGroup in servicesPackages)
                  Column(
                    children: <Widget>[
                      verticalSpace,
                      Text(
                        '- ${servicesGroup.getName(languageCode)}',
                        style: textBodyStyle,
                      ),
                    ],
                  ),

                // Services
                for (Service service in services)
                  Column(
                    children: <Widget>[
                      verticalSpace,
                      Text(
                        '- ${service.getName(LocaleKeys.app_language.tr())}',
                        style: textBodyStyle,
                      ),
                    ],
                  ),

                verticalSpace,
              ],
            ),

          // Reservation cost
          verticalSpace,
          Text(
            LocaleKeys.cost.tr(),
            style: textTitleStyle,
          ),
          verticalSpace,
          Text(
            '${LocaleKeys.total.tr()}: ${reservation.totalPrice.toCurrency} ${LocaleKeys.sar.tr()}',
            style: textBodyStyle,
          ),
          verticalSpace,
          if (reservation.discount > 0)
            Column(
              children: <Widget>[
                Text(
                  '${LocaleKeys.discount.tr()}: ${reservation.discount.toCurrency} ${LocaleKeys.sar.tr()}',
                  style: textBodyStyle,
                ),
                verticalSpace,
              ],
            ),
        ],
      ),
    );
  }
}
