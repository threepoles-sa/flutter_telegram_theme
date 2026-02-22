import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:overflow_view/overflow_view.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/empty_state.dart';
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

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  void _navigateToAppointmentsList(BuildContext context) {
    // Navigate to Lists tab and scroll to setup section
    try {
      TabsRouter? tabsRouter = GetIt.I.getSafe<TabsRouter>();
      if (tabsRouter == null) {
        try {
          tabsRouter = AutoTabsRouter.of(context);
        } catch (_) {
          tabsRouter = null;
        }
      }
      if (tabsRouter != null) {
        tabsRouter.setActiveIndex(1);
      } else {
        logger.e(
          'TabsRouter not found in GetIt/context when navigating to appointments list',
        );
      }
    } catch (e) {
      logger.e('Error navigating to appointments list', error: e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;
    final bool hasAppointments = items.isNotEmpty;

    // Use dummy data when loading
    final List<Reservation> displayItems = isLoading && hasAppointments
        ? DummyData.reservations
        : items;
    final List<Reservation> sortedItems = List<Reservation>.from(displayItems)
      ..sort(
        (Reservation a, Reservation b) => a.startTime.compareTo(b.startTime),
      );

    return BlocSelector<UserSettingsCubit, UserSettingsState, UserPreferences>(
      selector: (UserSettingsState state) => state.userPreferences,
      builder: (BuildContext context, UserPreferences preferences) =>
          Skeletonizer(
            enabled: isLoading && !hasAppointments,
            child: Column(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                HomeSectionHeader(
                  title: LocaleKeys.home_upcoming_appointments.tr(),
                  actionText: hasAppointments
                      ? LocaleKeys.show_more.tr()
                      : null,
                  onAction: () => _navigateToAppointmentsList(context),
                ),

                hasAppointments
                    ? ListView.separated(
                        itemCount: sortedItems.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        separatorBuilder: (BuildContext _, int index) {
                          // Compute header for the next item (index + 1)
                          final DateTime today = _dateOnly(DateTime.now());
                          final DateTime tomorrow = today.add(
                            const Duration(days: 1),
                          );
                          final Reservation next = sortedItems[index + 1];
                          final DateTime nextDay = _dateOnly(next.startTime);
                          final DateTime currentDay = _dateOnly(
                            sortedItems[index].startTime,
                          );
                          final bool nextIsTomorrow = nextDay == tomorrow;
                          final bool showDayHeaderForNext =
                              nextIsTomorrow && (currentDay != nextDay);

                          return showDayHeaderForNext
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                  ),
                                  child: Row(
                                    spacing: 8,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      SvgPicture.asset(
                                        AppStrings.carbonHazeNightIcon,
                                        width: 20,
                                        height: 20,
                                        colorFilter: ColorFilter.mode(
                                          colors.onSurface,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          LocaleKeys.after_midnight.tr(),
                                          style: textTheme.titleSmall?.copyWith(
                                            color: colors.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : kGap20;
                        },
                        itemBuilder: (BuildContext context, int index) {
                          final Reservation reservation = sortedItems[index];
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
                            dayHeader: null,
                          );
                        },
                      )
                    : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            EmptyState(
                              title: LocaleKeys.no_appointments_today.tr(),
                            ),

                            // Show all
                            TextButton(
                              onPressed: () =>
                                  _navigateToAppointmentsList(context),
                              child: Text(LocaleKeys.show_all.tr()),
                            ),
                          ],
                        ),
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
  final String? dayHeader;

  const _AppointmentTile({
    required this.reservation,
    required this.timeFormat,
    this.specialist,
    this.dayHeader,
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
    const TextStyle servicesTextStyle = TextStyle(
      color: kDarkWhiteColor500,
      fontSize: 11,
      fontWeight: FontWeight.normal,
    );

    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (dayHeader != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 2),
            child: Text(
              dayHeader!,
              style: textTheme.titleSmall?.copyWith(
                color: colors.onSurface.withOpacity(0.75),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        InkWell(
          borderRadius: kDefaultRadius,
          onTap: reservation.id == null
              ? null
              : () => context.router.navigate(
                  ReservationDetailsRoute(
                    id: reservation.id ?? '',
                    reservation: reservation,
                    onReservationUpdated: (Reservation updated) {
                      // Refresh dashboard upcoming appointments so changes are reflected
                      context.read<HomeCubit>().loadUpcomingAppointments();
                    },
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
                                (
                                  BuildContext context,
                                  int remainingItemCount,
                                ) => Container(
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
                    final String fullTime = reservation.startTime
                        .formatDateToTime(timeFormat: timeFormat);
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
        ),
      ],
    );
  }
}
