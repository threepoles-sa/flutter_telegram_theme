import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_timeline_widget.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';

class ReservationThreeDaysView extends StatefulWidget {
  final List<Reservation> reservations;
  final List<User> specialists;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;
  final int? initialPage;
  final ValueChanged<int>? onPageChanged;
  final bool isExpanded;
  final Function(bool isExpanded)? onExpandChanged;

  const ReservationThreeDaysView({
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
  State<ReservationThreeDaysView> createState() =>
      _ReservationThreeDaysViewState();
}

class _ReservationThreeDaysViewState extends State<ReservationThreeDaysView> {
  late PageController _pageController;
  final DateTime _today = DateTime.now();
  int _currentPageIndex = 0;
  // Center page index that represents "today" and number of days per page.
  static const int _centerPageIndex = 365;
  static const int _daysPerPage = 3;

  @override
  void initState() {
    super.initState();

    // Start at provided initial page or default current day (center index)
    _currentPageIndex = widget.initialPage ?? _centerPageIndex;
    _pageController = PageController(initialPage: _currentPageIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Get start date based on page index
  DateTime _getStartDateForIndex(int index) {
    // Treat each page as a block of `_daysPerPage` days so a single
    // page change advances the visible window by 3 days.
    final int daysDiff = (index - _centerPageIndex) * _daysPerPage;
    return DateTime(
      _today.year,
      _today.month,
      _today.day,
    ).add(Duration(days: daysDiff));
  }

  /// Check if date is today
  // Header rendering moved to _ThreeDaysHeaderWrapper used by the pinned delegate.

  /// Build 3-day grid with timeline
  Widget _buildDaysGrid(DateTime startDate) {
    // Generate list of dates for the 3 days
    final List<DateTime> dates = List.generate(
      3,
      (int index) => startDate.add(Duration(days: index)),
    );

    return ReservationTimelineWidget(
      key: ValueKey('three_days_timeline_${startDate.toIso8601String()}'),
      dates: dates,
      allReservations: widget.reservations,
      onDayTap: widget.onDayTap,
      onExpandChanged: widget.onExpandChanged,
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
      final DateTime startDate = _getStartDateForIndex(index);
      return CustomScrollView(
        key: PageStorageKey('three_days_page_$index'),
        slivers: <Widget>[
          SliverPersistentHeader(
            pinned: true,
            delegate: _ThreeDaysHeaderDelegate(
              startDate,
              widget.reservations,
              widget.onDayTap,
            ),
          ),
          SliverToBoxAdapter(child: _buildDaysGrid(startDate)),
        ],
      );
    },
  );
}

/// SliverPersistentHeaderDelegate for the 3-day header.
class _ThreeDaysHeaderDelegate extends SliverPersistentHeaderDelegate {
  final DateTime startDate;
  final List<Reservation> reservations;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;
  final double _height = 96.0;

  _ThreeDaysHeaderDelegate(this.startDate, this.reservations, this.onDayTap);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => SizedBox(
    height: _height,
    child: Material(
      color: Colors.transparent,
      child: _ThreeDaysHeaderWrapper(
        startDate: startDate,
        reservations: reservations,
        onDayTap: onDayTap,
      ),
    ),
  );

  @override
  double get maxExtent => _height;

  @override
  double get minExtent => _height;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      true;
}

class _ThreeDaysHeaderWrapper extends StatelessWidget {
  final DateTime startDate;
  final List<Reservation> reservations;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;

  const _ThreeDaysHeaderWrapper({
    required this.startDate,
    required this.reservations,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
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
            child: CalendarHeader(
              startDate: startDate,
              reservations: reservations,
              onDateTap: onDayTap,
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarHeader extends StatelessWidget {
  final DateTime startDate;
  final List<Reservation> reservations;
  final Function(DateTime date, List<Reservation> dayReservations) onDateTap;

  const CalendarHeader({
    required this.startDate,
    required this.reservations,
    required this.onDateTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final DateTime today = DateTime.now();

    return Row(
      children: List.generate(3, (int index) {
        final DateTime date = startDate.add(Duration(days: index));
        final bool isToday = _isSameDay(date, today);

        return _DateCell(
          date: date,
          isToday: isToday,
          theme: theme,
          textTheme: textTheme,
          reservations: reservations,
          onDateTap: onDateTap,
        );
      }),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DateCell extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final ThemeData theme;
  final TextTheme textTheme;
  final List<Reservation> reservations;
  final Function(DateTime date, List<Reservation> dayReservations) onDateTap;

  const _DateCell({
    required this.date,
    required this.isToday,
    required this.theme,
    required this.textTheme,
    required this.reservations,
    required this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    final String weekday = DateFormat(
      'EEEE',
      Localizations.localeOf(context).languageCode,
    ).format(date);
    final String monthDay = DateFormat(
      'MMM d',
      Localizations.localeOf(context).languageCode,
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
              final List<Reservation> dayReservations = reservations.where((
                Reservation r,
              ) {
                final DateTime d = r.startTime;
                return d.year == date.year &&
                    d.month == date.month &&
                    d.day == date.day;
              }).toList();
              onDateTap.call(date, dayReservations);
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: isToday
                    ? theme.primaryColor.withOpacity(0.1)
                    : Colors.transparent,
                border: Border.all(
                  color: isToday ? theme.primaryColor : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Weekday
                  Text(
                    weekday,
                    style: textTheme.labelSmall?.copyWith(
                      color: isToday ? theme.primaryColor : theme.hintColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Month & Day
                  Text(
                    monthDay,
                    style: textTheme.bodySmall?.copyWith(
                      color: isToday ? theme.primaryColor : theme.hintColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
