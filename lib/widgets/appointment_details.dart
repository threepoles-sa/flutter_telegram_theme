import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/currency_double.dart';
import 'package:salon_template/data/models/appointment.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/l10n/l10n_extension.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class AppointmentDetails extends StatelessWidget {
  final Appointment appointment;

  const AppointmentDetails({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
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
            l10n.time,
            style: textTitleStyle,
          ),
          verticalSpace,
          Text(
            '${l10n.start_date}: ${DateTimeUtilities.formatDate(appointment.startTime)}',
            style: textBodyStyle,
          ),
          verticalSpace,
          Text(
            '${l10n.start_time}: ${DateTimeUtilities.formatDateToTime(date: appointment.startTime, l10n: l10n)}',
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
                  l10n.services,
                  style: textTitleStyle,
                ),
                // Services packages
                for (ServicesPackage servicesGroup in appointment.servicesPackage)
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
                        '- ${service.getName(l10n.app_language)}',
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
            l10n.cost,
            style: textTitleStyle,
          ),
          verticalSpace,
          Text(
            '${l10n.total}: ${appointment.totalPrice.toCurrency} ${l10n.sar}',
            style: textBodyStyle,
          ),
          verticalSpace,
          if (appointment.discount > 0)
            Column(
              children: <Widget>[
                Text(
                  '${l10n.discount}: ${appointment.discount.toCurrency} ${l10n.sar}',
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
