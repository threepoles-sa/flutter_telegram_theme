import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';

class WebReservationFlag extends StatelessWidget {
  const WebReservationFlag({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: CustomTooltip(
      message: LocaleKeys.reservation_created_from_booking_site.tr(),
      icon: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120, minWidth: 30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: kPrimaryColor.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: kDarkGreenColor.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Column(
            spacing: 6,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const Icon(
                FontAwesomeIcons.link,
                size: 14,
                color: kDarkGreenColor,
              ),
    
              Text(
                LocaleKeys.web_reservation.tr(),
                style: context.textTheme.bodySmall?.copyWith(
                  color: kDarkGreenColor,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
