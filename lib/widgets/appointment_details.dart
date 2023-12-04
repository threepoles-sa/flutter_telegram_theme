import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/currency_double.dart';
import 'package:salon_template/data/models/appointment.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class AppointmentDetails extends StatelessWidget {
  final Appointment appointment;

  const AppointmentDetails({required this.appointment, super.key});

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
          // Appointment time
          verticalSpace,
          Text(
            LocaleKeys.time.tr(),
            style: textTitleStyle,
          ),
          verticalSpace,
          Text(
            '${LocaleKeys.start_date.tr()}: ${DateTimeUtilities.formatDate(appointment.startTime)}',
            style: textBodyStyle,
          ),
          verticalSpace,
          Text(
            '${LocaleKeys.start_time.tr()}: ${DateTimeUtilities.formatDateToTime(
              date: appointment.startTime,
            )}',
            style: textBodyStyle,
          ),

          // All services
          verticalSpace,
          if (appointment.servicesPackage.isNotEmpty &&
              appointment.services.isNotEmpty)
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
                for (ServicesPackage servicesGroup
                    in appointment.servicesPackage)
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
                for (Service service in appointment.services)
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

          // Appointment cost
          verticalSpace,
          Text(
            LocaleKeys.cost.tr(),
            style: textTitleStyle,
          ),
          verticalSpace,
          Text(
            '${LocaleKeys.total.tr()}: ${appointment.totalPrice.toCurrency} ${LocaleKeys.sar.tr()}',
            style: textBodyStyle,
          ),
          verticalSpace,
          if (appointment.discount > 0)
            Column(
              children: <Widget>[
                Text(
                  '${LocaleKeys.discount.tr()}: ${appointment.discount.toCurrency} ${LocaleKeys.sar.tr()}',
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
