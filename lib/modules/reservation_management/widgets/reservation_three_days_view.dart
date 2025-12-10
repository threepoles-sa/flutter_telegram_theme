import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'reservation_block.dart';
import 'package:three_poles_core_app/global.dart';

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

class _ReservationThreeDaysViewState extends State<ReservationThreeDaysView>
    with TickerProviderStateMixin {
  late ScrollController _dayScrollController;
  late ScrollController _headerScrollController;
  late AnimationController _resetButtonAnimationController;
  late Animation<double> _resetButtonAnimation;
  late Animation<Offset> _resetButtonSlide;

  late DateTime _today;
  static const int _centerDayIndex = 365;

  Timer? _scrollEndTimer;
  int _currentCenterDayIndex = _centerDayIndex;
  late DateTime _currentTime;

  // Track previous visibility to limit rebuilds
  bool _wasTodayVisible = true;

  // Track if we're programmatically scrolling to avoid interference
  bool _isProgrammaticScroll = false;

  @override
  void initState() {
    super.initState();

    // Initialize today as local time at the start of initState
    _today = DateTime.now().toLocal();
    _currentTime = DateTime.now().toLocal();

    // Always start at today (center index), ignore persisted page index
    // because it represents a date offset that may be from a previous session
    final int initialDayIndex = _centerDayIndex;
    _currentCenterDayIndex = initialDayIndex;

    _dayScrollController = ScrollController();
    _headerScrollController = ScrollController();

    _resetButtonAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _resetButtonAnimation = CurvedAnimation(
      parent: _resetButtonAnimationController,
      curve: Curves.easeInOutCubic,
    );

    // Slide animation for reset button (from left to center)
    _resetButtonSlide =
        Tween<Offset>(
          begin: const Offset(-0.25, 0.0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _resetButtonAnimationController,
            curve: Curves.easeOutCubic,
          ),
        );

    // Listen to day scroll changes to sync header
    _dayScrollController.addListener(_onDayScroll);

    // Detect scroll stop for auto-snap
    _dayScrollController.addListener(_detectScrollStop);

    // Listen to day scroll to update reset button visibility
    _dayScrollController.addListener(_updateResetButtonVisibility);

    // Update current time every minute
    Future.delayed(const Duration(minutes: 1), _updateTime);

    // Scroll to initial position after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Give time for layout to complete
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) {
          _scrollToDay(initialDayIndex, animate: false);
        }
      });
    });
  }

  void _updateResetButtonVisibility() {
    if (!_dayScrollController.hasClients || !mounted) return;

    // Derive the currently centered day index from the scroll offset so
    // visibility doesn't wait for the snap logic to run.
    final double currentOffset = _dayScrollController.offset;
    final double screenWidth = MediaQuery.of(context).size.width;
    const double timeColumnWidth = 60.0;
    final double dayWidth = (screenWidth - timeColumnWidth) / 3;

    const int totalDays = 730;
    final int startDayIndex = _centerDayIndex - (totalDays ~/ 2);
    final int itemIndex = ((currentOffset + dayWidth) / dayWidth).round();
    final int centeredDayIndex = startDayIndex + itemIndex;

    // Update cached center index for other logic (keeps state in sync)
    _currentCenterDayIndex = centeredDayIndex;

    // Today is visible if it falls within the current 3-day window
    final bool todayVisible =
        (_centerDayIndex >= centeredDayIndex - 1 &&
        _centerDayIndex <= centeredDayIndex + 1);

    // Only trigger a rebuild when visibility actually changes to avoid
    // excessive setState calls while scrolling.
    if (todayVisible != _wasTodayVisible) {
      _wasTodayVisible = todayVisible;
      setState(() {});
    }
  }

  void _resetToToday() {
    _scrollToDay(_centerDayIndex, animate: true);
  }

  void _onDayScroll() {
    if (_isProgrammaticScroll) return;
    if (!_dayScrollController.hasClients || !_headerScrollController.hasClients)
      return;

    // Mirror the day scroll offset to the header so the day labels stay aligned
    _headerScrollController.jumpTo(_dayScrollController.offset);
  }

  void _updateTime() {
    _currentTime = DateTime.now().toLocal();
    if (mounted) setState(() {});
    // Schedule next update
    Future.delayed(const Duration(minutes: 1), _updateTime);
  }

  void _detectScrollStop() {
    if (_isProgrammaticScroll) return;

    _scrollEndTimer?.cancel();
    _scrollEndTimer = Timer(const Duration(milliseconds: 150), () {
      if (!_dayScrollController.hasClients) return;
      _snapToNearestDay();
    });
  }

  void _snapToNearestDay() {
    if (!_dayScrollController.hasClients || !mounted) return;

    final double currentOffset = _dayScrollController.offset;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double timeColumnWidth = 60.0;
    final double dayWidth = (screenWidth - timeColumnWidth) / 3;

    // Calculate which day index is currently centered based on scroll offset
    // The formula is the inverse of our scroll calculation:
    // targetOffset = (itemIndex * dayWidth) - dayWidth
    // So: itemIndex = (targetOffset + dayWidth) / dayWidth
    const int totalDays = 730;
    final int startDayIndex = _centerDayIndex - (totalDays ~/ 2);
    final int itemIndex = ((currentOffset + dayWidth) / dayWidth).round();
    final int nearestDayIndex = startDayIndex + itemIndex;

    if (nearestDayIndex != _currentCenterDayIndex) {
      _currentCenterDayIndex = nearestDayIndex;
      widget.onPageChanged?.call(nearestDayIndex);
    }

    // Snap to the nearest day
    _scrollToDay(nearestDayIndex, animate: true);
  }

  void _scrollToDay(int dayIndex, {bool animate = true}) {
    if (!_dayScrollController.hasClients || !mounted) return;

    final double screenWidth = MediaQuery.of(context).size.width;
    final double timeColumnWidth = 60.0;
    final double dayWidth = (screenWidth - timeColumnWidth) / 3;

    // Calculate which item index in the ListView corresponds to this dayIndex
    const int totalDays = 730;
    final int startDayIndex = _centerDayIndex - (totalDays ~/ 2);
    final int itemIndex = dayIndex - startDayIndex;

    // To center this day, we need to position it so it's the middle of 3 visible days
    // The middle day should be at position: itemIndex * dayWidth - dayWidth
    // This puts the target day in the center position of the 3-day view
    final double targetOffset = (itemIndex * dayWidth) - dayWidth;

    _isProgrammaticScroll = true;

    if (animate) {
      _dayScrollController
          .animateTo(
            targetOffset,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
          )
          .then((_) {
            if (mounted) {
              _isProgrammaticScroll = false;
            }
          });

      if (_headerScrollController.hasClients) {
        _headerScrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
        );
      }
    } else {
      _dayScrollController.jumpTo(targetOffset);
      if (_headerScrollController.hasClients) {
        _headerScrollController.jumpTo(targetOffset);
      }
      _isProgrammaticScroll = false;
    }
  }

  DateTime _getDayForIndex(int index) {
    final int daysDiff = index - _centerDayIndex;
    return DateTime(
      _today.year,
      _today.month,
      _today.day,
    ).add(Duration(days: daysDiff));
  }

  List<Reservation> _getReservationsForDay(DateTime day) {
    final List<Reservation> filtered = widget.reservations.where((
      Reservation reservation,
    ) {
      final DateTime date = reservation.startTime;
      return date.year == day.year &&
          date.month == day.month &&
          date.day == day.day;
    }).toList();

    // Debug: Log if we have reservations but they're not showing
    if (filtered.isNotEmpty && mounted) {
      // Silently return - reservations found
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double timeColumnWidth = 60.0;
    // Calculate day width: (screen width - timeline sidebar) / 3 days
    final double dayWidth = (screenSize.width - timeColumnWidth) / 3;

    // Generate a large range of days for infinite-like scrolling
    const int totalDays = 730; // 2 years worth of days
    final int startDayIndex = _centerDayIndex - (totalDays ~/ 2);

    return Stack(
      children: <Widget>[
        Column(
          children: <Widget>[
            // Pinned header with weekday selector
            _buildPinnedHeader(
              dayWidth,
              timeColumnWidth,
              startDayIndex,
              totalDays,
            ),

            // Timeline content
            Expanded(
              child: Row(
                children: <Widget>[
                  // Pinned time column
                  SizedBox(width: timeColumnWidth, child: _buildTimeColumn()),

                  // Scrollable days content
                  Expanded(
                    child: _buildScrollableDays(
                      dayWidth,
                      startDayIndex,
                      totalDays,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Reset button moved into the pinned header (see _buildPinnedHeader)
      ],
    );
  }

  Widget _buildPinnedHeader(
    double dayWidth,
    double timeColumnWidth,
    int startDayIndex,
    int totalDays,
  ) => Container(
    height: 80,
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
      children: <Widget>[
        // Reset to today button in header (left side)
        SizedBox(
          width: timeColumnWidth,
          child: Stack(
            children: <Widget>[
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                left: _wasTodayVisible ? -timeColumnWidth : 0,
                top: 0,
                bottom: 0,
                width: timeColumnWidth,
                child: AnimatedOpacity(
                  opacity: _wasTodayVisible ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: IgnorePointer(
                    ignoring: _wasTodayVisible,
                    child: Container(
                      alignment: Alignment.center,
                      child: AnimatedScale(
                        scale: _wasTodayVisible ? 0.8 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        child: FloatingActionButton(
                          mini: true,
                          onPressed: _resetToToday,
                          heroTag: 'resetToTodayButton',
                          child: const Icon(Icons.today, size: 20),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Scrollable header
        Expanded(
          child: ListView.builder(
            controller: _headerScrollController,
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalDays,
            itemBuilder: (BuildContext context, int index) {
              final int dayIndex = startDayIndex + index;
              final DateTime date = _getDayForIndex(dayIndex);
              final bool isToday = _isSameDay(date, _today);

              return _buildHeaderDay(date, isToday, dayWidth);
            },
          ),
        ),
      ],
    ),
  );

  Widget _buildHeaderDay(DateTime date, bool isToday, double dayWidth) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    final String weekday = DateFormat(
      'EEE',
      Localizations.localeOf(context).languageCode,
    ).format(date);
    final String monthDay = DateFormat(
      'MMM d',
      Localizations.localeOf(context).languageCode,
    ).format(date);

    return Container(
      width: dayWidth,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Hero(
        tag: 'day-${date.year}-${date.month}-${date.day}',
        flightShuttleBuilder: kFlightShuttleBuilder,
        createRectTween: (Rect? begin, Rect? end) =>
            CustomRectTween(begin: begin, end: end),
        child: Material(
          type: MaterialType.transparency,
          child: GestureDetector(
            onTap: () {
              final List<Reservation> dayReservations = _getReservationsForDay(
                date,
              );
              widget.onDayTap(date, dayReservations);
            },
            child: Container(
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    weekday,
                    style: textTheme.labelSmall?.copyWith(
                      color: isToday ? theme.primaryColor : theme.hintColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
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

  Widget _buildTimeColumn() {
    const int startHour = 0;
    const int endHour = 23;
    final int totalHours = endHour - startHour + 1;
    const double hourHeight = 60.0;

    return Container(
      decoration: BoxDecoration(
        color: kWhiteColor,
        border: Border(
          right: BorderSide(color: kGrayColor.withOpacity(0.2), width: 1),
        ),
      ),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          children: List.generate(totalHours, (int index) {
            final int hour = startHour + index;
            final DateTime time = DateTime(
              _today.year,
              _today.month,
              _today.day,
              hour,
            );

            return Container(
              height: hourHeight,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: kGrayColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              alignment: Alignment.topCenter,
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                DateFormat('HH:mm').format(time),
                style: context.textTheme.labelSmall?.copyWith(
                  color: kGrayColor500,
                  fontSize: 11,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildScrollableDays(
    double dayWidth,
    int startDayIndex,
    int totalDays,
  ) {
    const int startHour = 0;
    const int endHour = 23;
    final int totalHours = endHour - startHour + 1;
    const double hourHeight = 60.0;

    // Return a horizontal ListView that contains full-height day columns
    // The vertical scrolling is handled by the outer NestedScrollView
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 20),
      child: SizedBox(
        height: totalHours * hourHeight,
        child: ListView.builder(
          controller: _dayScrollController,
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          itemCount: totalDays,
          itemBuilder: (BuildContext context, int index) {
            final int dayIndex = startDayIndex + index;
            final DateTime date = _getDayForIndex(dayIndex);
            final List<Reservation> dayReservations = _getReservationsForDay(
              date,
            );

            return _buildDayColumn(
              date,
              dayReservations,
              dayWidth,
              totalHours,
              hourHeight,
              startHour,
            );
          },
        ),
      ),
    );
  }

  Widget _buildDayColumn(
    DateTime date,
    List<Reservation> dayReservations,
    double dayWidth,
    int totalHours,
    double hourHeight,
    int startHour,
  ) {
    final bool isToday = _isSameDay(date, _today);

    // Group overlapping reservations
    final List<List<Reservation>> reservationGroups =
        _groupOverlappingReservations(dayReservations, startHour);

    return Container(
      width: dayWidth,
      color: Colors.transparent,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // Grid background
          Column(
            children: List.generate(
              totalHours,
              (int index) => Container(
                height: hourHeight,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: kGrayColor.withOpacity(0.2),
                      width: 1,
                    ),
                    right: BorderSide(
                      color: kGrayColor.withOpacity(0.1),
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Reservation blocks (grouped or single)
          ...reservationGroups.map((List<Reservation> group) {
            if (group.length > 1) {
              // Multiple overlapping reservations - show as grouped container
              return _buildGroupedReservationBlock(
                group,
                startHour,
                totalHours,
                hourHeight,
              );
            } else {
              // Single reservation - show normally
              return _buildReservationBlock(
                group.first,
                startHour,
                totalHours,
                hourHeight,
              );
            }
          }),

          // Current time indicator (if today) - render last so it's on top
          if (isToday) _buildCurrentTimeIndicator(startHour, hourHeight),
        ],
      ),
    );
  }

  Widget _buildCurrentTimeIndicator(int startHour, double hourHeight) {
    const int endHour = 23;

    // Only show indicator if current time is within visible hours
    if (_currentTime.hour < startHour || _currentTime.hour > endHour) {
      return const SizedBox.shrink();
    }

    final int currentMinutes =
        (_currentTime.hour - startHour) * 60 + _currentTime.minute;
    final double topOffset = (currentMinutes / 60) * hourHeight;

    return Positioned(
      top: topOffset,
      left: 0,
      right: 0,
      child: Row(
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Container(height: 2, color: Colors.red.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }

  /// Group overlapping reservations together
  List<List<Reservation>> _groupOverlappingReservations(
    List<Reservation> reservations,
    int startHour,
  ) {
    if (reservations.isEmpty) return <List<Reservation>>[];

    // Sort reservations by start time
    final List<Reservation> sorted = List<Reservation>.from(reservations)
      ..sort(
        (Reservation a, Reservation b) => a.startTime.compareTo(b.startTime),
      );

    final List<List<Reservation>> groups = <List<Reservation>>[];
    List<Reservation> currentGroup = <Reservation>[sorted.first];

    for (int i = 1; i < sorted.length; i++) {
      final Reservation current = sorted[i];

      // Check if current reservation overlaps with any in the current group
      final bool overlaps = currentGroup.any(
        (Reservation r) =>
            current.startTime.isBefore(r.finishTime) &&
            current.finishTime.isAfter(r.startTime),
      );

      if (overlaps) {
        currentGroup.add(current);
      } else {
        groups.add(currentGroup);
        currentGroup = <Reservation>[current];
      }
    }

    // Add the last group
    if (currentGroup.isNotEmpty) {
      groups.add(currentGroup);
    }

    return groups;
  }

  /// Build a grouped container for overlapping reservations
  Widget _buildGroupedReservationBlock(
    List<Reservation> reservations,
    int startHour,
    int totalHours,
    double hourHeight,
  ) {
    // Find the earliest start and latest end time
    final DateTime earliestStart = reservations
        .map((Reservation r) => r.startTime)
        .reduce((DateTime a, DateTime b) => a.isBefore(b) ? a : b);
    final DateTime latestEnd = reservations
        .map((Reservation r) => r.finishTime)
        .reduce((DateTime a, DateTime b) => a.isAfter(b) ? a : b);

    final int startMinutes =
        (earliestStart.hour - startHour) * 60 + earliestStart.minute;
    final int endMinutes = (latestEnd.hour - startHour) * 60 + latestEnd.minute;

    // Allow reservations that start before or end after visible hours
    if (startMinutes >= (totalHours * 60) || endMinutes <= 0) {
      return const SizedBox.shrink();
    }

    // Clamp to visible range
    final double top =
        ((startMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
    final double bottom =
        ((endMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
    final double height = bottom - top;

    return Positioned(
      top: top,
      left: 4,
      right: 4,
      height: height,
      child: GestureDetector(
        onTap: () {
          widget.onDayTap(earliestStart, reservations);
        },
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: kPrimaryColor.withValues(alpha: 0.8),
              width: 2,
            ),
          ),
          child: Column(
            spacing: 8,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Small indicators for each reservation
              Wrap(
                spacing: 4,
                runSpacing: 4,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: reservations
                    .map(
                      (Reservation r) => Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: r.badgeColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                      ),
                    )
                    .toList(),
              ),

              if (height > 80)
                Text(
                  '${DateFormat('HH:mm').format(earliestStart)} - ${DateFormat('HH:mm').format(latestEnd)}',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 9,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReservationBlock(
    Reservation reservation,
    int startHour,
    int totalHours,
    double hourHeight,
  ) {
    final DateTime startTime = reservation.startTime;
    final DateTime endTime = reservation.finishTime;

    final int startMinutes =
        (startTime.hour - startHour) * 60 + startTime.minute;
    final int endMinutes = (endTime.hour - startHour) * 60 + endTime.minute;
    final int durationMinutes = endMinutes - startMinutes;

    // Allow reservations that start before or end after visible hours (partial visibility)
    if (startMinutes >= (totalHours * 60) ||
        endMinutes <= 0 ||
        durationMinutes <= 0) {
      return const SizedBox.shrink();
    }

    // Clamp to visible range
    final double top =
        ((startMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
    final double bottom =
        ((endMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
    final double height = bottom - top;

    return Positioned(
      top: top,
      left: 4,
      right: 4,
      height: height,
      child: ReservationBlock(
        reservation: reservation,
        specialists: widget.specialists,
        textTheme: context.textTheme,
        timeFormat: 'HH:mm',
        onTap: () => widget.onDayTap(startTime, <Reservation>[reservation]),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
