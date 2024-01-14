import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';

@RoutePage()
class ReservationManagementView extends StatelessWidget {
  const ReservationManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    logger.i('Building ReservationManagementView');
    return Scaffold(
      body: Container(
        margin: kScaffoldPadding,
        child: BlocProvider<ReservationManagementCubit>(
          create: (BuildContext context) => ReservationManagementCubit(
            ReservationRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              salonId: '',
              specialistId: '',
              isUserSpecialist: true,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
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
                      context.router.push(const NewReservationRoute());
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
          ),
        ),
      ),
    );
  }
}
