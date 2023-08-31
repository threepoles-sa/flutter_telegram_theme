import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/currency_double.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../data/models/appointment.dart';
import '../data/models/service.dart';
import '../data/models/services_group.dart';

class AppointmentDetails extends StatelessWidget {
  final Appointment appointment;

  const AppointmentDetails({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final languageCode = WidgetsBinding.instance.platformDispatcher.views.first
        .platformDispatcher.locale.languageCode;
    final textTheme = Theme.of(context).textTheme;
    final textTitleStyle = textTheme.titleLarge;
    final textBodyStyle = textTheme.bodyMedium;
    const verticalSpace = SizedBox(height: 10);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              children: [
                verticalSpace,
                Text(
                  locale.services,
                  style: textTitleStyle,
                ),
                // Services packages
                for (ServicesGroup servicesGroup in appointment.servicesGroup)
                  Column(
                    children: [
                      verticalSpace,
                      Text(
                        "- ${servicesGroup.getServicesGroupName(languageCode)}",
                        style: textBodyStyle,
                      ),
                    ],
                  ),

                // Services
                for (Service service in appointment.services)
                  Column(
                    children: [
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
              children: [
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
