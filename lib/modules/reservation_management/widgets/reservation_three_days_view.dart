import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/reservation_x.dart';

class ReservationThreeDaysView extends StatefulWidget {
  final List<Reservation> reservations;
  final List<User> specialists;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;
  final int? initialPage;
  final ValueChanged<int>? onPageChanged;

  const ReservationThreeDaysView({
    required this.reservations,
    required this.specialists,
    required this.onDayTap,
    this.initialPage,
    this.onPageChanged,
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

  @override
  void initState() {
    super.initState();

    // Start at provided initial page or default current day (365)
    _currentPageIndex = widget.initialPage ?? 365;
    _pageController = PageController(initialPage: _currentPageIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Get start date based on page index
  DateTime _getStartDateForIndex(int index) {
    final int daysDiff = index - 365; // 365 is current day
    return DateTime(
      _today.year,
      _today.month,
      _today.day,
    ).add(Duration(days: daysDiff));
  }

  /// Get reservations for a specific day
  List<Reservation> _getReservationsForDay(DateTime day) =>
      widget.reservations.where((Reservation reservation) {
        final DateTime date = reservation.startTime;
        return date.year == day.year &&
            date.month == day.month &&
            date.day == day.day;
      }).toList();

  /// Check if date is today
  bool _isToday(DateTime date) =>
      _today.year == date.year &&
      _today.month == date.month &&
      _today.day == date.day;

  /// Build 3-day header with days
  Widget _buildDaysHeader(DateTime startDate) {
    final TextTheme textTheme = context.textTheme;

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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(3, (int index) {
          final DateTime date = startDate.add(Duration(days: index));
          final bool isToday = _isToday(date);
          final String weekdayName = DateFormat(
            'E',
            context.languageCode,
          ).format(date);
          final String dayMonth = DateFormat(
            'MMM d',
            context.languageCode,
          ).format(date);

          return Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  weekdayName,
                  style: textTheme.bodySmall?.copyWith(
                    color: kGrayColor500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dayMonth,
                  style: textTheme.bodySmall?.copyWith(color: kGrayColor500),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isToday ? kPrimaryColor : kTransparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isToday ? kPrimaryColor : kLighterGrayColor,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    date.day.toString(),
                    style: textTheme.titleMedium?.copyWith(
                      color: isToday ? kWhiteColor : kBlackColor,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// Build 3-day grid
  Widget _buildDaysGrid(DateTime startDate) {
    final TextTheme textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(3, (int index) {
          final DateTime date = startDate.add(Duration(days: index));
          final List<Reservation> dayReservations = _getReservationsForDay(
            date,
          );
          final bool isToday = _isToday(date);

          return Expanded(
            child: _buildDayCell(date, dayReservations, isToday, textTheme),
          );
        }),
      ),
    );
  }

  /// Build individual day cell
  Widget _buildDayCell(
    DateTime date,
    List<Reservation> reservations,
    bool isToday,
    TextTheme textTheme,
  ) => GestureDetector(
    onTap: reservations.isEmpty
        ? null
        : () => widget.onDayTap(date, reservations),
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: reservations.isEmpty ? kTransparent : kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isToday
              ? kPrimaryColor
              : reservations.isEmpty
              ? kTransparent
              : kLighterGrayColor,
          width: isToday ? 2 : 1,
        ),
        boxShadow: reservations.isEmpty
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: kBlackColor.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Reservation indicators
          if (reservations.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: _buildReservationDots(reservations),
              ),
            ),
        ],
      ),
    ),
  );

  /// Build reservation status dots with counts
  List<Widget> _buildReservationDots(List<Reservation> reservations) {
    // Group by status
    final Map<String, int> statusCounts = <String, int>{};
    for (final Reservation reservation in reservations) {
      final String status = reservation.status.name;
      statusCounts[status] = (statusCounts[status] ?? 0) + 1;
    }

    // Build rows with dot and count for each status
    final List<Widget> rows = <Widget>[];

    for (final MapEntry<String, int> entry in statusCounts.entries) {
      // Find a reservation with this status to get the badge color
      final Reservation reservation = reservations.firstWhere(
        (Reservation r) => r.status.name == entry.key,
      );

      rows.add(
        Container(
          margin: const EdgeInsets.only(bottom: 2),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: reservation.badgeColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: reservation.badgeColor.withOpacity(0.3),
              width: 0.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Status dot
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: reservation.badgeColor,
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: reservation.badgeColor.withOpacity(0.5),
                      blurRadius: 2,
                      spreadRadius: 0.5,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              // Count
              Text(
                entry.value.toString(),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: reservation.badgeColor,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return rows;
  }

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      Expanded(
        child: PageView.builder(
          controller: _pageController,
          onPageChanged: (int index) {
            setState(() {
              _currentPageIndex = index;
            });
            widget.onPageChanged?.call(index);
          },
          itemBuilder: (BuildContext context, int index) {
            final DateTime startDate = _getStartDateForIndex(index);
            return Column(
              children: <Widget>[
                _buildDaysHeader(startDate),
                Expanded(child: _buildDaysGrid(startDate)),
              ],
            );
          },
        ),
      ),
    ],
  );
}
