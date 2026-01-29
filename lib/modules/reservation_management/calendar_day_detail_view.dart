import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';
import 'package:salon_template/widgets/reservation_card.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

/// Inline day detail view with horizontal day selector header
/// Used when expanding a day from week/3-day/month views
class CalendarDayDetailView extends StatefulWidget {
  final DateTime selectedDay;
  final List<DateTime> contextDates;
  final bool isLoading;
  final List<Reservation> allReservations;
  final List<User> specialists;
  final List<Service> allServices;
  final List<ServicesPackage> allServicesPackages;
  final String currency;
  final String timeFormat;
  final String dateFormat;
  final Function(Reservation reservation)? onReservationUpdated;
  final VoidCallback? onCollapse;
  final ValueChanged<DateTime> onDayChanged;
  final Future<IndicatorResult> Function()? onRefresh;
  final Map<String, List<Reservation>>? reservationsByDay;
  final bool removeTopBar;
  final String? selectedReservationId;

  const CalendarDayDetailView({
    required this.allReservations,
    required this.specialists,
    required this.allServices,
    required this.allServicesPackages,
    required this.currency,
    required this.timeFormat,
    required this.dateFormat,
    required this.selectedDay,
    required this.contextDates,
    required this.onDayChanged,
    this.isLoading = false,
    this.onCollapse,
    this.onReservationUpdated,
    this.onRefresh,
    this.reservationsByDay,
    this.removeTopBar = false,
    this.selectedReservationId,
    super.key,
  });

  @override
  State<CalendarDayDetailView> createState() => _CalendarDayDetailViewState();
}

class _CalendarDayDetailViewState extends State<CalendarDayDetailView> {
  final DateTime now = DateTimeUtils.getCurrentTimeInSalonTimezone();
  late final String timeFormat = widget.timeFormat;
  late final String dateFormat = widget.dateFormat;
  late ScrollController _dayScrollController;
  final EasyRefreshController _refreshController = EasyRefreshController();
  Map<String, List<Reservation>> _reservationsByDay =
      <String, List<Reservation>>{};
  late List<DateTime> _selectorDates;
  bool _isTodayTileVisible = true;
  bool _didInitialJump = false;
  bool _isLoadingMoreDays = false;

