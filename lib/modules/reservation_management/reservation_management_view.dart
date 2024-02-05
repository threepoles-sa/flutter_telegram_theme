import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/reservation_card.dart';

@RoutePage()
class ReservationManagementView extends StatelessWidget {
  const ReservationManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    final AppServices appServices = GetIt.I<AppServices>();
    const EdgeInsetsGeometry filterBoxMargin =
        EdgeInsets.symmetric(horizontal: 4);
    final StackRouter appRouter = context.appRouter;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.the_reservations.tr(),
          ),
        ),
        body: BlocProvider<ReservationManagementCubit>(
          create: (BuildContext context) => ReservationManagementCubit(
            ReservationRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              salonId: appServices.salonId,
              userId: appServices.user?.id ?? BigInt.zero,
              isUserSpecialist: true,
            ),
          ),
          child: BlocBuilder<ReservationManagementCubit,
              ReservationManagementState>(
            buildWhen: (
              ReservationManagementState previous,
              ReservationManagementState current,
            ) =>
                previous.dailyReservations != current.dailyReservations,
            builder: (BuildContext context, ReservationManagementState state) {
              final Map<String, List<Reservation>> dailyReservations =
                  state.dailyReservations;

              return state.reservations.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          // Image
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Image.asset(
                              'assets/images/calender.png',
                              width: 130,
                            ),
                          ),

                          // Title
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Text(
                              LocaleKeys.the_reservations.tr(),
                              style: textTheme.headlineLarge
                                  ?.copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),

                          // Subtitle
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Text(
                              LocaleKeys.no_reservations_added_yet.tr(),
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge?.copyWith(
                                color: kGrayColor500,
                              ),
                            ),
                          ),

                          // Button to move to [NewReservationView]
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 20.0,
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                appRouter.push(NewReservationRoute());
                              },
                              child: Text(
                                LocaleKeys.adding_reservation.tr(),
                                style: textTheme.titleLarge?.copyWith(
                                  color: kWhiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: <Widget>[
                        // Filter
                        GestureDetector(
                            onTap: () {
                              context
                                  .read<ReservationManagementCubit>()
                                  .updateReservationGroup();
                            },
                            child: SizedBox(
                              height: 60,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14.0,
                                  vertical: 12.0,
                                ),
                                children: <Widget>[
                                  // Sort by
                                  FilterBox(
                                    title: LocaleKeys.sort.tr(),
                                    margin: filterBoxMargin,
                                  ),

                                  // Reservation status
                                  FilterBox(
                                    title: LocaleKeys.reservation_status.tr(),
                                    isEnabled: true,
                                    margin: filterBoxMargin,
                                  ),

                                  // Date
                                  FilterBox(
                                    title: LocaleKeys.date.tr(),
                                    margin: filterBoxMargin,
                                  ),

                                  // Specialist
                                  FilterBox(
                                    title: LocaleKeys.specialist.tr(),
                                    isEnabled: true,
                                    margin: filterBoxMargin,
                                  ),

                                  // Service/package
                                  FilterBox(
                                    title: LocaleKeys
                                        .services_and_packages_slash
                                        .tr(),
                                    isEnabled: true,
                                    margin: filterBoxMargin,
                                  ),
                                ],
                              ),
                            )),

                        // List of reservations
                        Expanded(
                          child: CustomScrollView(
                            slivers: <Widget>[
                              for (String dayIndex in dailyReservations.keys)
                                SliverPadding(
                                  padding: const EdgeInsets.all(14.0),
                                  sliver: SliverStickyHeader.builder(
                                    builder: (
                                      BuildContext context,
                                      SliverStickyHeaderState state,
                                    ) {
                                      final Reservation firstReservation =
                                          dailyReservations[dayIndex]!.first;
                                      return Container(
                                        width: size.width,
                                        color: kPrimaryColor100,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14.0,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            // Date
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                // Day name
                                                Text(
                                                  firstReservation.startTime
                                                      .getDayName(languageCode),
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),

                                                // Date
                                                RichText(
                                                  text: TextSpan(
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kGrayColor500,
                                                    ),
                                                    children: <InlineSpan>[
                                                      // Hijri date
                                                      TextSpan(
                                                        text:
                                                            '${firstReservation.startTime.getHijriDate(
                                                          languageCode,
                                                        )} ${LocaleKeys.hijri.tr()}',
                                                      ),

                                                      // Gregorian date
                                                      TextSpan(
                                                        text:
                                                            ' - ${firstReservation.startTime.formatDate()} ${LocaleKeys.gregorian.tr()}',
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),

                                            // Numbers of reservations in this day
                                            Text(
                                              '(${dailyReservations[dayIndex]!.length})',
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    sliver: SliverList(
                                      delegate: SliverChildBuilderDelegate(
                                        (BuildContext context, int i) =>
                                            Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8.0,
                                          ),
                                          child: ReservationCard(
                                            reservation:
                                                dailyReservations[dayIndex]![i],
                                            specialist: const User(
                                              name: 'ahmed',
                                            ),
                                            onPress: () => appRouter.push(
                                              ReservationDetailsRoute(
                                                reservation: dailyReservations[
                                                    dayIndex]![i],
                                                specialist: const User(
                                                  name: 'ahmed',
                                                ),
                                                createdBy: const User(
                                                  name: 'ahmed',
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        childCount:
                                            dailyReservations[dayIndex]!.length,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }
}
