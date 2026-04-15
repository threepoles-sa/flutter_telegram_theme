import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';
// skeletonizer removed — shimmer handled elsewhere or disabled

class ReservationCalendarView extends StatefulWidget {
  final List<Reservation> reservations;
  final List<User> specialists;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;

  final int? initialPage;
  final ValueChanged<int>? onPageChanged;
  final bool enableShimmer;
  final double bottomPadding;

  /// Callback when user long-presses on a date
  /// The second parameter indicates whether the selected value includes a time portion.
  final Function(DateTime dateTime, bool hasTime)? onTimeLongPress;

  const ReservationCalendarView({
    required this.reservations,
    required this.specialists,
    required this.onDayTap,
    this.initialPage,
    this.onPageChanged,
    this.onTimeLongPress,
    this.enableShimmer = false,
    this.bottomPadding = 0.0,
    super.key,
  });

  @override
  State<ReservationCalendarView> createState() =>
      _ReservationCalendarViewState();
}

class _ReservationCalendarViewState extends State<ReservationCalendarView> {
  late PageController _pageController;
  late ScrollController _monthScrollController;
  final DateTime _today = DateTimeUtils.getCurrentTimeInSalonTimezone();
  late DateTime _selectedMonth;
  late List<DateTime> _allMonths;
  int _currentPageIndex = 0;
  final GlobalKey _monthHeaderKey = GlobalKey();
  final Map<int, GlobalKey> _monthKeys =
      <int, GlobalKey<State<StatefulWidget>>>{};

  @override
  void initState() {
    super.initState();

    _selectedMonth = DateTime(_today.year, _today.month);
    _allMonths = _generateMonthsList();

    // Initialize keys for each month
    for (int i = 0; i < _allMonths.length; i++) {
      _monthKeys[i] = GlobalKey();
    }

    // Use provided initial page if available, otherwise compute index for selected month
    _currentPageIndex =
        widget.initialPage ??
        _allMonths.indexWhere(
          (DateTime month) =>
              month.year == _selectedMonth.year &&
              month.month == _selectedMonth.month,
        );
    if (_currentPageIndex == -1) {
      _currentPageIndex = 0;
    }
    _pageController = PageController(initialPage: _currentPageIndex);

    // Ensure selected month matches the actual starting page so the reset
    // button visibility is correct after switching views.
    if (_currentPageIndex >= 0 && _currentPageIndex < _allMonths.length) {
      _selectedMonth = _allMonths[_currentPageIndex];
    }
    _monthScrollController = ScrollController();

    // Scroll to current month after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToMonth(_currentPageIndex, animate: false);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _monthScrollController.dispose();

    super.dispose();
  }

  /// Scroll the month header to show the selected month using key-based scrolling
  void _scrollToMonth(int index, {bool animate = true}) {
    final GlobalKey? monthKey = _monthKeys[index];
    if (monthKey?.currentContext == null) {
      return;
    }

    // Use Scrollable.ensureVisible to scroll the month into view with center alignment
    Scrollable.ensureVisible(
      monthKey!.currentContext!,
      duration: animate ? kAnimationDuration : Duration.zero,
      curve: Curves.easeInOutCubic,
      alignment: 0.5, // Center the item in the viewport
      alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
    );
  }

  /// Generate list of months including previous year, current year, and next year
  List<DateTime> _generateMonthsList() {
    final List<DateTime> months = <DateTime>[];
    final int currentYear = _today.year;

    // Add previous year
    for (int month = 1; month <= 12; month++) {
      months.add(DateTime(currentYear - 1, month));
    }

    // Add current year
    for (int month = 1; month <= 12; month++) {
      months.add(DateTime(currentYear, month));
    }

    // Add next year
    for (int month = 1; month <= 12; month++) {
      months.add(DateTime(currentYear + 1, month));
    }

    return months;
  }

  /// Check if selected month is current month
  bool get _isCurrentMonth =>
      _selectedMonth.year == _today.year &&
      _selectedMonth.month == _today.month;

