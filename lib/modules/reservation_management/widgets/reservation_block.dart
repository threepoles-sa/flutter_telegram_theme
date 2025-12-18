import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/reservation_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';

class ReservationBlock extends StatelessWidget {
  final Reservation reservation;
  final List<User> specialists;
  final TextTheme textTheme;
  final String timeFormat;
  final VoidCallback? onTap;

  const ReservationBlock({
    required this.reservation,
    required this.specialists,
    required this.textTheme,
    required this.timeFormat,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final DateTime startTime = reservation.startTime;
    final DateTime endTime = reservation.finishTime;
    final Color statusColor = reservation.badgeColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: statusColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: statusColor.withOpacity(0.5), width: 2),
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
              reservation.status.name.tr(),
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${startTime.formatDateToTimeWithLatinDigits(timeFormat: timeFormat, languageCode: context.languageCode)} - ${endTime.formatDateToTimeWithLatinDigits(timeFormat: timeFormat, languageCode: context.languageCode)}',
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
}
