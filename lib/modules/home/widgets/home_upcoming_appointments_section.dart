import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_service.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';

class HomeUpcomingAppointmentsSection extends StatelessWidget {
  final List<Reservation> items;
  final bool isLoading;

  const HomeUpcomingAppointmentsSection({
    required this.items,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Use dummy data when loading
    final List<Reservation> displayItems = isLoading && items.isEmpty
        ? DummyData.reservations
        : items;

    return BlocSelector<UserSettingsCubit, UserSettingsState, UserPreferences>(
      selector: (UserSettingsState state) => state.userPreferences,
      builder: (BuildContext context, UserPreferences preferences) =>
          Skeletonizer(
            enabled: isLoading && items.isEmpty,
            child: Column(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                HomeSectionHeader(
                  title: LocaleKeys.home_upcoming_appointments.tr(),
                  actionText: LocaleKeys.show_more.tr(),
                  onAction: () {
                    // Navigate to Lists tab and scroll to setup section
                    try {
                      final TabsRouter? tabsRouter = GetIt.I
                          .getSafe<TabsRouter>();
                      if (tabsRouter != null) {
                        tabsRouter.setActiveIndex(1);
                      }
                    } catch (e) {
                      logger.e(
                        'Error navigating to appointments list',
                        error: e,
                      );
                    }
                  },
                ),

                ListView.separated(
                  itemCount: displayItems.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (_, _) => const Divider(height: 20),
                  itemBuilder: (BuildContext context, int index) {
                    final Reservation reservation = displayItems[index];
                    final List<User> specialists = context
                        .read<HomeCubit>()
                        .state
                        .specialists;
                    User? specialist;
                    try {
                      specialist = specialists.firstWhere(
                        (User u) => u.id == reservation.specialistId,
                      );
                    } catch (_) {
                      specialist = null;
                    }

                    return _AppointmentTile(
                      reservation: reservation,
                      timeFormat: preferences.timeFormat,
                      specialist: specialist,
                    );
                  },
                ),
              ],
            ),
          ),
    );
  }
}

class _AppointmentTile extends StatelessWidget {
  final String timeFormat;
  final Reservation reservation;
  final User? specialist;

  const _AppointmentTile({
    required this.reservation,
    required this.timeFormat,
    this.specialist,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    final String displayName = specialist?.name ?? '';
    final String? avatarUrl =
        specialist?.imgUrl ?? reservation.client?.avatarUrl;
    final List<Service> services = reservation.services;
    final List<ServicesPackage> servicesPackages = reservation.servicesPackage;
    final List<AbstractService> allServices = <AbstractService>[
      ...services,
      ...servicesPackages,
    ];
    logger.i('Building appointment tile for ${allServices.length} services');
    const TextStyle servicesTextStyle = TextStyle(
      color: kDarkWhiteColor500,
      fontSize: 11,
      fontWeight: FontWeight.normal,
    );

    return InkWell(
      borderRadius: kDefaultRadius,
      onTap: reservation.id == null
          ? null
          : () => context.router.navigate(
              ReservationDetailsRoute(
                id: reservation.id ?? '',
                reservation: reservation,
              ),
            ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: colors.outline),
          borderRadius: kDefaultRadius,
        ),
        child: Row(
          spacing: 12,
          children: <Widget>[
            Avatar(size: 50, imageUrl: avatarUrl ?? '', name: displayName),
            Expanded(
              child: Column(
                spacing: 6,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(displayName, style: const TextStyle(fontSize: 17)),
                  if (allServices.isNotEmpty)
                    SizedBox(
                      height: 24,
                      child: OverflowView.flexible(
                        spacing: 8,
                        direction: Axis.horizontal,
                        children: allServices
                            .map(
                              (AbstractService service) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: kWhiteColor100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Center(
                                  child: Text(
                                    service.name,
                                    style: servicesTextStyle,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        builder:
                            (BuildContext context, int remainingItemCount) =>
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50),
                                    border: Border.all(
                                      color: kWhiteColor100,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    '+$remainingItemCount',
                                    style: servicesTextStyle,
                                  ),
                                ),
                      ),
                    ),
                ],
              ),
            ),

            // Time
            Builder(
              builder: (BuildContext _) {
                final TextStyle? textStyle = textTheme.bodyMedium?.copyWith(
                  fontSize: 17,
                  color: colors.onSecondary,
                );
                final String fullTime = reservation.startTime.formatDateToTime(
                  timeFormat: timeFormat,
                );
                final List<String> parts = fullTime.split(RegExp(r'\s+'));
                final String period = parts.length > 1 ? parts.last : '';
                final String timeOnly = parts.length > 1
                    ? parts.sublist(0, parts.length - 1).join(' ')
                    : fullTime;

                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: period.isNotEmpty ? 8 : 14,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: kDefaultRadius,
                  ),
                  child: Column(
                    children: <Widget>[
                      Text(timeOnly, style: textStyle),
                      if (period.isNotEmpty) Text(period, style: textStyle),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
