import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/helper/date_time_utils.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class ReservationDetails extends StatelessWidget {
  final Reservation reservation;
  final List<Service> services;
  final List<ServicesPackage> servicesPackages;
  final String currency;

  const ReservationDetails({
    required this.reservation,
    required this.services,
    required this.servicesPackages,
    required this.currency,
    super.key,
  });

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
            '${LocaleKeys.start_date.tr()}: ${DateTimeUtils.formatDate(reservation.startTime)}',
            style: textBodyStyle,
          ),
          verticalSpace,
          Text(
            '${LocaleKeys.start_time.tr()}: ${DateTimeUtils.formatDateToTime(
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
                        '- ${servicesGroup.name.tr()}',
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
                        '- ${service.name}',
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
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                '${LocaleKeys.total.tr()}:',
                style: textBodyStyle,
              ),
              
              MoneyText(
                currency: currency,
                value: reservation.totalPrice,
                valueStyle: textBodyStyle,
              ),
            ],
          ),
          verticalSpace,
          if (reservation.discount > 0)
            Column(
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${LocaleKeys.discount.tr()}:',
                      style: textBodyStyle,
                    ),
                    
                    MoneyText(
                      currency: currency,
                      value: reservation.discount,
                      valueStyle: textBodyStyle,
                    ),
                  ],
                ),
                verticalSpace,
              ],
            ),
        ],
      ),
    );
  }
}
