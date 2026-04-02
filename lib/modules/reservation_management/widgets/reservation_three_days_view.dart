import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_block.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:salon_template/widgets/custom_rect_tween.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:timezone/timezone.dart' as tz;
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
  late ScrollController _verticalScrollController;

  late DateTime _today;
  static const int _centerDayIndex = 365;

  Timer? _scrollEndTimer;
  Timer? _uiUpdateDebouncer;
  Timer? _timeUpdateTimer;
  int _currentCenterDayIndex = _centerDayIndex;
  int _lastVisibleCenterDayIndex = _centerDayIndex;
  late DateTime _currentTime;
  late ValueNotifier<DateTime> _currentTimeNotifier;
  // Prevent mirrored scrolls from causing feedback loops
  bool _isSyncingScroll = false;

  // Enable to print debug info about which reservations are considered
  // Set to false in production
  static const bool _debugReservations = false;

  // Track previous visibility to limit rebuilds
  bool _wasTodayVisible = true;

  // Track if we're programmatically scrolling to avoid interference
  bool _isProgrammaticScroll = false;

  String get _userTimeFormat =>
      GetIt.I<UserSettingsCubit>().state.userPreferences.timeFormat;

  String? get _salonCountryCode => GetIt.I<AppServices>().salon?.countryCode;

  ITimezoneService get _timezoneService => GetIt.I<ITimezoneService>();

  tz.Location get _salonLocation =>
      _timezoneService.getLocationForCountry(_salonCountryCode);

  tz.TZDateTime _toSalonLocal(DateTime dateTime) =>
      _timezoneService.utcToLocalTime(dateTime, _salonCountryCode);

  tz.TZDateTime _salonDayStart(DateTime date) =>
      tz.TZDateTime(_salonLocation, date.year, date.month, date.day);

  @override
  void dispose() {
    _scrollEndTimer?.cancel();
    _uiUpdateDebouncer?.cancel();
    _timeUpdateTimer?.cancel();
    _currentTimeNotifier.dispose();
    _dayScrollController.removeListener(_onDayScroll);
    _dayScrollController.removeListener(_detectScrollStop);
    _dayScrollController.removeListener(_updateResetButtonVisibility);
    _dayScrollController.dispose();
    _headerScrollController.removeListener(_onHeaderScroll);
    _headerScrollController.removeListener(_detectScrollStop);
    _headerScrollController.removeListener(_updateResetButtonVisibility);
    _headerScrollController.dispose();
    _verticalScrollController.dispose();

    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    // Initialize today as salon time at the start of initState
    _today = DateTimeUtils.getCurrentTimeInSalonTimezone();
    _currentTime = DateTimeUtils.getCurrentTimeInSalonTimezone();
    _currentTimeNotifier = ValueNotifier<DateTime>(_currentTime);

    // Start from the provided initialPage when available. Otherwise, allow
    // PageStorage (horizontal scroll offset) to restore, and only fall back
    // to today on first entry.
    final int initialDayIndex = widget.initialPage ?? _centerDayIndex;
    _currentCenterDayIndex = initialDayIndex;
    _lastVisibleCenterDayIndex = initialDayIndex;

    _dayScrollController = ScrollController();
    _headerScrollController = ScrollController();
    _verticalScrollController = ScrollController();

    // Listen to day scroll changes to sync header
    _dayScrollController.addListener(_onDayScroll);
    // Listen to header scroll changes to sync day content
    _headerScrollController.addListener(_onHeaderScroll);

    // Detect scroll stop for auto-snap
    _dayScrollController.addListener(_detectScrollStop);
    _headerScrollController.addListener(_detectScrollStop);

    // Listen to day scroll to update reset button visibility
    _dayScrollController.addListener(_updateResetButtonVisibility);
    _headerScrollController.addListener(_updateResetButtonVisibility);

    // Update current time every minute
    // Use a periodic timer to reliably update the current time and allow
    // cancellation on dispose to avoid callbacks after disposal.
    _timeUpdateTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _updateTime(),
    );

    // Scroll to initial position after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Give time for layout to complete
      Future.delayed(const Duration(milliseconds: 50), () {
        if (!mounted || !_dayScrollController.hasClients) return;

        // Always snap to the desired initial day when (re)entering.
        // This avoids restoring an old day when switching away and back.
        _scrollToDay(initialDayIndex, animate: false);
      });
    });
  }

  @override
  void didUpdateWidget(ReservationThreeDaysView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Invalidate caches when relevant properties change
    bool needsRebuild = false;

    if (oldWidget.isExpanded != widget.isExpanded) {
      // Recompute time slots when expansion mode changes
      needsRebuild = true;
    }

    if (oldWidget.reservations != widget.reservations) {
      // Reservations changed — rebuild dependent UI state
      needsRebuild = true;
    }

    // If the parent wants to restore a specific day index, respect it.
    if (widget.initialPage != null &&
        widget.initialPage != oldWidget.initialPage) {
      _currentCenterDayIndex = widget.initialPage!;
      _lastVisibleCenterDayIndex = widget.initialPage!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _scrollToDay(widget.initialPage!, animate: false);
        }
      });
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
    _uiUpdateDebouncer = Timer(const Duration(milliseconds: 200), () {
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
    if (_isProgrammaticScroll || _isSyncingScroll) {
      return;
    }
    if (!_dayScrollController.hasClients ||
        !_headerScrollController.hasClients) {
      return;
    }

    // Mirror the day scroll offset to the header so the day labels stay aligned
    // Avoid feedback: mark syncing while we programmatically move the header
    _isSyncingScroll = true;
    try {
      _headerScrollController.jumpTo(_dayScrollController.offset);
    } finally {
      _isSyncingScroll = false;
    }
  }

  void _onHeaderScroll() {
    if (_isProgrammaticScroll || _isSyncingScroll) {
      return;
    }
    if (!_headerScrollController.hasClients ||
        !_dayScrollController.hasClients) {
      return;
    }

    // Mirror header gestures to the main day scroll
    _isSyncingScroll = true;
    try {
      _dayScrollController.jumpTo(_headerScrollController.offset);
    } finally {
      _isSyncingScroll = false;
    }
  }

  void _updateTime() {
    if (!mounted) return;

    _currentTime = DateTimeUtils.getCurrentTimeInSalonTimezone();
    _currentTimeNotifier.value = _currentTime;
  }

  void _detectScrollStop() {
    if (_isProgrammaticScroll) {
      return;
    }

    _scrollEndTimer?.cancel();
    _scrollEndTimer = Timer(const Duration(milliseconds: 200), () {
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
    final tz.TZDateTime base = tz.TZDateTime(
      _salonLocation,
      _today.year,
      _today.month,
      _today.day,
    );
    return base.add(Duration(days: daysDiff));
  }

  List<Reservation> _getReservationsForDay(DateTime day) {
    // Return reservations that intersect the provided day.
    if (widget.reservations.isEmpty) return <Reservation>[];

    final List<Reservation> result = <Reservation>[];
    for (final Reservation reservation in widget.reservations) {
      if (_reservationIntersectsDay(reservation, day)) {
        result.add(reservation);
      }
    }
    return result;
  }

  /// Get reservations for the currently visible 3-day window
  /// Filters out dummy reservations to prevent timeline resize during shimmer
  List<Reservation> _getVisibleThreeDayReservations() {
    // Return empty if no reservations to avoid expensive filtering
    if (widget.reservations.isEmpty) return <Reservation>[];
    // Calculate the 3 visible days (previous, current, next)
    final DateTime centerDay = _getDayForIndex(_currentCenterDayIndex);
    final DateTime previousDay = centerDay.subtract(const Duration(days: 1));
    final DateTime nextDay = centerDay.add(const Duration(days: 1));

    final List<Reservation> previousReservations = _getReservationsForDay(
      previousDay,
    );
    final List<Reservation> centerReservations = _getReservationsForDay(
      centerDay,
    );
    final List<Reservation> nextReservations = _getReservationsForDay(nextDay);

    final Set<Reservation> combined = <Reservation>{
      ...previousReservations,
      ...centerReservations,
      ...nextReservations,
    };

    // Filter out dummy reservations used for shimmer placeholders
    final List<Reservation> result = combined
        .where(
          (Reservation reservation) =>
              !(reservation.id?.startsWith('dummy_') ?? false),
        )
        .toList(growable: false);

    return result;
  }

  // Normalize reservation times to local and ensure end >= start by
  // treating an end that is before start as occurring on the next day.
  List<DateTime> _normalizeReservationTimes(Reservation reservation) {
    final DateTime startLocal = _toSalonLocal(reservation.startTime);
    DateTime endLocal = _toSalonLocal(reservation.finishTime);

    // If end is before start, treat it as crossing midnight.
    if (endLocal.isBefore(startLocal)) {
      endLocal = endLocal.add(const Duration(days: 1));
    }

    // If duration is unrealistically small, default to 30 minutes.
    if (endLocal.difference(startLocal).inMinutes < 10) {
      endLocal = startLocal.add(const Duration(minutes: 30));
    }

    return <DateTime>[startLocal, endLocal];
  }

  List<_TimeSlotRange> _getTimeSlotsForCurrentView() {
    const int startHour = 0;
    const int endHour = 23;

    if (widget.isExpanded) {
      final int totalHours = endHour - startHour + 1;
      return List<_TimeSlotRange>.generate(
        totalHours,
        (int index) => _TimeSlotRange(
          start: startHour + index,
          end: startHour + index,
          isEmpty: false,
        ),
      );
    }

    final List<Reservation> visibleReservations =
        _getVisibleThreeDayReservations();
    final List<_TimeSlotRange> slots = _computeMergedTimeSlots(
      visibleReservations,
      startHour,
      endHour,
    );

    return slots;
  }

  // Returns true if the reservation overlaps any moment of the given `day`.
  bool _reservationIntersectsDay(Reservation reservation, DateTime day) {
    final tz.TZDateTime dayStart = _salonDayStart(day);
    final tz.TZDateTime dayEnd = dayStart.add(const Duration(days: 1));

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
                    const double hourHeight = 60.0;
                    const double collapsedEmptySlotHeight = 50.0;

                    final List<_TimeSlotRange> timeSlots =
                        _getTimeSlotsForCurrentView();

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

                    const double extraBottomPadding = 20.0;
                    final double contentHeight =
                        (totalHeight > constraints.maxHeight
                            ? totalHeight
                            : constraints.maxHeight) +
                        extraBottomPadding +
                        widget.bottomPadding;

                    return AnimatedSize(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOutCubic,
                      // Use NestedScrollView's inner scroll controller when available
                      // so the outer SliverAppBar collapses/expands with timeline scroll.
                      child: Builder(
                        builder: (BuildContext context) {
                          final bool hasPrimaryController =
                              PrimaryScrollController.maybeOf(context) != null;

                          return SingleChildScrollView(
                            primary: hasPrimaryController,
                            controller: hasPrimaryController
                                ? null
                                : _verticalScrollController,
                            child: SizedBox(
                              height: contentHeight,
                              child: Row(
                                children: <Widget>[
                                  // Pinned time column
                                  RepaintBoundary(
                                    child: SizedBox(
                                      width: timeColumnWidth,
                                      child: _buildTimeColumn(
                                        timeSlots,
                                        contentHeight,
                                      ),
                                    ),
                                  ),

                                  // Scrollable days content
                                  Expanded(
                                    child: RepaintBoundary(
                                      child: _buildScrollableDays(
                                        dayWidth,
                                        startDayIndex,
                                        totalDays,
                                        contentHeight,
                                        timeSlots,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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
      color: context.appColors.surface,
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: context.appColors.shadow,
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
            physics: const ClampingScrollPhysics(),
            itemExtent: dayWidth,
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

    return slots;
  }

  Widget _buildTimeColumn(
    List<_TimeSlotRange> timeSlots,
    double effectiveHeight,
  ) {
    const double hourHeight = 60.0;
    const double collapsedEmptySlotHeight =
        50.0; // Reduced height for merged empty slots

    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        border: Border(
          right: BorderSide(color: context.appColors.outlineVariant, width: 1),
        ),
      ),
      child: SizedBox(
        height: effectiveHeight,
        child: Align(
          alignment: Alignment.topCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                      color: context.appColors.outlineVariant,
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
                            color: context.appColors.onSurfaceTertiary,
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
                            color: context.appColors.onSurfaceTertiary,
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
    List<_TimeSlotRange> timeSlots,
  ) {
    const int startHour = 0;
    const double hourHeight = 60.0;
    const double collapsedEmptySlotHeight = 50.0;

    final Map<int, double> hourToPosition = _buildHourToPositionMap(
      timeSlots,
      hourHeight,
      collapsedEmptySlotHeight,
    );

    // Calculate total hours span for positioning (regardless of merge state)
    final int totalHours = timeSlots.isEmpty
        ? 24
        : timeSlots.last.end - timeSlots.first.start + 1;

    // Return a horizontal ListView that contains full-height day columns
    return SizedBox(
      height: effectiveHeight,
      child: ListView.builder(
        controller: _dayScrollController,
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        itemExtent: dayWidth,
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
            hourToPosition,
            totalHours,
            collapsedEmptySlotHeight,
            startHour,
          );
        },
      ),
    );
  }

  Map<int, double> _buildHourToPositionMap(
    List<_TimeSlotRange> timeSlots,
    double hourHeight,
    double collapsedEmptySlotHeight,
  ) {
    if (widget.isExpanded || timeSlots.isEmpty) {
      // In expanded mode or when no merged slots, map each hour to its
      // straightforward position using full `hourHeight`.
      final Map<int, double> map = <int, double>{};
      for (int hour = 0; hour <= 23; hour++) {
        map[hour] = (hour) * hourHeight;
      }
      return map;
    }
    final Map<int, double> hourToPosition = <int, double>{};
    double currentPosition = 0.0;

    for (final _TimeSlotRange slot in timeSlots) {
      final double slotHeight =
          slot.isEmpty && !widget.isExpanded && slot.hourCount > 1
          ? collapsedEmptySlotHeight
          : slot.hourCount * hourHeight;
      final double perHourHeight = slotHeight / slot.hourCount;

      for (int hour = slot.start; hour <= slot.end; hour++) {
        hourToPosition[hour] =
            currentPosition + (hour - slot.start) * perHourHeight;
      }

      currentPosition += slotHeight;
    }

    return hourToPosition;
  }

  double _getPerHourHeightFor(
    int hour,
    List<_TimeSlotRange> timeSlots,
    double hourHeight,
    double collapsedEmptySlotHeight,
  ) {
    if (widget.isExpanded || timeSlots.isEmpty) {
      return hourHeight;
    }

    for (final _TimeSlotRange slot in timeSlots) {
      if (hour >= slot.start && hour <= slot.end) {
        final double slotHeight = slot.isEmpty && slot.hourCount > 1
            ? collapsedEmptySlotHeight
            : slot.hourCount * hourHeight;
        return slotHeight / slot.hourCount;
      }
    }

    return hourHeight;
  }

  Widget _buildDayColumn(
    DateTime date,
    List<Reservation> dayReservations,
    double dayWidth,
    List<_TimeSlotRange> timeSlots,
    double hourHeight,
    Map<int, double> hourToPosition,
    int totalHours,
    double collapsedEmptySlotHeight,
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
          // Grid background using time slots with animations
          GestureDetector(
            // Tap timeline to select a time slot (taps snap to slot START times)
            onTapUp: (TapUpDetails details) => _handleTimeSelectionFromTap(
              details.localPosition.dy,
              timeSlots,
              hourHeight,
              collapsedEmptySlotHeight,
              date,
            ),
            onSecondaryTapUp: kIsWeb
                ? (TapUpDetails details) => _handleTimeSelectionFromTap(
                    details.localPosition.dy,
                    timeSlots,
                    hourHeight,
                    collapsedEmptySlotHeight,
                    date,
                  )
                : null,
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
                        color: context.appColors.outlineVariant,
                        width: 1,
                      ),
                      right: BorderSide(
                        color: context.appColors.timelineGridDivider,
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
                date,
                group,
                startHour,
                totalHours,
                hourHeight,
                hourToPosition,
                collapsedEmptySlotHeight,
                timeSlots,
              );
            } else {
              // Single reservation - show normally
              return _buildReservationBlock(
                date,
                group.first,
                startHour,
                totalHours,
                hourHeight,
                hourToPosition,
                collapsedEmptySlotHeight,
                timeSlots,
              );
            }
          }),

          // Current time indicator (if today) - render last so it's on top
          if (isToday)
            ValueListenableBuilder<DateTime>(
              valueListenable: _currentTimeNotifier,
              builder: (BuildContext context, DateTime now, Widget? child) =>
                  _buildCurrentTimeIndicator(
                    startHour,
                    hourHeight,
                    hourToPosition,
                    collapsedEmptySlotHeight,
                    timeSlots,
                    now,
                  ),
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
    List<_TimeSlotRange> timeSlots,
    DateTime now,
  ) {
    const int endHour = 23;

    // Use the salon-local current time so the indicator always aligns with
    // the salon timeline (handles DST and location offsets reliably).
    final tz.TZDateTime salonNow = tz.TZDateTime.now(_salonLocation);

    // Only show indicator if current time is within visible hours
    if (salonNow.hour < startHour || salonNow.hour > endHour) {
      return const SizedBox.shrink();
    }

    // Calculate position based on hour mapping (for collapsed mode)
    final double topOffset;
    if (widget.isExpanded || hourToPosition.isEmpty) {
      // Expanded mode: include seconds/milliseconds for smoother position
      final double fractionalMinutes =
          salonNow.minute +
          salonNow.second / 60.0 +
          salonNow.millisecond / 60000.0;
      final double currentMinutes =
          (salonNow.hour - startHour) * 60 + fractionalMinutes;
      topOffset = (currentMinutes / 60.0) * hourHeight;
    } else {
      // Collapsed mode: use hour-to-position mapping with salon-local hour/minute
      final int currentHour = salonNow.hour;
      final double basePosition = hourToPosition[currentHour] ?? 0.0;
      final double perHourHeight = _getPerHourHeightFor(
        currentHour,
        timeSlots,
        hourHeight,
        collapsedEmptySlotHeight,
      );
      final double fractionalMinutes =
          salonNow.minute +
          salonNow.second / 60.0 +
          salonNow.millisecond / 60000.0;
      final double minuteOffset = (fractionalMinutes / 60.0) * perHourHeight;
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
            FaIcon(
              FontAwesomeIcons.clock,
              size: 12,
              color: context.appColors.timelineNowIndicator,
              fontWeight: FontWeight.bold,
            ),
            Expanded(
              child: Container(height: 2, color: context.appColors.timelineNowIndicator.withOpacity(0.7)),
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
    DateTime day,
    List<Reservation> reservations,
    int startHour,
    int totalHours,
    double hourHeight,
    Map<int, double> hourToPosition,
    double collapsedEmptySlotHeight,
    List<_TimeSlotRange> timeSlots,
  ) {
    // Find the earliest start and latest end time using normalized local times
    final List<DateTime> normalizedStarts = reservations
        .map((Reservation r) => _normalizeReservationTimes(r)[0])
        .toList();
    final List<DateTime> normalizedEnds = reservations
        .map((Reservation r) => _normalizeReservationTimes(r)[1])
        .toList();

    final DateTime rawEarliestStart = normalizedStarts.reduce(
      (DateTime a, DateTime b) => a.isBefore(b) ? a : b,
    );
    final DateTime rawLatestEnd = normalizedEnds.reduce(
      (DateTime a, DateTime b) => a.isAfter(b) ? a : b,
    );

    final tz.TZDateTime dayStart = _salonDayStart(day);
    final tz.TZDateTime dayEnd = dayStart.add(const Duration(days: 1));

    // Clamp the rendered block to this specific day so cross-midnight
    // reservations don't appear on the wrong day.
    final DateTime earliestStart = rawEarliestStart.isBefore(dayStart)
        ? dayStart
        : rawEarliestStart;
    final DateTime latestEnd = rawLatestEnd.isAfter(dayEnd)
        ? dayEnd
        : rawLatestEnd;

    if (!latestEnd.isAfter(earliestStart)) {
      return const SizedBox.shrink();
    }

    final int startMinutes =
        (earliestStart.hour - startHour) * 60 + earliestStart.minute;
    int endMinutes = (latestEnd.hour - startHour) * 60 + latestEnd.minute;
    if (_isSameDay(dayStart, earliestStart) && latestEnd == dayEnd) {
      endMinutes = totalHours * 60;
    }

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
    final double dayGridHeight = widget.isExpanded || timeSlots.isEmpty
        ? totalHours * hourHeight
        : timeSlots.fold<double>(
            0.0,
            (double sum, _TimeSlotRange slot) =>
                sum +
                (slot.isEmpty && slot.hourCount > 1
                    ? collapsedEmptySlotHeight
                    : slot.hourCount * hourHeight),
          );
    if (widget.isExpanded || hourToPosition.isEmpty) {
      // Expanded mode: use simple calculation
      top = ((startMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
      bottom = ((endMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
    } else {
      // Collapsed mode: use hour-to-position mapping
      final int startHourOfDay = earliestStart.hour;
      final int endHourOfDay = latestEnd == dayEnd ? 23 : latestEnd.hour;
      final double baseStartPosition = hourToPosition[startHourOfDay] ?? 0.0;
      final double baseEndPosition = hourToPosition[endHourOfDay] ?? 0.0;

      // Add minute offsets
      final double startPerHourHeight = _getPerHourHeightFor(
        startHourOfDay,
        timeSlots,
        hourHeight,
        collapsedEmptySlotHeight,
      );
      final double endPerHourHeight = _getPerHourHeightFor(
        endHourOfDay,
        timeSlots,
        hourHeight,
        collapsedEmptySlotHeight,
      );
      final double minuteOffset =
          (earliestStart.minute / 60.0) * startPerHourHeight;
      final double endMinuteOffset = latestEnd == dayEnd
          ? endPerHourHeight
          : (latestEnd.minute / 60.0) * endPerHourHeight;

      top = baseStartPosition + minuteOffset;
      bottom = latestEnd == dayEnd
          ? dayGridHeight
          : baseEndPosition + endMinuteOffset;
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
          widget.onDayTap(day, reservations);
        },
        child: Container(
          padding: EdgeInsets.all(height < 44 ? 2 : 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.appColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: context.appColors.timelineGroupBorder,
              width: 2,
            ),
          ),
          child: height < 44
              ? Center(
                  child: Text(
                    '${reservations.length}',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.appColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : Column(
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
                                color: r.badgeColor(
                                  referenceTime:
                                      DateTimeUtils.getCurrentTimeInSalonTimezone(),
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: context.appColors.surface,
                                  width: 1,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),

                    if (height > 80)
                      Text(
                        '${earliestStart.formatDateToTimeWithLatinDigits(timeFormat: _userTimeFormat, languageCode: context.languageCode)} - ${latestEnd.formatDateToTimeWithLatinDigits(timeFormat: _userTimeFormat, languageCode: context.languageCode)}',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.appColors.onSurfaceTertiary,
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
    DateTime day,
    Reservation reservation,
    int startHour,
    int totalHours,
    double hourHeight,
    Map<int, double> hourToPosition,
    double collapsedEmptySlotHeight,
    List<_TimeSlotRange> timeSlots,
  ) {
    final List<DateTime> norm = _normalizeReservationTimes(reservation);
    final DateTime rawStartTime = norm[0];
    final DateTime rawEndTime = norm[1];

    final tz.TZDateTime dayStart = _salonDayStart(day);
    final tz.TZDateTime dayEnd = dayStart.add(const Duration(days: 1));

    final DateTime startTime = rawStartTime.isBefore(dayStart)
        ? dayStart
        : rawStartTime;
    final DateTime endTime = rawEndTime.isAfter(dayEnd) ? dayEnd : rawEndTime;

    if (!endTime.isAfter(startTime)) {
      return const SizedBox.shrink();
    }

    final int startMinutes =
        (startTime.hour - startHour) * 60 + startTime.minute;
    int endMinutes = (endTime.hour - startHour) * 60 + endTime.minute;
    if (_isSameDay(dayStart, startTime) && endTime == dayEnd) {
      endMinutes = totalHours * 60;
    }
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
    final double dayGridHeight = widget.isExpanded || timeSlots.isEmpty
        ? totalHours * hourHeight
        : timeSlots.fold<double>(
            0.0,
            (double sum, _TimeSlotRange slot) =>
                sum +
                (slot.isEmpty && slot.hourCount > 1
                    ? collapsedEmptySlotHeight
                    : slot.hourCount * hourHeight),
          );
    if (widget.isExpanded || hourToPosition.isEmpty) {
      // Expanded mode: use simple calculation
      top = ((startMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
      bottom = ((endMinutes.clamp(0, totalHours * 60)) / 60) * hourHeight;
    } else {
      // Collapsed mode: use hour-to-position mapping
      final int startHourOfDay = startTime.hour;
      final int endHourOfDay = endTime == dayEnd ? 23 : endTime.hour;
      final double baseStartPosition = hourToPosition[startHourOfDay] ?? 0.0;
      final double baseEndPosition = hourToPosition[endHourOfDay] ?? 0.0;

      // Add minute offsets
      final double startPerHourHeight = _getPerHourHeightFor(
        startHourOfDay,
        timeSlots,
        hourHeight,
        collapsedEmptySlotHeight,
      );
      final double endPerHourHeight = _getPerHourHeightFor(
        endHourOfDay,
        timeSlots,
        hourHeight,
        collapsedEmptySlotHeight,
      );
      final double minuteOffset =
          (startTime.minute / 60.0) * startPerHourHeight;
      final double endMinuteOffset = endTime == dayEnd
          ? endPerHourHeight
          : (endTime.minute / 60.0) * endPerHourHeight;

      top = baseStartPosition + minuteOffset;
      bottom = endTime == dayEnd
          ? dayGridHeight
          : baseEndPosition + endMinuteOffset;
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
        onTap: () {
          // If the reservation has a valid id, navigate directly to details.
          final String? id = reservation.id;
          if (id != null && id.isNotEmpty) {
            final User specialist = widget.specialists.firstWhere(
              (User u) => u.id == reservation.specialistId,
              orElse: () => widget.specialists.isNotEmpty
                  ? widget.specialists.first
                  : kNullUser,
            );

            // Navigate using the router; provide an update callback like other callers.
            context.router.navigate(
              ReservationDetailsRoute(
                id: id,
                reservation: reservation,
                specialist: specialist.copyWith(),
                onReservationUpdated: (Reservation value) => context
                    .read<ReservationManagementCubit>()
                    .updateReservation(value),
              ),
            );
          } else {
            // Fallback: open the day detail view with this reservation selected
            widget.onDayTap(day, <Reservation>[reservation]);
          }
        },
        enableShimmer:
            widget.enableShimmer &&
            (reservation.id?.startsWith('dummy_') ?? false),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // Handle tap selection: snap to slot START time (hour: slot.start, minute: 0)
  // If the tapped slot has a reservation (isEmpty == false), select the START of the next cell.
  void _handleTimeSelectionFromTap(
    double localY,
    List<_TimeSlotRange> timeSlots,
    double hourHeight,
    double collapsedEmptySlotHeight,
    DateTime date,
  ) {
    if (widget.onTimeLongPress == null) return;

    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box == null) return;

    double accumulatedHeight = 0.0;

    for (int i = 0; i < timeSlots.length; i++) {
      final _TimeSlotRange slot = timeSlots[i];
      final double slotHeight =
          slot.isEmpty && !widget.isExpanded && slot.hourCount > 1
          ? collapsedEmptySlotHeight
          : slot.hourCount * hourHeight;

      if (localY >= accumulatedHeight &&
          localY < accumulatedHeight + slotHeight) {
        // If slot is occupied, pick the START hour of the next slot (or next hour)
        int chosenHour;
        if (!slot.isEmpty) {
          if (i + 1 < timeSlots.length) {
            chosenHour = timeSlots[i + 1].start;
          } else {
            chosenHour = slot.start + slot.hourCount;
          }
        } else {
          chosenHour = slot.start;
        }

        // Clamp to valid hour range
        if (chosenHour < 0) chosenHour = 0;
        if (chosenHour > 23) chosenHour = 23;

        final DateTime selectedDateTime = tz.TZDateTime(
          _salonLocation,
          date.year,
          date.month,
          date.day,
          chosenHour,
          0,
        );

        widget.onTimeLongPress!(selectedDateTime, true);
        break;
      }

      accumulatedHeight += slotHeight;
    }
  }
}
