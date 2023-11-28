import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:salon_template/data/extensions/currency_double.dart';
import 'package:salon_template/data/models/appointment.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class AppointmentDetails extends StatelessWidget {
  final Appointment appointment;

  const AppointmentDetails({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? locale = AppLocalizations.of(context);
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
            locale!.time,
            style: textTitleStyle,
          ),
          verticalSpace,
          Text(
            "${locale.start_date}: ${DateTimeUtilities.formatDate(appointment.startTime)}",
            style: textBodyStyle,
          ),
          verticalSpace,
          Text(
            "${locale.start_time}: ${DateTimeUtilities.formatDateToTime(locale, appointment.startTime)}",
            style: textBodyStyle,
          ),

          // All services
          verticalSpace,
          if (appointment.servicesGroup.isNotEmpty &&
              appointment.services.isNotEmpty)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                verticalSpace,
                Text(
                  locale.services,
                  style: textTitleStyle,
                ),
                // Services packages
                for (ServicesPackage servicesGroup in appointment.servicesGroup)
                  Column(
                    children: <Widget>[
                      verticalSpace,
                      Text(
                        "- ${servicesGroup.getName(languageCode)}",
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
                        "- ${service.getName(locale.app_language)}",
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
            locale.cost,
            style: textTitleStyle,
          ),
          verticalSpace,
          Text(
            "${locale.total}: ${appointment.totalPrice.toCurrency()} ${locale.sar}",
            style: textBodyStyle,
          ),
          verticalSpace,
          if (appointment.discount > 0)
            Column(
              children: <Widget>[
                Text(
                  "${locale.discount}: ${appointment.discount.toCurrency()} ${locale.sar}",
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
