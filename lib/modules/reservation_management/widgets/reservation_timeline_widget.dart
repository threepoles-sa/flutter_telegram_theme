import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:sharik_app_core/data/models/reservation.dart';

/// Generic timeline widget for displaying reservations in a day timeline view
class ReservationTimelineWidget extends StatefulWidget {
  final List<DateTime> dates;
  final List<Reservation> allReservations;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;
  final Function(bool isExpanded)? onExpandChanged;
  final bool isExpanded;
  final double hourHeight;
  final double timeColumnWidth;

  const ReservationTimelineWidget({
    required this.dates,
    required this.allReservations,
    required this.onDayTap,
    this.onExpandChanged,
    this.isExpanded = false,
    this.hourHeight = 60.0,
    this.timeColumnWidth = 60.0,
    super.key,
  });

  @override
  State<ReservationTimelineWidget> createState() =>
      _ReservationTimelineWidgetState();
}

class _ReservationTimelineWidgetState extends State<ReservationTimelineWidget>
    with SingleTickerProviderStateMixin {
  DateTime _currentTime = DateTimeUtils.getCurrentTimeInSalonTimezone();
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _firstReservationKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );
    // Set initial animation value based on isExpanded
    if (_isExpanded) {
      _animationController.value = 1.0;
    }
    // Update current time every minute
    Future.delayed(const Duration(minutes: 1), _updateTime);
  }

  @override
  void didUpdateWidget(ReservationTimelineWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync expand state when parent changes it
    if (oldWidget.isExpanded != widget.isExpanded) {
      _isExpanded = widget.isExpanded;
      if (_isExpanded) {
        // Start the expand animation and after it completes
        // schedule the scroll to the first reservation. Use a
        // post-frame callback to ensure-layout is finished.
        _animationController.forward().whenComplete(() {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToFirstReservation();
          });
        });
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _updateTime() {
    if (mounted) {
      setState(() {
        _currentTime = DateTimeUtils.getCurrentTimeInSalonTimezone();
      });
      Future.delayed(const Duration(minutes: 1), _updateTime);
    }
  }

  void _scrollToFirstReservation() {
    if (!mounted || widget.allReservations.isEmpty) return;

    // If the scroll controller is not attached yet, wait for the next frame
    // and try again. This prevents exceptions when calling animateTo before
    // the scrollable is laid out.
    if (!_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToFirstReservation();
      });
      return;
    }

    // Use the GlobalKey to find the first reservation widget
    final RenderBox? renderBox =
        _firstReservationKey.currentContext?.findRenderObject() as RenderBox?;

    if (renderBox == null) {
      // If the key isn't attached yet, try again next frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToFirstReservation();
      });
      return;
    }

    // Get the position of the first reservation relative to the scroll view
    final RenderBox scrollBox =
        _scrollController.position.context.notificationContext!
                .findRenderObject()
            as RenderBox;
    final Offset position = renderBox.localToGlobal(
      Offset.zero,
      ancestor: scrollBox,
    );

    // Calculate target scroll position (subtract some offset for context)
    final double targetPosition = (_scrollController.offset + position.dy - 100)
        .clamp(0.0, _scrollController.position.maxScrollExtent);

    _scrollController.animateTo(
      targetPosition,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  /// Get reservations for a specific day
  List<Reservation> _getReservationsForDay(DateTime day) =>
      widget.allReservations.where((Reservation reservation) {
        final DateTime date = reservation.startTime;
        return date.year == day.year &&
            date.month == day.month &&
            date.day == day.day;
      }).toList();

  /// Check if date is today
  bool _isToday(DateTime date) {
    final DateTime today = DateTimeUtils.getCurrentTimeInSalonTimezone();
    return today.year == date.year &&
        today.month == date.month &&
        today.day == date.day;
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const int startHour = 0; // 12:00 AM
    const int totalHours = 24;
    final double expandedHeight = widget.hourHeight * totalHours;

    // Get screen height for collapsed mode - use a reasonable default
    final double screenHeight = MediaQuery.of(context).size.height;
    // Collapsed height should be about 60% of screen height
    final double collapsedHeight = (screenHeight * 0.6).clamp(
      300.0,
      expandedHeight * 0.6,
    );

    return AnimatedBuilder(
      animation: _expandAnimation,
      builder: (BuildContext context, Widget? child) {
        final double timelineHeight =
            collapsedHeight +
            (expandedHeight - collapsedHeight) * _expandAnimation.value;
        final double effectiveHourHeight = timelineHeight / totalHours;

        return SizedBox(
          height: timelineHeight + 24, // Add padding
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                height: timelineHeight,
                child: Stack(
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Time labels column
                        SizedBox(
                          width: widget.timeColumnWidth,
                          child: SingleChildScrollView(
                            physics: const NeverScrollableScrollPhysics(),
                            child: Column(
                              children: List.generate(totalHours, (int index) {
                                final int hour = startHour + index;
                                return SizedBox(
                                  height: effectiveHourHeight,
                                  child: Align(
                                    alignment: Alignment.topCenter,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: kPrimaryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        DateTime(
                                          2024,
                                          1,
                                          1,
                                          hour,
                                          0,
                                        ).formatDateToTimeWithLatinDigits(
                                          timeFormat: 'HH:mm',
                                          languageCode: context.languageCode,
                                        ),
                                        style: textTheme.bodySmall?.copyWith(
                                          color: kPrimaryColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                        // Days columns with timeline
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: widget.dates.map((DateTime date) {
                              final List<Reservation> dayReservations =
                                  _getReservationsForDay(date);
                              final bool isToday = _isToday(date);

                              return Expanded(
                                child: _buildDayTimeline(
                                  context,
                                  date,
                                  dayReservations,
                                  isToday,
                                  textTheme,
                                  effectiveHourHeight,
                                  startHour,
                                  totalHours,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),

                    // Current time indicator line
                    _buildCurrentTimeIndicator(effectiveHourHeight, startHour),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build current time indicator
  Widget _buildCurrentTimeIndicator(double hourHeight, int startHour) {
    final int currentHour = _currentTime.hour;
    final int currentMinute = _currentTime.minute;

    // Only show if current time is within visible hours
    if (currentHour < startHour || currentHour >= 24) {
      return const SizedBox.shrink();
    }

    final double minutesFromStart =
        ((currentHour - startHour) * 60 + currentMinute).toDouble();
    final double topPosition = (minutesFromStart / 60) * hourHeight;
    final String timeLabel = _currentTime.formatDateToTimeWithLatinDigits(
      timeFormat: 'HH:mm',
      languageCode: context.languageCode,
    );

    return Positioned(
      top: topPosition,
      left: 8,
      right: 8,
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              timeLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(child: Container(height: 2, color: Colors.red)),
        ],
      ),
    );
  }

  /// Build individual day timeline column
  Widget _buildDayTimeline(
    BuildContext context,
    DateTime date,
    List<Reservation> reservations,
    bool isToday,
    TextTheme textTheme,
    double hourHeight,
    int startHour,
    int totalHours,
  ) => GestureDetector(
    onTap: reservations.isEmpty
        ? null
        : () => widget.onDayTap(date, reservations),
    child: Material(
      type: MaterialType.transparency,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: isToday ? kPrimaryColor.withOpacity(0.03) : kWhiteColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isToday ? kPrimaryColor : kLighterGrayColor,
            width: isToday ? 2 : 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: kBlackColor.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SizedBox(
          height: hourHeight * totalHours,
          child: Stack(
            children: <Widget>[
              // Hour grid lines
              ...List.generate(
                totalHours,
                (int index) => Positioned(
                  top: hourHeight * index,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 1,
                    color: kLighterGrayColor.withOpacity(0.3),
                  ),
                ),
              ),
              // Reservation blocks
              ...reservations.asMap().entries.map((
                MapEntry<int, Reservation> entry,
              ) {
                final bool isFirstInDay = entry.key == 0;
                // Check if this is the very first reservation across all days
                final bool isFirstReservation =
                    isFirstInDay &&
                    date == widget.dates.first &&
                    reservations.isNotEmpty &&
                    reservations.first ==
                        widget.allReservations.reduce(
                          (Reservation a, Reservation b) =>
                              a.startTime.isBefore(b.startTime) ? a : b,
                        );

                return _buildReservationBlock(
                  context,
                  date,
                  entry.value,
                  textTheme,
                  hourHeight,
                  startHour,
                  key: isFirstReservation ? _firstReservationKey : null,
                );
              }),
            ],
          ),
        ),
      ),
    ),
  );

  /// Build individual reservation block
  Widget _buildReservationBlock(
    BuildContext context,
    DateTime date,
    Reservation reservation,
    TextTheme textTheme,
    double hourHeight,
    int startHour, {
    Key? key,
  }) {
    final DateTime startTime = reservation.startTime;
    final DateTime endTime = reservation.finishTime;

    final DateTime currentSalonTime =
        DateTimeUtils.getCurrentTimeInSalonTimezone();

    // Calculate duration in minutes for display
    final int durationMinutes = endTime.difference(startTime).inMinutes;
    final bool isCompactMode = hourHeight < 40; // Collapsed mode detection

    // Calculate position (in minutes relative to startHour)
    final double startMinutes =
        (startTime.hour - startHour) * 60 + startTime.minute.toDouble();
    final double endMinutes =
        (endTime.hour - startHour) * 60 + endTime.minute.toDouble();
    final double top = (startMinutes / 60) * hourHeight;

    // Compute raw height and enforce a sensible minimum depending on content
    final double rawHeight = ((endMinutes - startMinutes) / 60) * hourHeight;
    // In compact mode, use smaller minimum height
    final double minHeight = isCompactMode
        ? 16.0
        : (durationMinutes < 30 ? 40.0 : hourHeight);
    final double height = rawHeight.clamp(minHeight, double.infinity);

    // Skip if outside visible range
    if (startTime.hour < startHour || startTime.hour > 23) {
      return const SizedBox.shrink();
    }

    return AnimatedPositioned(
      key: key,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
      top: top,
      left: isCompactMode ? 2 : 6,
      right: isCompactMode ? 2 : 6,
      child: GestureDetector(
        onTap: () => widget.onDayTap(date, <Reservation>[reservation]),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOutCubic,
          height: height.clamp(minHeight, double.infinity),
          margin: EdgeInsets.only(bottom: isCompactMode ? 1 : 3),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                reservation.badgeColor(referenceTime: currentSalonTime),
                reservation
                    .badgeColor(referenceTime: currentSalonTime)
                    .withOpacity(0.85),
              ],
            ),
            borderRadius: BorderRadius.circular(isCompactMode ? 4 : 8),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: isCompactMode ? 0.5 : 1.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: reservation
                    .badgeColor(referenceTime: currentSalonTime)
                    .withOpacity(0.4),
                blurRadius: isCompactMode ? 2 : 6,
                offset: Offset(0, isCompactMode ? 1 : 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(isCompactMode ? 4 : 6),
            child: isCompactMode
                ? _buildCompactReservationContent(reservation)
                : _buildExpandedReservationContent(
                    reservation,
                    textTheme,
                    startTime,
                    durationMinutes,
                  ),
          ),
        ),
      ),
    );
  }

  /// Compact reservation indicator for collapsed timeline
  Widget _buildCompactReservationContent(Reservation reservation) {
    final DateTime currentSalonTime =
        DateTimeUtils.getCurrentTimeInSalonTimezone();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            reservation.badgeColor(referenceTime: currentSalonTime),
            reservation
                .badgeColor(referenceTime: currentSalonTime)
                .withOpacity(0.9),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: <Widget>[
          // Left accent bar
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                bottomLeft: Radius.circular(4),
              ),
            ),
          ),
          // Dot indicator for very compact view
          Expanded(
            child: Center(
              child: Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Expanded reservation content with full details
  Widget _buildExpandedReservationContent(
    Reservation reservation,
    TextTheme textTheme,
    DateTime startTime,
    int durationMinutes,
  ) {
    final DateTime currentSalonTime =
        DateTimeUtils.getCurrentTimeInSalonTimezone();
    return LayoutBuilder(
      builder: (BuildContext ctx, BoxConstraints constraints) {
        final bool showDetails = constraints.maxHeight > 50;

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  reservation.badgeColor(referenceTime: currentSalonTime),
                  reservation
                      .badgeColor(referenceTime: currentSalonTime)
                      .withOpacity(0.85),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: <Widget>[
                // Left accent bar
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.4),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      bottomLeft: Radius.circular(6),
                    ),
                  ),
                ),
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Time row
                        Row(
                          children: <Widget>[
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                            Flexible(
                              child: Text(
                                startTime.formatDateToTimeWithLatinDigits(
                                  timeFormat: 'HH:mm',
                                  languageCode: context.languageCode,
                                ),
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        // Duration (if space allows)
                        if (showDetails) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            '${durationMinutes}min',
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 9,
                            ),
                            maxLines: 1,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
