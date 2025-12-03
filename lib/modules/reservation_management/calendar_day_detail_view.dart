import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/gradient_background.dart';
import 'package:salon_template/widgets/reservation_card.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';

@RoutePage()
class CalendarDayDetailView extends StatelessWidget {
  final DateTime date;
  final List<Reservation> reservations;
  final List<User> specialists;
  final List<Service> allServices;
  final List<ServicesPackage> allServicesPackages;
  final String currency;
  final String timeFormat;
  final String dateFormat;
  final Function(Reservation reservation)? onReservationUpdated;

  const CalendarDayDetailView({
    required this.date,
    required this.reservations,
    required this.specialists,
    required this.allServices,
    required this.allServicesPackages,
    required this.currency,
    required this.timeFormat,
    required this.dateFormat,
    this.onReservationUpdated,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.appRouter;

    return GradientBackground(
      color: kPrimaryColor.withAlpha(100),
      child: Scaffold(
        backgroundColor: kTransparent,
        appBar: AppBar(
          title: Text(
            date.formatDateWithRelativeInfo(
              dateFormat: dateFormat,
              languageCode: languageCode,
            ),
          ),
          backgroundColor: Colors.transparent,
        ),
        body: Hero(
          tag: 'day-${date.year}-${date.month}-${date.day}',
          child: Material(
            color: kTransparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Header with count
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      Text(
                        LocaleKeys.the_reservations.tr(),
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: kPrimaryColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${reservations.length}',
                          style: textTheme.titleMedium?.copyWith(
                            color: kWhiteColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Reservations list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: reservations.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Reservation reservation = reservations[index];
                      final User specialist =
                          specialists.firstWhereOrNull(
                            (User element) =>
                                element.id == reservation.specialistId,
                          ) ??
                          specialists.firstOrNull ??
                          kNullUser;
                      final User createdBy =
                          specialists.firstWhereOrNull(
                            (User element) =>
                                element.id == reservation.createdBy,
                          ) ??
                          specialists.firstOrNull ??
                          kNullUser;
                      final List<Service> services = reservation.services;
                      final List<ServicesPackage> servicesPackages = reservation.servicesPackage;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ReservationCard(
                          currency: currency,
                          timeFormat: timeFormat,
                          dateFormat: dateFormat,
                          showDate: false,
                          reservation: reservation,
                          specialist: specialist,
                          services: services,
                          servicesPackages: servicesPackages,
                          onPress: () => appRouter.push(
                            ReservationDetailsRoute(
                              id: reservation.id ?? '',
                              reservation: reservation,
                              specialist: specialist,
                              createdBy: createdBy,
                              onReservationUpdated: onReservationUpdated,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