  @override
  void initState() {
    super.initState();
    _dayScrollController = ScrollController();
    _dayScrollController.addListener(_handleDayScroll);
    _selectorDates = widget.contextDates.isNotEmpty
        ? widget.contextDates
        : _buildWeekWindowDates(widget.selectedDay);
    _reservationsByDay =
        widget.reservationsByDay ??
        _groupReservationsByDay(widget.allReservations);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _jumpToSelectedDay();
      _updateTodayTileVisibility();
    });
  }

  @override
  void didUpdateWidget(CalendarDayDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDay != widget.selectedDay) {
      _scrollToSelectedDay();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateTodayTileVisibility();
      });
    }
    if (oldWidget.contextDates != widget.contextDates) {
      _selectorDates = widget.contextDates.isNotEmpty
          ? widget.contextDates
          : _buildWeekWindowDates(widget.selectedDay);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _updateTodayTileVisibility();
      });
    }
    if (oldWidget.reservationsByDay != widget.reservationsByDay) {
      _reservationsByDay =
          widget.reservationsByDay ??
          _groupReservationsByDay(widget.allReservations);
    } else if (oldWidget.allReservations != widget.allReservations) {
      _reservationsByDay =
          widget.reservationsByDay ??
          _groupReservationsByDay(widget.allReservations);
    }
  }

  void _scrollToSelectedDay() {
    if (!_dayScrollController.hasClients) {
      return;
    }

    final int index = _selectorDates.indexWhere(
      (DateTime d) =>
          d.year == widget.selectedDay.year &&
          d.month == widget.selectedDay.month &&
          d.day == widget.selectedDay.day,
    );

    if (index == -1) {
      return;
    }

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

  void _jumpToSelectedDay() {
    if (_didInitialJump || !_dayScrollController.hasClients) {
      return;
    }

    final int index = _selectorDates.indexWhere(
      (DateTime d) =>
          d.year == widget.selectedDay.year &&
          d.month == widget.selectedDay.month &&
          d.day == widget.selectedDay.day,
    );

    if (index == -1) {
      return;
    }

    const double itemWidth = 80.0;
    final double offset =
        (index * itemWidth) -
        (MediaQuery.of(context).size.width / 2) +
        (itemWidth / 2);

    _dayScrollController.jumpTo(
      offset.clamp(0.0, _dayScrollController.position.maxScrollExtent),
    );
    _didInitialJump = true;
  }

  void _handleDayScroll() {
    _updateTodayTileVisibility();
    _maybeLoadMoreDays();
  }

  void _maybeLoadMoreDays() {
    if (!_dayScrollController.hasClients || _isLoadingMoreDays) return;

    const double threshold = 200.0;
    final double maxExtent = _dayScrollController.position.maxScrollExtent;
    final double offset = _dayScrollController.offset;
    if (maxExtent - offset <= threshold) {
      _appendNextWeek();
      return;
    }

    // If user scrolls near the start (left edge), prepend previous days
    if (offset <= threshold) {
      _prependPreviousWeek();
    }
  }

  void _appendNextWeek() {
    if (_isLoadingMoreDays) return;
    _isLoadingMoreDays = true;

    final DateTime last = _selectorDates.last;
    final List<DateTime> nextWeek = List<DateTime>.generate(
      7,
      (int index) => last.add(Duration(days: index + 1)),
    );

    setState(() {
      _selectorDates = <DateTime>[..._selectorDates, ...nextWeek];
    });

    _isLoadingMoreDays = false;
  }

  void _prependPreviousWeek() {
    if (_isLoadingMoreDays) return;
    if (!_dayScrollController.hasClients) return;
    _isLoadingMoreDays = true;

    final DateTime first = _selectorDates.first;
    // Generate 7 previous days, then reverse to keep ascending order
    final List<DateTime> prevWeek = List<DateTime>.generate(
      7,
      (int index) => first.subtract(Duration(days: index + 1)),
    ).reversed.toList();

    const double itemWidth = 80.0;
    final double addedOffset = itemWidth * prevWeek.length;
    final double currentOffset = _dayScrollController.offset;

    setState(() {
      _selectorDates = <DateTime>[...prevWeek, ..._selectorDates];
    });

    // After the frame, adjust the scroll position so the viewport stays visually the same
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_dayScrollController.hasClients) {
        _isLoadingMoreDays = false;
        return;
      }

      final double target = (currentOffset + addedOffset).clamp(
        0.0,
        _dayScrollController.position.maxScrollExtent,
      );

      try {
        await _dayScrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
        );
      } catch (_) {
        // If animation fails for any reason, fall back to an immediate jump.
        _dayScrollController.jumpTo(target);
      } finally {
        _isLoadingMoreDays = false;
      }
    });
  }

  void _updateTodayTileVisibility() {
    if (!_dayScrollController.hasClients) return;

    final DateTime today = DateTimeUtils.getCurrentTimeInSalonTimezone();
    final int todayIndex = _selectorDates.indexWhere(
      (DateTime d) =>
          d.year == today.year && d.month == today.month && d.day == today.day,
    );

    if (todayIndex == -1) {
      if (_isTodayTileVisible != false) {
        setState(() {
          _isTodayTileVisible = false;
        });
      }
      return;
    }

    const double itemWidth = 80.0;
    final double offset = _dayScrollController.offset;
    final double viewportWidth = MediaQuery.of(context).size.width;
    final int firstVisible = (offset / itemWidth).floor();
    final int lastVisible = ((offset + viewportWidth) / itemWidth).ceil() - 1;
    final bool visible =
        todayIndex >= firstVisible && todayIndex <= lastVisible;

    if (visible != _isTodayTileVisible) {
      setState(() {
        _isTodayTileVisible = visible;
      });
    }
  }

  @override
  void dispose() {
    _dayScrollController.removeListener(_handleDayScroll);
    _dayScrollController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  List<Reservation> _getReservationsForDay(DateTime day) =>
      _reservationsByDay[_dateKey(day)] ?? <Reservation>[];

  Map<String, List<Reservation>> _groupReservationsByDay(
    List<Reservation> reservations,
  ) {
    final Map<String, List<Reservation>> grouped =
        <String, List<Reservation>>{};
    for (final Reservation reservation in reservations) {
      final DateTime date = reservation.startTime;
      final String key = _dateKey(date);
      grouped.putIfAbsent(key, () => <Reservation>[]).add(reservation);
    }
    return grouped;
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  List<DateTime> _buildWeekWindowDates(DateTime reference) {
    final DateTime start = reference.subtract(const Duration(days: 7));
    return List<DateTime>.generate(
      15,
      (int index) => start.add(Duration(days: index)),
    );
  }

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
              top: false,
              bottom: false,
              child: Column(
                children: <Widget>[
                  // Top bar with collapse button and title
                  if (!widget.removeTopBar)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: SizedBox(
                        height: 40,
                        child: Row(
                          spacing: 8,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            if (widget.onCollapse != null)
                              IconButton(
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                ),
                                onPressed: widget.onCollapse,
                                tooltip: LocaleKeys.close.tr(),
                              ),

                            Expanded(
                              child: Text(
                                widget.selectedDay
                                    .formatDateWithRelativeInfoLatin(
                                      dateFormat: widget.dateFormat,
                                      languageCode: languageCode,
                                    ),
                                style: textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            // Container(
                            //   padding: const EdgeInsets.symmetric(
                            //     horizontal: 12,
                            //     vertical: 6,
                            //   ),
                            //   decoration: BoxDecoration(
                            //     color: kPrimaryColor,
                            //     borderRadius: BorderRadius.circular(12),
                            //   ),
                            //   child: Text(
                            //     '${reservations.length}',
                            //     style: textTheme.titleMedium?.copyWith(
                            //       color: kWhiteColor,
                            //       fontWeight: FontWeight.bold,
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                    ),

                  // Horizontal day selector
                  SizedBox(
                    height: 90,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        // Today button
                        SuperAnimatedVisibility(
                          visible:
                              !_isToday(widget.selectedDay) ||
                              !_isTodayTileVisible,
                          animations: <SuperAnimationStep>[
                            const SuperAnimationStep.scale(
                              begin: 0.80,
                              end: 1.0,
                              curve: Curves.easeOut,
                            ),
                            const SuperAnimationStep.size(
                              begin: 0.0,
                              end: 1.0,
                              axisAlignment: 0,
                              axis: Axis.horizontal,
                              curve: Curves.easeOut,
                            ),
                            const SuperAnimationStep.fade(
                              begin: 0,
                              end: 1,
                              curve: Curves.easeOut,
                            ),
                          ],

                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: FloatingActionButton(
                                mini: true,
                                elevation: 0,
                                onPressed: () {
                                  final DateTime today =
                                      DateTimeUtils.getCurrentTimeInSalonTimezone();
                                  widget.onDayChanged(today);
                                  WidgetsBinding.instance.addPostFrameCallback((
                                    _,
                                  ) {
                                    _scrollToSelectedDay();
                                  });
                                },
                                tooltip: LocaleKeys.today.tr(),
                                heroTag: 'resetToTodayButton',
                                child: const Icon(Icons.today, size: 20),
                              ),
                            ),
                          ),
                        ),

                        // Day tiles list
                        Expanded(
                          child: ListView.builder(
                            controller: _dayScrollController,
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            itemCount: _selectorDates.length,
                            itemBuilder: (BuildContext context, int index) {
                              final DateTime date = _selectorDates[index];
                              final bool isSelected = _isSameDay(
                                date,
                                widget.selectedDay,
                              );
                              final bool isDifferentMonth =
                                  date.year != now.year ||
                                  date.month != now.month;
                              final bool isToday = _isToday(date);

                              final Widget dayTile = Container(
                                width: 72,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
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
                                            : kLighterGrayColor.withOpacity(
                                                0.3,
                                              )),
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
                                  spacing: 2,
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      // Show month abbreviation for days that belong
                                      // to previous/next months relative to the
                                      // selected day, otherwise show weekday.
                                      isDifferentMonth
                                          ? date.formatWithLatinDigits(
                                              'MMM',
                                              languageCode,
                                            )
                                          : date.formatWithLatinDigits(
                                              'EEE',
                                              languageCode,
                                            ),
                                      style: textTheme.bodySmall?.copyWith(
                                        color: isSelected
                                            ? kWhiteColor
                                            : kGrayColor500,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),

                                    Text(
                                      '${date.day}',
                                      style: textTheme.titleLarge?.copyWith(
                                        color: isSelected
                                            ? kWhiteColor
                                            : kBlackColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    // if (dayReservations > 0)
                                    //   Container(
                                    //     padding: const EdgeInsets.symmetric(
                                    //       horizontal: 8,
                                    //       vertical: 1,
                                    //     ),
                                    //     decoration: BoxDecoration(
                                    //       color: isSelected
                                    //           ? kWhiteColor.withOpacity(0.3)
                                    //           : kPrimaryColor.withOpacity(0.2),
                                    //       borderRadius: BorderRadius.circular(
                                    //         8,
                                    //       ),
                                    //     ),
                                    //     child: Text(
                                    //       '$dayReservations',
                                    //       style: textTheme.bodySmall?.copyWith(
                                    //         color: isSelected
                                    //             ? kWhiteColor
                                    //             : kPrimaryColor,
                                    //         fontWeight: FontWeight.bold,
                                    //         fontSize: 10,
                                    //       ),
                                    //     ),
                                    //   ),
                                  ],
                                ),
                              );

                              return GestureDetector(
                                onTap: () => widget.onDayChanged(date),
                                child: isSelected
                                    ? Hero(
                                        tag:
                                            'day-${date.year}-${date.month}-${date.day}',
                                        flightShuttleBuilder:
                                            kFlightShuttleBuilder,
                                        createRectTween:
                                            (Rect? begin, Rect? end) =>
                                                CustomRectTween(
                                                  begin: begin,
                                                  end: end,
                                                ),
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
                ],
              ),
            ),
          ),
          // Reservations list
          Expanded(
            child: Builder(
              builder: (BuildContext context) => EasyRefresh.builder(
                controller: _refreshController,
                onRefresh: widget.onRefresh,
                header: ClassicHeader(
                  position: IndicatorPosition.locator,
                  showMessage: false,
                  safeArea: true,
                  clamping: false,
                  spacing: 0,
                  triggerOffset: 24,
                  textBuilder:
                      (
                        BuildContext context,
                        IndicatorState state,
                        String text,
                      ) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          text,
                          style: textTheme.titleMedium?.copyWith(
                            color: kDarkWhiteColor500,
                          ),
                        ),
                      ),
                  dragText: LocaleKeys.pull_to_refresh.tr(),
                  armedText: LocaleKeys.drop_to_refresh.tr(),
                  readyText: LocaleKeys.refreshing.tr(),
                  processingText: LocaleKeys.refreshing.tr(),
                  processedText: LocaleKeys.refreshed_successfully.tr(),
                  failedText: LocaleKeys.failed_refreshed.tr(),
                  noMoreText: LocaleKeys.no_more_data.tr(),
                  messageText: LocaleKeys.loading.tr(),
                ),
                footer: ClassicFooter(
                  position: IndicatorPosition.locator,
                  triggerOffset: 50,
                  messageBuilder:
                      (
                        BuildContext context,
                        IndicatorState state,
                        String? text,
                        DateTime? lastUpdated,
                      ) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              text ?? '',
                              style: textTheme.titleMedium?.copyWith(
                                color: kDarkWhiteColor500,
                              ),
                            ),
                            if (lastUpdated != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 5.0),
                                child: Text(
                                  '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTimeWithLatinDigits(timeFormat: timeFormat, languageCode: languageCode)}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: kGrayColor500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  textBuilder:
                      (
                        BuildContext context,
                        IndicatorState state,
                        String text,
                      ) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          text,
                          style: textTheme.titleMedium?.copyWith(
                            color: kDarkWhiteColor500,
                          ),
                        ),
                      ),
                  dragText: LocaleKeys.pull_to_refresh.tr(),
                  armedText: LocaleKeys.drop_to_refresh.tr(),
                  readyText: LocaleKeys.refreshing.tr(),
                  processingText: LocaleKeys.refreshing.tr(),
                  processedText: LocaleKeys.refreshed_successfully.tr(),
                  failedText: LocaleKeys.failed_refreshed.tr(),
                  noMoreText: LocaleKeys.no_more_data.tr(),
                  showMessage: false,
                ),
                childBuilder: (BuildContext context, ScrollPhysics physics) =>
                    CustomScrollView(
                      physics: physics,
                      slivers: <Widget>[
                        const HeaderLocator.sliver(),
                        const SliverGap(30),
                        if (widget.isLoading && reservations.isEmpty)
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (BuildContext context, int index) => Padding(
                                padding: const EdgeInsets.only(
                                  left: 16,
                                  right: 16,
                                  bottom: 16,
                                ),
                                child: Skeletonizer(
                                  enabled: true,
                                  child: ReservationCard(
                                    requestState: RequestStatus.loading,
                                    currency: widget.currency,
                                    timeFormat: widget.timeFormat,
                                    dateFormat: widget.dateFormat,
                                    showDate: false,
                                    reservation: DummyData.reservations.first,
                                    specialist: DummyData.users.first,
                                    services: DummyData.services,
                                    servicesPackages:
                                        DummyData.servicesPackages,
                                    onPress: () {},
                                  ),
                                ),
                              ),
                              childCount: 3,
                            ),
                          )
                        else if (reservations.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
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
                            ),
                          )
                        else
                          SliverList(
                            delegate: SliverChildBuilderDelegate((
                              BuildContext context,
                              int index,
                            ) {
                              final Reservation reservation =
                                  reservations[index];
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
                              final List<Service> services =
                                  reservation.services;
                              final List<ServicesPackage> servicesPackages =
                                  reservation.servicesPackage;

                              return Padding(
                                padding: const EdgeInsets.only(
                                  left: 16,
                                  right: 16,
                                  bottom: 16,
                                ),
                                child: ReservationCard(
                                  key: ValueKey<String?>(reservation.id),
                                  isSelected:
                                      widget.selectedReservationId ==
                                      reservation.id,
                                  currency: widget.currency,
                                  timeFormat: widget.timeFormat,
                                  dateFormat: widget.dateFormat,
                                  showDate: false,
                                  reservation: reservation,
                                  specialist: specialist,
                                  services: services,
                                  servicesPackages: servicesPackages,
                                  onPress: () => appRouter.push(
                                    ReservationDetailsRoute(
                                      id: reservation.id ?? '',
                                      reservation: reservation,
                                      specialist: specialist.copyWith(),
                                      createdBy: createdBy.copyWith(),
                                      onReservationUpdated:
                                          widget.onReservationUpdated,
                                    ),
                                  ),
                                ),
                              );
                            }, childCount: reservations.length),
                          ),
                        const FooterLocator.sliver(clearExtent: false),
                      ],
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
