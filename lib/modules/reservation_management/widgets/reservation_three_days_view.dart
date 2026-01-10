import 'dart:async';

// easy_localization removed (not used in this file)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_block.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:transparent_pointer/transparent_pointer.dart';

/// Helper class for time slot ranges
class _TimeSlotRange {
  final int start;
  final int end;
  final bool isEmpty;

  const _TimeSlotRange({
    required this.start,
    required this.end,
    required this.isEmpty,
  });

  int get hourCount => end - start + 1;
}

class ReservationThreeDaysView extends StatefulWidget {
  final List<Reservation> reservations;
  final List<User> specialists;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;
  final int? initialPage;
  final ValueChanged<int>? onPageChanged;
  final bool isExpanded;
  final bool enableShimmer;

  /// Extra bottom padding to avoid floating controls overlapping the timeline
  final double bottomPadding;

  /// Callback when user long-presses on a time slot
  /// The second parameter indicates whether the selected value includes a time portion.
  final Function(DateTime dateTime, bool hasTime)? onTimeLongPress;

  const ReservationThreeDaysView({
    required this.reservations,
    required this.specialists,
    required this.onDayTap,
    this.initialPage,
    this.onPageChanged,
    this.isExpanded = false,
    this.onTimeLongPress,
    this.enableShimmer = false,
    this.bottomPadding = 0.0,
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

  late DateTime _today;
  static const int _centerDayIndex = 365;

  Timer? _scrollEndTimer;
  Timer? _uiUpdateDebouncer;
  int _currentCenterDayIndex = _centerDayIndex;
  int _lastVisibleCenterDayIndex = _centerDayIndex;
  late DateTime _currentTime;

  // Enable to print debug info about which reservations are considered
  // Set to false in production
  static const bool _debugReservations = true;

  // Track previous visibility to limit rebuilds
  bool _wasTodayVisible = true;

  // Track if we're programmatically scrolling to avoid interference
  bool _isProgrammaticScroll = false;

  // Cache for expensive computations
  Map<String, List<Reservation>>? _cachedReservationsByDay;
  List<_TimeSlotRange>? _cachedTimeSlots;
  bool? _cachedIsExpanded;
  int? _cachedReservationHash;

  String get _userTimeFormat =>
      GetIt.I<UserSettingsCubit>().state.userPreferences.timeFormat;

  @override
  void dispose() {
    _scrollEndTimer?.cancel();
    _uiUpdateDebouncer?.cancel();
    _dayScrollController.removeListener(_onDayScroll);
    _dayScrollController.removeListener(_detectScrollStop);
    _dayScrollController.removeListener(_updateResetButtonVisibility);
    _dayScrollController.dispose();
    _headerScrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    // Initialize today as salon time at the start of initState
    _today = DateTimeUtils.getCurrentTimeInSalonTimezone();
    _currentTime = DateTimeUtils.getCurrentTimeInSalonTimezone();

    // Always start at today (center index), ignore persisted page index
    // because it represents a date offset that may be from a previous session
    final int initialDayIndex = _centerDayIndex;
    _currentCenterDayIndex = initialDayIndex;
    _lastVisibleCenterDayIndex = initialDayIndex;

    _dayScrollController = ScrollController();
    _headerScrollController = ScrollController();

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

  @override
  void didUpdateWidget(ReservationThreeDaysView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Invalidate caches when relevant properties change
    bool needsRebuild = false;

    if (oldWidget.isExpanded != widget.isExpanded) {
      _cachedTimeSlots = null;
      _cachedIsExpanded = null;
      needsRebuild = true;
    }

    if (oldWidget.reservations != widget.reservations) {
      _cachedReservationsByDay = null;
      _cachedReservationHash = null;
      _cachedTimeSlots = null;
      needsRebuild = true;
    }

    if (needsRebuild && mounted) {
      setState(() {});
    }
  }

  void _updateResetButtonVisibility() {
    if (!_dayScrollController.hasClients || !mounted) {
      return;
    }

    // Debounce UI updates during scroll to reduce rebuilds
    _uiUpdateDebouncer?.cancel();
    _uiUpdateDebouncer = Timer(const Duration(milliseconds: 100), () {
      if (!mounted || !_dayScrollController.hasClients) return;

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

      // Track centered day changes for UI updates, without affecting
      // snap/page-change logic (which relies on _currentCenterDayIndex).
      final bool centerDayChanged =
          _lastVisibleCenterDayIndex != centeredDayIndex;
      if (centerDayChanged) {
        _lastVisibleCenterDayIndex = centeredDayIndex;
      }

      // Today is visible if it falls within the current 3-day window
      final bool todayVisible =
          (_centerDayIndex >= centeredDayIndex - 1 &&
          _centerDayIndex <= centeredDayIndex + 1);

      // Rebuild when: today visibility changes OR center day changes in collapsed mode
      final bool shouldRebuild =
          (todayVisible != _wasTodayVisible) ||
          (centerDayChanged && !widget.isExpanded);

      if (shouldRebuild) {
        _wasTodayVisible = todayVisible;
        if (mounted) setState(() {});
      }
    });
  }

  void _resetToToday() {
    _scrollToDay(_centerDayIndex, animate: true);
  }

  void _onDayScroll() {
    if (_isProgrammaticScroll) {
      return;
    }
    if (!_dayScrollController.hasClients ||
        !_headerScrollController.hasClients) {
      return;
    }

    // Mirror the day scroll offset to the header so the day labels stay aligned
    _headerScrollController.jumpTo(_dayScrollController.offset);
  }

  void _updateTime() {
    _currentTime = DateTimeUtils.getCurrentTimeInSalonTimezone();
    if (mounted) {
      setState(() {});
    }
    // Schedule next update
    Future.delayed(const Duration(minutes: 1), _updateTime);
  }

  void _detectScrollStop() {
    if (_isProgrammaticScroll) {
      return;
    }

    _scrollEndTimer?.cancel();
    _scrollEndTimer = Timer(const Duration(milliseconds: 150), () {
      if (!_dayScrollController.hasClients) {
        return;
      }
      _snapToNearestDay();
    });
  }

  void _snapToNearestDay() {
    if (!_dayScrollController.hasClients || !mounted) {
      return;
    }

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
      _lastVisibleCenterDayIndex = nearestDayIndex;
      widget.onPageChanged?.call(nearestDayIndex);
      // Trigger rebuild to update merged time slots for new visible days
      if (mounted && !widget.isExpanded) {
        setState(() {});
      }
    }

    // Snap to the nearest day
    _scrollToDay(nearestDayIndex, animate: true);
  }

  void _scrollToDay(int dayIndex, {bool animate = true}) {
    if (!_dayScrollController.hasClients || !mounted) {
      return;
    }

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
              // Ensure page change is emitted for programmatic navigations
              // so the parent cubit can react (show overlay / fetch data).
              final int nearestDayIndex = dayIndex;
              if (nearestDayIndex != _currentCenterDayIndex) {
                _currentCenterDayIndex = nearestDayIndex;
                _lastVisibleCenterDayIndex = nearestDayIndex;
                widget.onPageChanged?.call(nearestDayIndex);
                if (mounted && !widget.isExpanded) {
                  setState(() {});
                }
              }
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
      // Immediate jump: also notify page change so cubit reloads.
      final int nearestDayIndex = dayIndex;
      if (nearestDayIndex != _currentCenterDayIndex) {
        _currentCenterDayIndex = nearestDayIndex;
        _lastVisibleCenterDayIndex = nearestDayIndex;
        widget.onPageChanged?.call(nearestDayIndex);
        if (mounted && !widget.isExpanded) {
          setState(() {});
        }
      }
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
    // Build cache if needed
    if (_cachedReservationsByDay == null ||
        _cachedReservationHash != widget.reservations.hashCode) {
      _cachedReservationsByDay = <String, List<Reservation>>{};
      _cachedReservationHash = widget.reservations.hashCode;

      for (final Reservation reservation in widget.reservations) {
        // Check multiple days if reservation spans midnight
        final DateTime startDay = DateTime(
          reservation.startTime.year,
          reservation.startTime.month,
          reservation.startTime.day,
        );

        if (_reservationIntersectsDay(reservation, startDay)) {
          final String key = _getDayKey(startDay);
          _cachedReservationsByDay!
              .putIfAbsent(key, () => <Reservation>[])
              .add(reservation);
        }

        // Check next day if reservation might span midnight
        final DateTime nextDay = startDay.add(const Duration(days: 1));
        if (_reservationIntersectsDay(reservation, nextDay)) {
          final String key = _getDayKey(nextDay);
          if (!_cachedReservationsByDay!.containsKey(key) ||
              !_cachedReservationsByDay![key]!.contains(reservation)) {
            _cachedReservationsByDay!
                .putIfAbsent(key, () => <Reservation>[])
                .add(reservation);
          }
        }
      }
    }

    final String dayKey = _getDayKey(day);
    return _cachedReservationsByDay![dayKey] ?? <Reservation>[];
  }

  String _getDayKey(DateTime date) => '${date.year}-${date.month}-${date.day}';

  /// Get reservations for the currently visible 3-day window
  /// Filters out dummy reservations to prevent timeline resize during shimmer
  List<Reservation> _getVisibleThreeDayReservations() {
    // Calculate the 3 visible days (previous, current, next)
    final DateTime centerDay = _getDayForIndex(_currentCenterDayIndex);
    final DateTime previousDay = centerDay.subtract(const Duration(days: 1));
    final DateTime nextDay = centerDay.add(const Duration(days: 1));

    return widget.reservations
        .where(
          (Reservation reservation) =>
              // Filter out dummy reservations from time slot calculations
              !(reservation.id?.startsWith('dummy_') ?? false) &&
              (_reservationIntersectsDay(reservation, previousDay) ||
                  _reservationIntersectsDay(reservation, centerDay) ||
                  _reservationIntersectsDay(reservation, nextDay)),
        )
        .toList();
  }

  // Normalize reservation times to local and ensure end >= start by
  // treating an end that is before start as occurring on the next day.
  List<DateTime> _normalizeReservationTimes(Reservation reservation) {
    final DateTime startLocal = reservation.startTime.toLocal();
    DateTime endLocal = reservation.finishTime.toLocal();
    // If end is before start (bad data or timezone skew),
    // default to a 30-minute duration from start.
    if (endLocal.isBefore(startLocal) ||
        endLocal.difference(startLocal).inMinutes < 10) {
      endLocal = startLocal.add(const Duration(minutes: 30));
    }
    return <DateTime>[startLocal, endLocal];
  }

  // Returns true if the reservation overlaps any moment of the given `day`.
  bool _reservationIntersectsDay(Reservation reservation, DateTime day) {
    final DateTime dayStart = DateTime(day.year, day.month, day.day);
    final DateTime dayEnd = dayStart.add(const Duration(days: 1));

    final List<DateTime> norm = _normalizeReservationTimes(reservation);
    final DateTime start = norm[0];
    final DateTime end = norm[1];

    return start.isBefore(dayEnd) && end.isAfter(dayStart);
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

    return BlocSelector<UserSettingsCubit, UserSettingsState, String>(
      selector: (UserSettingsState s) => s.userPreferences.timeFormat,
      builder: (BuildContext context, String timeFormat) => Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              // Pinned header with weekday selector
              RepaintBoundary(
                child: _buildPinnedHeader(
                  dayWidth,
                  timeColumnWidth,
                  startDayIndex,
                  totalDays,
                ),
              ),

              // Timeline content
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    // Calculate time slots for height computation
                    const int startHour = 0;
                    const int endHour = 23;
                    const double hourHeight = 60.0;
                    const double collapsedEmptySlotHeight = 50.0;

                    List<_TimeSlotRange> timeSlots;
                    if (widget.isExpanded) {
                      final int totalHours = endHour - startHour + 1;
                      timeSlots = List.generate(
                        totalHours,
                        (int index) => _TimeSlotRange(
                          start: startHour + index,
                          end: startHour + index,
                          isEmpty: false,
                        ),
                      );
                    } else {
                      final List<Reservation> visibleReservations =
                          _getVisibleThreeDayReservations();
                      timeSlots = _computeMergedTimeSlots(
                        visibleReservations,
                        startHour,
                        endHour,
                      );
                    }

                    final double totalHeight = timeSlots.fold<double>(
                      0.0,
                      (double sum, _TimeSlotRange slot) =>
                          sum +
                          (slot.isEmpty &&
                                  !widget.isExpanded &&
                                  slot.hourCount > 1
                              ? collapsedEmptySlotHeight
                              : slot.hourCount * hourHeight),
                    );

                    // Use the larger of calculated height or available height to fill space
                    final double effectiveHeight = widget.isExpanded
                        ? totalHeight
                        : (totalHeight > constraints.maxHeight
                              ? totalHeight
                              : constraints.maxHeight);

                    return AnimatedSize(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOutCubic,
                      child: Row(
                        children: <Widget>[
                          // Pinned time column with RepaintBoundary
                          RepaintBoundary(
                            child: SizedBox(
                              width: timeColumnWidth,
                              child: _buildTimeColumn(effectiveHeight),
                            ),
                          ),

                          // Scrollable days content with RepaintBoundary
                          Expanded(
                            child: RepaintBoundary(
                              child: _buildScrollableDays(
                                dayWidth,
                                startDayIndex,
                                totalDays,
                                effectiveHeight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }, // close LayoutBuilder.builder
                ), // close LayoutBuilder
              ), // close Expanded
            ], // close Column children
          ), // close Column
        ],
      ),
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
                left: context.isRtl
                    ? null
                    : (_wasTodayVisible ? -timeColumnWidth : 0),
                right: context.isRtl
                    ? (_wasTodayVisible ? -timeColumnWidth : 0)
                    : null,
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

    final String weekday = date.formatWithLatinDigits(
      'EEE',
      Localizations.localeOf(context).languageCode,
    );
    final String monthDay = date.formatWithLatinDigits(
      'MMM d',
      Localizations.localeOf(context).languageCode,
    );

    return RepaintBoundary(
      child: Container(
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
                final List<Reservation> dayReservations =
                    _getReservationsForDay(date);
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
      ),
    );
  }

  /// Compute merged time slots for collapsed timeline view
  /// Merges starting empty hours into 2-hour blocks
  /// Keeps rest as individual hourly slots after first reservation
  List<_TimeSlotRange> _computeMergedTimeSlots(
    List<Reservation> allReservations,
    int startHour,
    int endHour,
  ) {
    // Return cached result if expansion state and reservations haven't changed
    if (_cachedTimeSlots != null &&
        _cachedIsExpanded == widget.isExpanded &&
        _cachedReservationHash == allReservations.hashCode) {
      return _cachedTimeSlots!;
    }

    // Create set of hours that have reservations (normalized, crossing midnight supported)
    final Set<int> occupiedHours = <int>{};
    for (final Reservation reservation in allReservations) {
      final List<DateTime> norm = _normalizeReservationTimes(reservation);
      DateTime marker = DateTime(
        norm[0].year,
        norm[0].month,
        norm[0].day,
        norm[0].hour,
      );
      int safety = 0;
      while ((marker.isBefore(norm[1]) || marker.isAtSameMomentAs(norm[1])) &&
          safety < 48) {
        occupiedHours.add(marker.hour);
        marker = marker.add(const Duration(hours: 1));
        safety++;
      }
    }

    final List<_TimeSlotRange> slots = <_TimeSlotRange>[];

    if (occupiedHours.isEmpty) {
      // All empty - return 12 slots of 2 hours each (0-1, 2-3, 4-5, ... 22-23)
      for (int hour = startHour; hour <= endHour; hour += 2) {
        final int endSlotHour = (hour + 1 <= endHour) ? hour + 1 : hour;
        slots.add(_TimeSlotRange(start: hour, end: endSlotHour, isEmpty: true));
      }
      _cachedTimeSlots = slots;
      _cachedIsExpanded = widget.isExpanded;
      return slots;
    }

    // Find the first occupied hour
    final int firstOccupiedHour = occupiedHours.reduce(
      (int a, int b) => a < b ? a : b,
    );

    // Merge starting empty slots into 2-hour blocks (before first reservation)
    for (int hour = startHour; hour < firstOccupiedHour; hour += 2) {
      final int endSlotHour = (hour + 1 < firstOccupiedHour) ? hour + 1 : hour;
      slots.add(_TimeSlotRange(start: hour, end: endSlotHour, isEmpty: true));
    }

    // Add remaining hours individually (from first reservation onwards)
    for (int hour = firstOccupiedHour; hour <= endHour; hour++) {
      slots.add(
        _TimeSlotRange(
          start: hour,
          end: hour,
          isEmpty: !occupiedHours.contains(hour),
        ),
      );
    }

    // Cache the result
    _cachedTimeSlots = slots;
    _cachedIsExpanded = widget.isExpanded;
    return slots;
  }

  Widget _buildTimeColumn(double? effectiveHeight) {
    const int startHour = 0;
    const int endHour = 23;
    const double hourHeight = 60.0;
    const double collapsedEmptySlotHeight =
        50.0; // Reduced height for merged empty slots

    // Compute time slots based on expand/collapse state
    List<_TimeSlotRange> timeSlots;
    if (widget.isExpanded) {
      // Expanded mode: show all hours individually
      timeSlots = List.generate(
        endHour - startHour + 1,
        (int index) => _TimeSlotRange(
          start: startHour + index,
          end: startHour + index,
          isEmpty: false,
        ),
      );
    } else {
      // Collapsed mode: compute merged slots across visible 3-day window
      final List<Reservation> visibleReservations =
          _getVisibleThreeDayReservations();
      timeSlots = _computeMergedTimeSlots(
        visibleReservations,
        startHour,
        endHour,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: kWhiteColor,
        border: Border(
          right: BorderSide(color: kGrayColor.withOpacity(0.2), width: 1),
        ),
      ),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: 20 + widget.bottomPadding),
        child: SizedBox(
          height: effectiveHeight,
          child: Column(
            children: timeSlots.map((_TimeSlotRange slot) {
              final DateTime startTime = DateTime(
                _today.year,
                _today.month,
                _today.day,
                slot.start,
              );

              // Use reduced height for merged empty slots in collapsed mode
              final double slotHeight =
                  slot.isEmpty && !widget.isExpanded && slot.hourCount > 1
                  ? collapsedEmptySlotHeight
                  : slot.hourCount * hourHeight;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutQuart,
                height: slotHeight,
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
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) =>
                          FadeTransition(opacity: animation, child: child),
                  child: slot.isEmpty && slot.hourCount > 1
                      ? Text(
                          key: ValueKey('range-${slot.start}-${slot.end}'),
                          '${startTime.formatDateToTimeWithLatinDigits(timeFormat: _userTimeFormat, languageCode: context.languageCode)}\n -\n${DateTime(_today.year, _today.month, _today.day, slot.end + 1).formatDateToTimeWithLatinDigits(timeFormat: _userTimeFormat, languageCode: context.languageCode)}',
                          textAlign: TextAlign.center,
                          softWrap: true,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: kGrayColor500,
                            fontSize: 10,
                          ),
                        )
                      : Text(
                          key: ValueKey('hour-${slot.start}'),
                          startTime.formatDateToTimeWithLatinDigits(
                            timeFormat: _userTimeFormat,
                            languageCode: context.languageCode,
                          ),
                          style: context.textTheme.labelSmall?.copyWith(
                            color: kGrayColor500,
                            fontSize: widget.isExpanded ? 11 : 10,
                          ),
                        ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildScrollableDays(
    double dayWidth,
    int startDayIndex,
    int totalDays,
    double effectiveHeight,
  ) {
    const int startHour = 0;
    const int endHour = 23;
    const double hourHeight = 60.0;
    const double collapsedEmptySlotHeight = 50.0;

    // Compute time slots based on expand/collapse state
    List<_TimeSlotRange> timeSlots;
    if (widget.isExpanded) {
      // Expanded mode: show all hours individually
      final int totalHours = endHour - startHour + 1;
      timeSlots = List.generate(
        totalHours,
        (int index) => _TimeSlotRange(
          start: startHour + index,
          end: startHour + index,
          isEmpty: false,
        ),
      );
    } else {
      // Collapsed mode: compute merged slots across visible 3-day window
      final List<Reservation> visibleReservations =
          _getVisibleThreeDayReservations();
      timeSlots = _computeMergedTimeSlots(
        visibleReservations,
        startHour,
        endHour,
      );
    }

    // Return a horizontal ListView that contains full-height day columns
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: 20 + widget.bottomPadding),
      child: SizedBox(
        height: effectiveHeight,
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
              timeSlots,
              hourHeight,
              collapsedEmptySlotHeight,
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
    List<_TimeSlotRange> timeSlots,
    double hourHeight,
    double collapsedEmptySlotHeight,
    int startHour,
  ) {
    final bool isToday = _isSameDay(date, _today);

    // Calculate total hours span for positioning (regardless of merge state)
    final int totalHours = timeSlots.isEmpty
        ? 24
        : timeSlots.last.end - timeSlots.first.start + 1;

    // Build hour-to-position mapping for collapsed mode
    final Map<int, double> hourToPosition = <int, double>{};
    double currentPosition = 0.0;
    for (final _TimeSlotRange slot in timeSlots) {
      for (int hour = slot.start; hour <= slot.end; hour++) {
        hourToPosition[hour] = currentPosition;
        if (hour < slot.end) {
          // Use smaller height for merged empty slots, full height otherwise
          currentPosition +=
              (slot.isEmpty && !widget.isExpanded && slot.hourCount > 1
              ? collapsedEmptySlotHeight / slot.hourCount
              : hourHeight);
        }
      }
      // Move to next slot
      if (slot == timeSlots.last) {
        break;
      }
      currentPosition +=
          (slot.isEmpty && !widget.isExpanded && slot.hourCount > 1
          ? collapsedEmptySlotHeight / slot.hourCount
          : hourHeight);
    }

    // Group overlapping reservations
    final List<List<Reservation>> reservationGroups =
        _groupOverlappingReservations(dayReservations, startHour);

    return Container(
      width: dayWidth,
      color: Colors.transparent,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // Grid background using time slots with animations
          GestureDetector(
            // Open day detail when timeline is tapped
            onTap: () => widget.onDayTap(date, dayReservations),
            onLongPressStart: (LongPressStartDetails details) {
              if (widget.onTimeLongPress != null) {
                // Calculate which hour was long-pressed based on Y position
                final RenderBox? box = context.findRenderObject() as RenderBox?;
                if (box != null) {
                  final double localY = details.localPosition.dy;
                  double accumulatedHeight = 0.0;

                  for (final _TimeSlotRange slot in timeSlots) {
                    final double slotHeight =
                        slot.isEmpty && !widget.isExpanded && slot.hourCount > 1
                        ? collapsedEmptySlotHeight
                        : slot.hourCount * hourHeight;

                    if (localY >= accumulatedHeight &&
                        localY < accumulatedHeight + slotHeight) {
                      // Found the slot - calculate specific hour and minute
                      final double offsetInSlot = localY - accumulatedHeight;
                      final double fractionInSlot = offsetInSlot / slotHeight;

                      // For multi-hour slots, calculate which hour within the range
                      final int hourOffset = (fractionInSlot * slot.hourCount)
                          .floor();
                      final int targetHour = slot.start + hourOffset;

                      // Calculate minute within the hour
                      final double hourFraction =
                          (fractionInSlot * slot.hourCount) - hourOffset;
                      final int minute = (hourFraction * 60).floor();

                      final DateTime selectedDateTime = DateTime(
                        date.year,
                        date.month,
                        date.day,
                        targetHour.clamp(0, 23),
                        minute.clamp(0, 59),
                      );

                      widget.onTimeLongPress!(selectedDateTime, true);
                      break;
                    }

                    accumulatedHeight += slotHeight;
                  }
                }
              }
            },
            child: Column(
              children: timeSlots.map((_TimeSlotRange slot) {
                final double slotHeight =
                    slot.isEmpty && !widget.isExpanded && slot.hourCount > 1
                    ? collapsedEmptySlotHeight
                    : slot.hourCount * hourHeight;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutQuart,
                  height: slotHeight,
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
                );
              }).toList(),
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
                hourToPosition,
                collapsedEmptySlotHeight,
              );
            } else {
              // Single reservation - show normally
              return _buildReservationBlock(
                group.first,
                startHour,
                totalHours,
                hourHeight,
                hourToPosition,
                collapsedEmptySlotHeight,
              );
            }
          }),

          // Current time indicator (if today) - render last so it's on top
          if (isToday)
            _buildCurrentTimeIndicator(
              startHour,
              hourHeight,
              hourToPosition,
              collapsedEmptySlotHeight,
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentTimeIndicator(
    int startHour,
    double hourHeight,
    Map<int, double> hourToPosition,
    double collapsedEmptySlotHeight,
  ) {
    const int endHour = 23;

    // Only show indicator if current time is within visible hours
    if (_currentTime.hour < startHour || _currentTime.hour > endHour) {
      return const SizedBox.shrink();
    }

    // Calculate position based on hour mapping (for collapsed mode)
    final double topOffset;
    if (widget.isExpanded || hourToPosition.isEmpty) {
      // Expanded mode: use simple calculation
      final int currentMinutes =
          (_currentTime.hour - startHour) * 60 + _currentTime.minute;
      topOffset = (currentMinutes / 60) * hourHeight;
    } else {
      // Collapsed mode: use hour-to-position mapping
      final int currentHour = _currentTime.hour;
      final double basePosition = hourToPosition[currentHour] ?? 0.0;
      final double minuteOffset = (_currentTime.minute / 60.0) * hourHeight;
      topOffset = basePosition + minuteOffset;
    }

    return Positioned(
      top: topOffset,
      left: 0,
      right: 0,
      child: TransparentPointer(
        transparent: true,
        child: Row(
          children: <Widget>[
            const FaIcon(
              FontAwesomeIcons.clock,
              size: 12,
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
            Expanded(
              child: Container(height: 2, color: Colors.red.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );
  }

  /// Group overlapping reservations together
  List<List<Reservation>> _groupOverlappingReservations(
    List<Reservation> reservations,
    int startHour,
  ) {
    if (reservations.isEmpty) {
      return <List<Reservation>>[];
    }

    // Sort reservations by normalized (local) start time
    final List<Reservation> sorted = List<Reservation>.from(reservations)
      ..sort((Reservation a, Reservation b) {
        final DateTime aStart = _normalizeReservationTimes(a)[0];
        final DateTime bStart = _normalizeReservationTimes(b)[0];
        return aStart.compareTo(bStart);
      });

    final List<List<Reservation>> groups = <List<Reservation>>[];
    List<Reservation> currentGroup = <Reservation>[sorted.first];

    for (int i = 1; i < sorted.length; i++) {
      final Reservation current = sorted[i];

      // Check if current reservation overlaps with any in the current group using normalized times
      final List<DateTime> curNorm = _normalizeReservationTimes(current);
      final DateTime curStart = curNorm[0];
      final DateTime curEnd = curNorm[1];

      final bool overlaps = currentGroup.any((Reservation r) {
        final List<DateTime> rNorm = _normalizeReservationTimes(r);
        final DateTime rStart = rNorm[0];
        final DateTime rEnd = rNorm[1];
        return curStart.isBefore(rEnd) && curEnd.isAfter(rStart);
      });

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
    Map<int, double> hourToPosition,
    double collapsedEmptySlotHeight,
  ) {
    // Find the earliest start and latest end time using normalized local times
    final List<DateTime> normalizedStarts = reservations
        .map((Reservation r) => _normalizeReservationTimes(r)[0])
        .toList();
    final List<DateTime> normalizedEnds = reservations
        .map((Reservation r) => _normalizeReservationTimes(r)[1])
        .toList();

    final DateTime earliestStart = normalizedStarts.reduce(
      (DateTime a, DateTime b) => a.isBefore(b) ? a : b,
    );
    final DateTime latestEnd = normalizedEnds.reduce(
      (DateTime a, DateTime b) => a.isAfter(b) ? a : b,
    );

    final int startMinutes =
        (earliestStart.hour - startHour) * 60 + earliestStart.minute;
    final int endMinutes = (latestEnd.hour - startHour) * 60 + latestEnd.minute;

    if (_debugReservations) {
      debugPrint(
        'GroupedReservationBlock: count=${reservations.length} earliest=$earliestStart latest=$latestEnd startHour=$startHour totalHours=$totalHours startMinutes=$startMinutes endMinutes=$endMinutes',
      );
    }

    // Allow reservations that start before or end after visible hours
    if (startMinutes >= (totalHours * 60) || endMinutes <= 0) {
      if (_debugReservations) {
        debugPrint(
          'GroupedReservationBlock: skipping block (out of visible range) startMinutes=$startMinutes endMinutes=$endMinutes totalMinutes=${totalHours * 60}',
        );
      }
      return const SizedBox.shrink();
    }

    // Calculate position based on hour mapping (for collapsed mode)
    final double top;
    final double bottom;
    if (widget.isExpanded || hourToPosition.isEmpty) {
      // Expanded mode: use simple calculation
      top = ((startMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
      bottom = ((endMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
    } else {
      // Collapsed mode: use hour-to-position mapping
      final int startHourOfDay = earliestStart.hour;
      final int endHourOfDay = latestEnd.hour;
      final double baseStartPosition = hourToPosition[startHourOfDay] ?? 0.0;
      final double baseEndPosition = hourToPosition[endHourOfDay] ?? 0.0;

      // Add minute offsets
      final double minuteOffset = (earliestStart.minute / 60.0) * hourHeight;
      final double endMinuteOffset = (latestEnd.minute / 60.0) * hourHeight;

      top = baseStartPosition + minuteOffset;
      bottom = baseEndPosition + endMinuteOffset;
    }
    final double height = bottom - top;
    if (_debugReservations && height <= 0) {
      debugPrint(
        'GroupedReservationBlock: computed non-positive height=$height top=$top bottom=$bottom for reservations=${reservations.map((Reservation r) {
          final List<DateTime> n = _normalizeReservationTimes(r);
          return '${n[0].toIso8601String()}->${n[1].toIso8601String()}';
        }).join(', ')}',
      );
    }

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
          alignment: Alignment.center,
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
                  '${earliestStart.formatDateToTimeWithLatinDigits(timeFormat: _userTimeFormat, languageCode: context.languageCode)} - ${latestEnd.formatDateToTimeWithLatinDigits(timeFormat: _userTimeFormat, languageCode: context.languageCode)}',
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
    Map<int, double> hourToPosition,
    double collapsedEmptySlotHeight,
  ) {
    final List<DateTime> norm = _normalizeReservationTimes(reservation);
    final DateTime startTime = norm[0];
    final DateTime endTime = norm[1];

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

    // Calculate position based on hour mapping (for collapsed mode)
    final double top;
    final double bottom;
    if (widget.isExpanded || hourToPosition.isEmpty) {
      // Expanded mode: use simple calculation
      top = ((startMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
      bottom = ((endMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
    } else {
      // Collapsed mode: use hour-to-position mapping
      final int startHourOfDay = startTime.hour;
      final int endHourOfDay = endTime.hour;
      final double baseStartPosition = hourToPosition[startHourOfDay] ?? 0.0;
      final double baseEndPosition = hourToPosition[endHourOfDay] ?? 0.0;

      // Add minute offsets
      final double minuteOffset = (startTime.minute / 60.0) * hourHeight;
      final double endMinuteOffset = (endTime.minute / 60.0) * hourHeight;

      top = baseStartPosition + minuteOffset;
      bottom = baseEndPosition + endMinuteOffset;
    }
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
        timeFormat: _userTimeFormat,
        onTap: () => widget.onDayTap(startTime, <Reservation>[reservation]),
        enableShimmer:
            widget.enableShimmer &&
            (reservation.id?.startsWith('dummy_') ?? false),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