  /// Return to current month
  void _returnToCurrentMonth() {
    final int currentMonthIndex = _allMonths.indexWhere(
      (DateTime month) =>
          month.year == _today.year && month.month == _today.month,
    );
    if (currentMonthIndex != -1) {
      _pageController.animateToPage(
        currentMonthIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
      // Also scroll the month header to center on current month
      _scrollToMonth(currentMonthIndex, animate: true);
    }
  }

  /// Get reservations for a specific day
  List<Reservation> _getReservationsForDay(DateTime day) =>
      widget.reservations.where((Reservation reservation) {
        final DateTime date = reservation.startTime;
        return date.year == day.year &&
            date.month == day.month &&
            date.day == day.day;
      }).toList();

  /// Build month and year header with horizontal scrollable months
  Widget _buildMonthHeader() {
    final TextTheme textTheme = context.textTheme;
    final AppColors colors = context.appColors;

    return Container(
      key: _monthHeaderKey,
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          // Horizontal scrollable months with reset button
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: 70,
            alignment: Alignment.center,
            child: Stack(
              children: <Widget>[
                // Scrollable months with wrap
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  left: 0,
                  right: _isCurrentMonth ? 0 : 140,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: SingleChildScrollView(
                      controller: _monthScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(left: 16, right: 16),
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        child: Wrap(
                          direction: Axis.horizontal,
                          spacing: 16,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: List<Widget>.generate(_allMonths.length, (
                            int index,
                          ) {
                            final DateTime month = _allMonths[index];
                            final bool isSelected = index == _currentPageIndex;
                            final bool isCurrentMonth =
                                month.year == _today.year &&
                                month.month == _today.month;

                            // Check if we need to show year separator
                            final bool showYearBefore =
                                index == 0 ||
                                _allMonths[index - 1].year != month.year;

                            return Row(
                              key: _monthKeys[index],
                              spacing: 12,
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                // Year separator
                                if (showYearBefore)
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.primaryContainer,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: colors.primary.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      month.year.toString(),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                // Month button
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  child: GestureDetector(
                                    onTap: () {
                                      _pageController.animateToPage(
                                        index,
                                        duration: const Duration(
                                          milliseconds: 400,
                                        ),
                                        curve: Curves.easeInOutCubic,
                                      );
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? colors.primary
                                            : isCurrentMonth
                                            ? colors.primaryContainer
                                            : kTransparent,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected || isCurrentMonth
                                              ? colors.primary
                                              : colors.outlineVariant,
                                          width: isSelected ? 2 : 1,
                                        ),
                                        boxShadow: isSelected
                                            ? <BoxShadow>[
                                                BoxShadow(
                                                  color: colors.primary
                                                      .withOpacity(0.3),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        curve: Curves.easeInOut,
                                        style:
                                            textTheme.titleSmall?.copyWith(
                                              color: isSelected
                                                  ? colors.onPrimary
                                                  : isCurrentMonth
                                                  ? colors.primary
                                                  : colors.onSurface,
                                              fontWeight:
                                                  isSelected || isCurrentMonth
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                            ) ??
                                            const TextStyle(),
                                        child: Text(
                                          DateFormat(
                                            'MMM',
                                            context.languageCode,
                                          ).format(month),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),

                // Animated reset button
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  right: _isCurrentMonth ? -140 : 0,
                  top: 0,
                  bottom: 0,
                  width: 140,
                  child: AnimatedOpacity(
                    opacity: _isCurrentMonth ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: IgnorePointer(
                      ignoring: _isCurrentMonth,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: <Color>[
                              colors.surface.withOpacity(0.0),
                              colors.surface.withOpacity(0.8),
                              colors.surface,
                            ],
                            stops: const <double>[0.0, 0.3, 1.0],
                          ),
                        ),
                        padding: const EdgeInsets.only(left: 24, right: 16),
                        alignment: Alignment.center,
                        child: AnimatedScale(
                          scale: _isCurrentMonth ? 0.8 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.today, size: 16),
                            label: Text(LocaleKeys.back.tr()),
                            style: ElevatedButton.styleFrom(
                              shadowColor: colors.primary.withOpacity(0.4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              minimumSize: Size.zero,
                            ),
                            onPressed: _returnToCurrentMonth,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build calendar grid for a specific month
  Widget _buildCalendarGridForMonth(DateTime month) {
    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    final DateTime firstDayOfMonth = DateTime(month.year, month.month, 1);

    final int firstWeekday = firstDayOfMonth.weekday;
    final TextTheme textTheme = context.textTheme;

    // Calculate total cells needed (including empty cells at the start)
    final int totalCells = daysInMonth + (firstWeekday == 7 ? 0 : firstWeekday);
    final int rows = (totalCells / 7).ceil();

    return Column(
      children: <Widget>[
        // Weekday headers
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: List.generate(7, (int index) {
              final int weekday = (index + 1) % 7;
              final String weekdayName = DateFormat(
                'E',
                context.languageCode,
              ).format(DateTime(2024, 1, weekday == 0 ? 7 : weekday));

              return Expanded(
                child: Center(
                  child: Text(
                    weekdayName,
                    style: textTheme.titleSmall?.copyWith(
                      color: context.appColors.onSurfaceTertiary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        // Calendar days
        Expanded(
          child: Column(
            children: List.generate(
              rows,
              (int rowIndex) => Expanded(
                child: Row(
                  children: List.generate(7, (int colIndex) {
                    final int cellIndex = rowIndex * 7 + colIndex;
                    final int dayNumber =
                        cellIndex - (firstWeekday == 7 ? 0 : firstWeekday) + 1;

                    if (dayNumber < 1 || dayNumber > daysInMonth) {
                      return const Expanded(child: SizedBox.shrink());
                    }

                    final DateTime date = DateTime(
                      month.year,
                      month.month,
                      dayNumber,
                    );

                    final List<Reservation> dayReservations =
                        _getReservationsForDay(date);
                    final bool isToday =
                        _today.year == date.year &&
                        _today.month == date.month &&
                        _today.day == date.day;

                    return Expanded(
                      child: _buildDayCell(
                        date,
                        dayReservations,
                        isToday,
                        textTheme,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Build individual day cell
  Widget _buildDayCell(
    DateTime date,
    List<Reservation> reservations,
    bool isToday,
    TextTheme textTheme,
  ) {
    final AppColors colors = context.appColors;
    return GestureDetector(
    onTap: reservations.isEmpty
        ? null
        : () => widget.onDayTap(date, reservations),
    onLongPress: !kIsWeb && widget.onTimeLongPress != null
        ? () {
            // For month view long-press, pass date-only (midnight) and hasTime=false
            widget.onTimeLongPress!(
              DateTime(date.year, date.month, date.day),
              false,
            );
          }
        : null,
    onSecondaryTap: kIsWeb && widget.onTimeLongPress != null
        ? () {
            widget.onTimeLongPress!(
              DateTime(date.year, date.month, date.day),
              false,
            );
          }
        : null,
    child: Hero(
      tag: 'day-${date.year}-${date.month}-${date.day}',
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: reservations.isEmpty ? kTransparent : colors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isToday
                  ? colors.primary
                  : reservations.isEmpty
                  ? kTransparent
                  : colors.outlineVariant,
              width: isToday ? 2 : 1,
            ),
            boxShadow: reservations.isEmpty
                ? null
                : <BoxShadow>[
                    BoxShadow(
                      color: colors.shadow,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Day number
              Text(
                date.day.toString(),
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  color: reservations.isEmpty ? colors.onSurfaceTertiary : colors.onSurface,
                ),
              ),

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
      ),
    ),
  );
  }

  /// Build reservation status dots with counts
  List<Widget> _buildReservationDots(List<Reservation> reservations) {
    final DateTime currentSalonTime =
        DateTimeUtils.getCurrentTimeInSalonTimezone();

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
            color: reservation
                .badgeColor(referenceTime: currentSalonTime)
                .withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: reservation
                  .badgeColor(referenceTime: currentSalonTime)
                  .withOpacity(0.3),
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
                  color: reservation.badgeColor(
                    referenceTime: currentSalonTime,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: reservation
                          .badgeColor(referenceTime: currentSalonTime)
                          .withOpacity(0.5),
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
                  color: reservation.badgeColor(
                    referenceTime: currentSalonTime,
                  ),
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
      _buildMonthHeader(),
      Expanded(
        child: PageView.builder(
          controller: _pageController,
          onPageChanged: (int index) {
            setState(() {
              _currentPageIndex = index;
              _selectedMonth = _allMonths[index];
            });
            _scrollToMonth(index);
            widget.onPageChanged?.call(index);
          },
          itemCount: _allMonths.length,
          itemBuilder: (BuildContext context, int index) => Padding(
            padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + widget.bottomPadding),
            child: _buildCalendarGridForMonth(_allMonths[index]),
          ),
        ),
      ),
    ],
  );
}
