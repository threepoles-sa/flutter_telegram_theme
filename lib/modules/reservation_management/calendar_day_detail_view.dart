import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';
import 'package:salon_template/widgets/reservation_card.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';

/// Inline day detail view with horizontal day selector header
/// Used when expanding a day from week/3-day/month views
class CalendarDayDetailView extends StatefulWidget {
  final DateTime selectedDay;
  final List<DateTime> contextDates;
  final List<Reservation> allReservations;
  final List<User> specialists;
  final List<Service> allServices;
  final List<ServicesPackage> allServicesPackages;
  final String currency;
  final String timeFormat;
  final String dateFormat;
  final Function(Reservation reservation)? onReservationUpdated;
  final VoidCallback onCollapse;
  final ValueChanged<DateTime> onDayChanged;
  final String? selectedReservationId;

  const CalendarDayDetailView({
    required this.selectedDay,
    required this.contextDates,
    required this.allReservations,
    required this.specialists,
    required this.allServices,
    required this.allServicesPackages,
    required this.currency,
    required this.timeFormat,
    required this.dateFormat,
    required this.onCollapse,
    required this.onDayChanged,
    this.onReservationUpdated,
    this.selectedReservationId,
    super.key,
  });

  @override
  State<CalendarDayDetailView> createState() => _CalendarDayDetailViewState();
}

class _CalendarDayDetailViewState extends State<CalendarDayDetailView> {
  late ScrollController _dayScrollController;

  @override
  void initState() {
    super.initState();
    _dayScrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedDay();
    });
  }

  @override
  void didUpdateWidget(CalendarDayDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDay != widget.selectedDay) {
      _scrollToSelectedDay();
    }
  }

  void _scrollToSelectedDay() {
    final int index = widget.contextDates.indexWhere(
      (DateTime d) =>
          d.year == widget.selectedDay.year &&
          d.month == widget.selectedDay.month &&
          d.day == widget.selectedDay.day,
    );
    if (index != -1 && _dayScrollController.hasClients) {
      const double itemWidth = 80.0;
      final double offset =
          (index * itemWidth) -
          (MediaQuery.of(context).size.width / 2) +
          (itemWidth / 2);
      _dayScrollController.animateTo(
        offset.clamp(0.0, _dayScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _dayScrollController.dispose();
    super.dispose();
  }

  List<Reservation> _getReservationsForDay(DateTime day) =>
      widget.allReservations.where((Reservation reservation) {
        final DateTime date = reservation.startTime;
        return date.year == day.year &&
            date.month == day.month &&
            date.day == day.day;
      }).toList();

  bool _isToday(DateTime date) {
    final DateTime today = DateTimeUtils.getCurrentTimeInSalonTimezone();
    return today.year == date.year &&
        today.month == date.month &&
        today.day == date.day;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.appRouter;
    final List<Reservation> reservations = _getReservationsForDay(
      widget.selectedDay,
    );

    return Material(
      color: kWhiteColor,
      child: Column(
        children: <Widget>[
          // Header with horizontal day selector
          Container(
            decoration: BoxDecoration(
              color: kWhiteColor,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: kBlackColor.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: <Widget>[
                  // Top bar with collapse button and title
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          onPressed: widget.onCollapse,
                          tooltip: LocaleKeys.close.tr(),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.selectedDay.formatDateWithRelativeInfoLatin(
                              dateFormat: widget.dateFormat,
                              languageCode: languageCode,
                            ),
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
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
                  // Horizontal day selector
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      controller: _dayScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: widget.contextDates.length,
                      itemBuilder: (BuildContext context, int index) {
                        final DateTime date = widget.contextDates[index];
                        final bool isSelected = _isSameDay(
                          date,
                          widget.selectedDay,
                        );
                        final bool isToday = _isToday(date);
                        final int dayReservations = _getReservationsForDay(
                          date,
                        ).length;

                        final Widget dayTile = Container(
                          width: 72,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: <Color>[
                                      kPrimaryColor,
                                      kPrimaryColor.withOpacity(0.8),
                                    ],
                                  )
                                : null,
                            color: isSelected
                                ? null
                                : (isToday
                                      ? kPrimaryColor.withOpacity(0.1)
                                      : kLighterGrayColor.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? kPrimaryColor
                                  : (isToday
                                        ? kPrimaryColor.withOpacity(0.5)
                                        : kTransparent),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                date.formatWithLatinDigits('EEE', languageCode),
                                style: textTheme.bodySmall?.copyWith(
                                  color: isSelected
                                      ? kWhiteColor
                                      : kGrayColor500,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${date.day}',
                                style: textTheme.titleLarge?.copyWith(
                                  color: isSelected ? kWhiteColor : kBlackColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              if (dayReservations > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? kWhiteColor.withOpacity(0.3)
                                        : kPrimaryColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$dayReservations',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: isSelected
                                          ? kWhiteColor
                                          : kPrimaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );

                        return GestureDetector(
                          onTap: () => widget.onDayChanged(date),
                          child: isSelected
                              ? Hero(
                                  tag:
                                      'day-${date.year}-${date.month}-${date.day}',
                                  flightShuttleBuilder: kFlightShuttleBuilder,
                                  createRectTween: (Rect? begin, Rect? end) =>
                                      CustomRectTween(begin: begin, end: end),
                                  child: Material(
                                    type: MaterialType.transparency,
                                    child: dayTile,
                                  ),
                                )
                              : dayTile,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Reservations list
          Expanded(
            child: reservations.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.event_busy,
                          size: 64,
                          color: kGrayColor500.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          LocaleKeys.there_are_no_appointments.tr(),
                          style: textTheme.titleMedium?.copyWith(
                            color: kGrayColor500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: reservations.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Reservation reservation = reservations[index];
                      final User specialist =
                          widget.specialists.firstWhereOrNull(
                            (User element) =>
                                element.id == reservation.specialistId,
                          ) ??
                          widget.specialists.firstOrNull ??
                          kNullUser;
                      final User createdBy =
                          widget.specialists.firstWhereOrNull(
                            (User element) =>
                                element.id == reservation.createdBy,
                          ) ??
                          widget.specialists.firstOrNull ??
                          kNullUser;
                      final List<Service> services = reservation.services;
                      final List<ServicesPackage> servicesPackages =
                          reservation.servicesPackage;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ReservationCard(
                          key: ValueKey(reservation.id),
                          isSelected: widget.selectedReservationId ==
                              reservation.id,
                          currency: widget.currency,
                          timeFormat: widget.timeFormat,
                          dateFormat: widget.dateFormat,
                          showDate: false,
                          reservation: reservation,
                          specialist: specialist,
                          services: services,
                          servicesPackages: servicesPackages,
                          onPress: () => appRouter.navigate(
                            ReservationDetailsRoute(
                              id: reservation.id ?? '',
                              reservation: reservation,
                              specialist: specialist.copyWith(),
                              createdBy: createdBy.copyWith(),
                              onReservationUpdated: widget.onReservationUpdated,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
