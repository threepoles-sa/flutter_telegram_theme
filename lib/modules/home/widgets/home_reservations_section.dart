import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/routes/app_router.dart';

class HomeReservationsSection extends StatelessWidget {
  const HomeReservationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            spacing: 12,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Image
              SvgPicture.asset(AppStrings.calenderImage, width: 68),

              // Title and Subtitle
              Column(
                spacing: 6,
                children: <Widget>[
                  HomeSectionHeader(title: LocaleKeys.reservations.tr()),
                  Text(
                    LocaleKeys.home_add_reservation_now.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      color: colors.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),

              // Spacer
              const Gap(68),
            ],
          ),

          Row(
            spacing: 12,
            children: <Widget>[
              Expanded(
                child: _ActionButton(
                  label: LocaleKeys.home_quick_booking.tr(),
                  onPressed: () =>
                      context.appRouter.navigate(NewReservationRoute()),
                ),
              ),

              Expanded(
                child: _ActionButton(
                  label: LocaleKeys.add_reservation.tr(),
                  isPrimary: false,
                  onPressed: () =>
                      context.appRouter.navigate(NewReservationRoute()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 0,
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
