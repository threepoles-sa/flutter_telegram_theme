import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_timeline_widget.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';

class ReservationWeekView extends StatefulWidget {
  final List<Reservation> reservations;
  final List<User> specialists;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;
  final int? initialPage;
  final ValueChanged<int>? onPageChanged;
  final bool isExpanded;
  final Function(bool isExpanded)? onExpandChanged;

  const ReservationWeekView({
    required this.reservations,
    required this.specialists,
    required this.onDayTap,
    this.initialPage,
    this.onPageChanged,
    this.isExpanded = false,
    this.onExpandChanged,
    super.key,
  });

  @override
  State<ReservationWeekView> createState() => _ReservationWeekViewState();
}

class _ReservationWeekViewState extends State<ReservationWeekView> {
  late PageController _pageController;
  final DateTime _today = DateTimeUtils.getCurrentTimeInSalonTimezone();
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();

    // Start at provided initial page or default current week (52)
    _currentPageIndex = widget.initialPage ?? 52;
    _pageController = PageController(initialPage: _currentPageIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Get the start of the week (Monday) for a given date
  DateTime _getWeekStart(DateTime date) {
    final int weekday = date.weekday;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: weekday - 1));
  }

  /// Get week date range based on page index
  DateTime _getWeekStartForIndex(int index) {
    final int weeksDiff = index - 52; // 52 is current week
    return _getWeekStart(_today).add(Duration(days: weeksDiff * 7));
  }

  // Date comparison helpers moved inline in header wrapper.

  // Week header is rendered via _WeekHeaderWrapper when pinned.

  /// Build week grid with timeline
  Widget _buildWeekGrid(DateTime weekStart) {
    // Generate list of dates for the week
    final List<DateTime> dates = List.generate(
      7,
      (int index) => weekStart.add(Duration(days: index)),
    );

    return ReservationTimelineWidget(
      key: ValueKey('week_timeline_${weekStart.toIso8601String()}'),
      dates: dates,
      allReservations: widget.reservations,
      onDayTap: widget.onDayTap,
      onExpandChanged: widget.onExpandChanged,
      hourHeight: 60.0,
      timeColumnWidth: 60.0,
      isExpanded: widget.isExpanded,
    );
  }

  @override
  Widget build(BuildContext context) => PageView.builder(
    controller: _pageController,
    scrollDirection: Axis.horizontal,
    onPageChanged: (int index) {
      setState(() {
        _currentPageIndex = index;
      });
      widget.onPageChanged?.call(index);
    },
    itemBuilder: (BuildContext context, int index) {
      final DateTime weekStart = _getWeekStartForIndex(index);
      // Use a CustomScrollView with a pinned SliverPersistentHeader so
      // the week header remains visible while the timeline scrolls.
      return CustomScrollView(
        key: PageStorageKey('week_page_$index'),
        slivers: <Widget>[
          SliverPersistentHeader(
            pinned: true,
            delegate: _WeekHeaderDelegate(
              weekStart,
              widget.reservations,
              widget.onDayTap,
            ),
          ),
          SliverToBoxAdapter(child: _buildWeekGrid(weekStart)),
        ],
      );
    },
  );
}

/// SliverPersistentHeaderDelegate for the week header.
class _WeekHeaderDelegate extends SliverPersistentHeaderDelegate {
  final DateTime weekStart;
  final List<Reservation> reservations;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;
  final double _height = 80.0;

  _WeekHeaderDelegate(this.weekStart, this.reservations, this.onDayTap);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // Reuse the existing header builder for consistent UI.
    return SizedBox(
      height: _height,
      child: Material(
        color: Colors.transparent,
        child: _WeekHeaderWrapper(
          weekStart,
          reservations: reservations,
          onDayTap: onDayTap,
        ),
      ),
    );
  }

  @override
  double get maxExtent => _height;

  @override
  double get minExtent => _height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

// A small wrapper that delegates to the stateful widget's private header builder.
// We extract header-building logic into this widget so it can be reused by the delegate.
class _WeekHeaderWrapper extends StatelessWidget {
  final DateTime weekStart;
  final List<Reservation> reservations;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;

  const _WeekHeaderWrapper(
    this.weekStart, {
    required this.reservations,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    // We need access to the _ReservationWeekViewState._buildWeekHeader method.
    // Since that method is private to the state class, replicate the header UI here
    // by delegating to the public appearance used in the file (same implementation).
    final TextTheme textTheme = context.textTheme;
    const double timeColumnWidth = 60.0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: kWhiteColor,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: kBlackColor.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const Gap(timeColumnWidth),

          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (int index) {
                final DateTime date = weekStart.add(Duration(days: index));
                final DateTime today =
                    DateTimeUtils.getCurrentTimeInSalonTimezone();
                final bool isToday =
                    today.year == date.year &&
                    today.month == date.month &&
                    today.day == date.day;
                final String weekdayName = DateFormat(
                  'E',
                  context.languageCode,
                ).format(date);

                return Expanded(
                  child: Hero(
                    tag: 'day-${date.year}-${date.month}-${date.day}',
                    flightShuttleBuilder: kFlightShuttleBuilder,
                    createRectTween: (Rect? begin, Rect? end) =>
                        CustomRectTween(begin: begin, end: end),
                    child: Material(
                      type: MaterialType.transparency,
                      child: GestureDetector(
                        onTap: () {
                          final List<Reservation> dayReservations = reservations
                              .where((Reservation r) {
                                final DateTime d = r.startTime;
                                return d.year == date.year &&
                                    d.month == date.month &&
                                    d.day == date.day;
                              })
                              .toList();
                          onDayTap.call(date, dayReservations);
                        },
                        child: Column(
                          children: <Widget>[
                            Text(
                              weekdayName,
                              style: textTheme.bodySmall?.copyWith(
                                color: kGrayColor500,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isToday ? kPrimaryColor : kTransparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isToday
                                      ? kPrimaryColor
                                      : kLighterGrayColor,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                date.day.toString(),
                                style: textTheme.titleSmall?.copyWith(
                                  color: isToday ? kWhiteColor : kBlackColor,
                                  fontWeight: isToday
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
