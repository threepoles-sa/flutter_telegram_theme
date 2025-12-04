import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';

/// A timeline view widget for displaying reservations in a day schedule.
/// Shows hourly time slots on the left and reservation blocks positioned by time.
class ReservationTimelineView extends StatelessWidget {
  final DateTime date;
  final List<Reservation> reservations;
  final List<User> specialists;
  final String timeFormat;
  final Function(Reservation)? onReservationTap;
  final int startHour;
  final int endHour;

  const ReservationTimelineView({
    required this.date,
    required this.reservations,
    required this.specialists,
    required this.timeFormat,
    this.onReservationTap,
    this.startHour = 6,
    this.endHour = 23,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final int totalHours = endHour - startHour + 1;
    final double hourHeight = 80.0;

    // Group reservations by specialist
    final Map<String, List<Reservation>> groupedReservations = <String, List<Reservation>>{};
    for (final Reservation reservation in reservations) {
      final String specialistId = reservation.specialistId ?? 'unknown';
      groupedReservations.putIfAbsent(specialistId, () => <Reservation>[]).add(reservation);
    }

    // Get unique specialists who have reservations
    final List<User> activeSpecialists = specialists
        .where((User specialist) => groupedReservations.containsKey(specialist.id))
        .toList();

    // If no specialists, show a single column for all reservations
    final int columnCount = activeSpecialists.isEmpty
        ? 1
        : activeSpecialists.length;
    final double columnWidth = 200.0;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: 80 + (columnWidth * columnCount) + 16,
        child: Column(
          children: <Widget>[
            // Header with specialist names
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: kWhiteColor,
                border: Border(
                  bottom: BorderSide(
                    color: kGrayColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: <Widget>[
                  // Time column header
                  SizedBox(
                    width: 80,
                    child: Center(
                      child: Text(
                        'Time',
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  // Specialist columns headers
                  ...List.generate(columnCount, (int index) {
                    if (activeSpecialists.isEmpty) {
                      return SizedBox(
                        width: columnWidth,
                        child: Center(
                          child: Text(
                            'Reservations',
                            style: textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    final User specialist = activeSpecialists[index];
                    return SizedBox(
                      width: columnWidth,
                      child: Center(
                        child: Text(
                          specialist.name,
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            // Timeline body
            Expanded(
              child: SingleChildScrollView(
                child: SizedBox(
                  height: totalHours * hourHeight,
                  child: Stack(
                    children: <Widget>[
                      // Time slots and grid
                      Row(
                        children: <Widget>[
                          // Time column
                          SizedBox(
                            width: 80,
                            child: Column(
                              children: List.generate(totalHours, (int index) {
                                final int hour = startHour + index;
                                final DateTime time = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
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
                                  child: Center(
                                    child: Text(
                                      DateFormat(timeFormat).format(time),
                                      style: textTheme.bodySmall?.copyWith(
                                        color: kGrayColor500,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          // Specialist columns with grid
                          ...List.generate(columnCount, (int columnIndex) {
                            return SizedBox(
                              width: columnWidth,
                              child: Column(
                                children: List.generate(totalHours, (int index) {
                                  return Container(
                                    height: hourHeight,
                                    decoration: BoxDecoration(
                                      border: Border(
                                        left: BorderSide(
                                          color: kGrayColor.withOpacity(0.2),
                                          width: 1,
                                        ),
                                        bottom: BorderSide(
                                          color: kGrayColor.withOpacity(0.2),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            );
                          }),
                        ],
                      ),
                      // Reservation blocks
                      Positioned.fill(
                        left: 80,
                        child: Row(
                          children: List.generate(columnCount, (int columnIndex) {
                            final String? specialistId = activeSpecialists.isEmpty
                                ? null
                                : activeSpecialists[columnIndex].id;
                            final List<Reservation> columnReservations = specialistId != null
                                ? (groupedReservations[specialistId] ?? <Reservation>[])
                                : reservations;

                            return SizedBox(
                              width: columnWidth,
                              child: Stack(
                                children: columnReservations.map((Reservation reservation) {
                                  final DateTime startTime = reservation.startTime;
                                  final DateTime endTime = reservation.finishTime;

                                  // Calculate position and height
                                  final int startMinutes =
                                      (startTime.hour - startHour) * 60 +
                                      startTime.minute;
                                  final int endMinutes =
                                      (endTime.hour - startHour) * 60 +
                                      endTime.minute;
                                  final int durationMinutes =
                                      endMinutes - startMinutes;

                                  if (startMinutes < 0 ||
                                      endMinutes > (totalHours * 60)) {
                                    return const SizedBox.shrink();
                                  }

                                  final double top = (startMinutes / 60) * hourHeight;
                                  final double height =
                                      (durationMinutes / 60) * hourHeight;

                                  return Positioned(
                                    top: top,
                                    left: 4,
                                    right: 4,
                                    height: height,
                                    child: _ReservationBlock(
                                      reservation: reservation,
                                      specialists: specialists,
                                      textTheme: textTheme,
                                      timeFormat: timeFormat,
                                      onTap: () =>
                                          onReservationTap?.call(reservation),
                                    ),
                                  );
                                }).toList(),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReservationBlock extends StatelessWidget {
  final Reservation reservation;
  final List<User> specialists;
  final TextTheme textTheme;
  final String timeFormat;
  final VoidCallback? onTap;

  const _ReservationBlock({
    required this.reservation,
    required this.specialists,
    required this.textTheme,
    required this.timeFormat,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String clientName = reservation.client?.name ?? 'Unknown';
    final DateTime startTime = reservation.startTime;
    final DateTime endTime = reservation.finishTime;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _getStatusColor(reservation.status),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _getStatusColor(reservation.status).withOpacity(0.5),
            width: 2,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              clientName,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${DateFormat(timeFormat).format(startTime)} - ${DateFormat(timeFormat).format(endTime)}',
              style: textTheme.labelSmall?.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (reservation.services.isNotEmpty) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                reservation.services.first.name,
                style: textTheme.labelSmall?.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(ElementStatus status) {
    switch (status.name) {
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'confirmed':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      default:
        return kPrimaryColor;
    }
  }
}
