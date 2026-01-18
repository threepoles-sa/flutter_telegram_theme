import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';

class HomeUpcomingAppointmentsSection extends StatelessWidget {
  final List<HomeAppointmentItem> items;

  const HomeUpcomingAppointmentsSection({required this.items, super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outline.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          HomeSectionHeader(
            title: LocaleKeys.home_upcoming_appointments.tr(),
            actionText: LocaleKeys.show_more.tr(),
            onAction: () {},
          ),
          const SizedBox(height: 12),
          ListView.separated(
            itemCount: items.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (_, __) => const Divider(height: 16),
            itemBuilder: (BuildContext context, int index) =>
                _AppointmentTile(item: items[index]),
          ),
        ],
      ),
    );
  }
}

class _AppointmentTile extends StatelessWidget {
  final HomeAppointmentItem item;

  const _AppointmentTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: <Widget>[
              Text(
                item.timeLabel,
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.primary,
                ),
              ),
              Text(
                item.dayKey.tr(),
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        CircleAvatar(
          radius: 18,
          backgroundColor: colors.outline.withOpacity(0.2),
          backgroundImage: item.avatarAsset != null
              ? AssetImage(item.avatarAsset!)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            item.name,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
