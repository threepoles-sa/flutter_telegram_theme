import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/data/extensions/reservation_x.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';

class ReservationBlock extends StatelessWidget {
  final Reservation reservation;
  final List<User> specialists;
  final TextTheme textTheme;
  final String timeFormat;
  final VoidCallback? onTap;
  final bool enableShimmer;

  const ReservationBlock({
    required this.reservation,
    required this.specialists,
    required this.textTheme,
    required this.timeFormat,
    this.onTap,
    this.enableShimmer = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor = reservation.badgeColor(
      referenceTime: DateTimeUtils.getCurrentTimeInSalonTimezone(),
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // Heuristics for very small timeline blocks.
        final bool isTiny =
            constraints.maxHeight.isFinite && constraints.maxHeight < 44;
        final bool isVeryTiny =
            constraints.maxHeight.isFinite && constraints.maxHeight < 34;

        final EdgeInsets padding = EdgeInsets.all(isTiny ? 6 : 8);

        final TextStyle statusStyle =
            (textTheme.labelMedium ?? const TextStyle()).copyWith(
              fontWeight: FontWeight.bold,
              color: context.appColors.onPrimary,
              fontSize: isVeryTiny ? 10 : (isTiny ? 11 : null),
              height: 1.1,
            );

        final Widget content = Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enableShimmer ? null : onTap,
            borderRadius: BorderRadius.circular(8),
            child: Ink(
              padding: padding,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: statusColor.withOpacity(0.5),
                  width: 2,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: context.appColors.shadow,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                reservation.badgeString(
                  referenceTime: DateTimeUtils.getCurrentTimeInSalonTimezone(),
                ),
                style: statusStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        );

        return content;
      },
    );
  }
}
