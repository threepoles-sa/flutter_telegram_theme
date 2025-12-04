import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/reservation_x.dart';

/// Generic timeline widget for displaying reservations in a day timeline view
class ReservationTimelineWidget extends StatelessWidget {
  final List<DateTime> dates;
  final List<Reservation> allReservations;
  final Function(DateTime date, List<Reservation> dayReservations) onDayTap;
  final double hourHeight;
  final double timeColumnWidth;

  const ReservationTimelineWidget({
    required this.dates,
    required this.allReservations,
    required this.onDayTap,
    this.hourHeight = 60.0,
    this.timeColumnWidth = 60.0,
    super.key,
  });

  /// Get reservations for a specific day
  List<Reservation> _getReservationsForDay(DateTime day) =>
      allReservations.where((Reservation reservation) {
        final DateTime date = reservation.startTime;
        return date.year == day.year &&
            date.month == day.month &&
            date.day == day.day;
      }).toList();

  /// Check if date is today
  bool _isToday(DateTime date) {
    final DateTime today = DateTime.now();
    return today.year == date.year &&
        today.month == date.month &&
        today.day == date.day;
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const int startHour = 0; // 12:00 AM
    const int totalHours = 24;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Time labels column
          SizedBox(
            width: timeColumnWidth,
            child: Column(
              children: List.generate(totalHours, (int index) {
                final int hour = startHour + index;
                return SizedBox(
                  height: hourHeight,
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
                        DateFormat(
                          'HH:mm',
                        ).format(DateTime(2024, 1, 1, hour, 0)),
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
          // Days columns with timeline
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: dates.map((DateTime date) {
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
                    hourHeight,
                    startHour,
                    totalHours,
                  ),
                );
              }).toList(),
            ),
          ),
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
    onTap: reservations.isEmpty ? null : () => onDayTap(date, reservations),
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
              ...reservations.map(
                (Reservation reservation) => _buildReservationBlock(
                  context,
                  date,
                  reservation,
                  textTheme,
                  hourHeight,
                  startHour,
                ),
              ),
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
    int startHour,
  ) {
    final DateTime startTime = reservation.startTime;
    final DateTime endTime = reservation.finishTime;

    // Calculate duration in minutes for display
    final int durationMinutes = endTime.difference(startTime).inMinutes;
    final bool isShortDuration = durationMinutes < 30;

    // Calculate position (in minutes relative to startHour)
    final double startMinutes =
        (startTime.hour - startHour) * 60 + startTime.minute.toDouble();
    final double endMinutes =
        (endTime.hour - startHour) * 60 + endTime.minute.toDouble();
    final double top = (startMinutes / 60) * hourHeight;

    // Compute raw height and enforce a sensible minimum depending on content
    final double rawHeight = ((endMinutes - startMinutes) / 60) * hourHeight;
    final double minHeight = isShortDuration ? 40.0 : (hourHeight * 1.0);
    final double height = rawHeight.clamp(minHeight, double.infinity);

    // Skip if outside visible range
    if (startTime.hour < startHour || startTime.hour > 23) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: top,
      left: 6,
      right: 6,
      child: GestureDetector(
        onTap: () => onDayTap(date, <Reservation>[reservation]),
        child: Container(
          height: height.clamp(40.0, double.infinity),
          margin: const EdgeInsets.only(bottom: 3),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                reservation.badgeColor.withOpacity(0.25),
                reservation.badgeColor.withOpacity(0.15),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: reservation.badgeColor, width: 2.5),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: reservation.badgeColor.withOpacity(0.35),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LayoutBuilder(
              builder: (BuildContext ctx, BoxConstraints constraints) =>
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            reservation.badgeColor.withOpacity(0.9),
                            reservation.badgeColor.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: reservation.badgeColor.withOpacity(0.3),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: <Widget>[
                          // Main content row
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              // Left indicator bar with subtle animation
                              Container(
                                width: 3,
                                height: double.infinity,
                                decoration: BoxDecoration(
                                  color: reservation.badgeColor.withOpacity(
                                    0.9,
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(6),
                                    bottomLeft: Radius.circular(6),
                                  ),
                                ),
                              ),

                              // Compact content area
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      // Simple dot indicator
                                      if (constraints.maxWidth > 40)
                                        Container(
                                          width: 6,
                                          height: 6,
                                          margin: const EdgeInsets.only(
                                            right: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: <BoxShadow>[
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.1,
                                                ),
                                                blurRadius: 1,
                                                offset: const Offset(0, 0.5),
                                              ),
                                            ],
                                          ),
                                        ),

                                      // Time (only show if enough space)
                                      if (constraints.maxWidth > 60)
                                        Flexible(
                                          child: Text(
                                            DateFormat(
                                              'HH:mm',
                                            ).format(startTime),
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 10,
                                                  letterSpacing: 0.2,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.fade,
                                            softWrap: false,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Hover effect overlay
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: Colors.transparent,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),

                          // // Optional: Duration indicator (if reservation has duration)
                          // if (reservation.duration != null)
                          //   Positioned(
                          //     right: 4,
                          //     top: 2,
                          //     child: Container(
                          //       width: 4,
                          //       height: 4,
                          //       decoration: BoxDecoration(
                          //         color: Colors.white.withOpacity(0.8),
                          //         shape: BoxShape.circle,
                          //       ),
                          //     ),
                          //   ),
                        ],
                      ),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
