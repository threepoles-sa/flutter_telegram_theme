import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/locale_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';

@RoutePage()
class NewReservationView extends StatelessWidget {
  const NewReservationView({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.adding_reservation.tr()),
        automaticallyImplyLeading: true,
      ),
      body: BlocProvider<NewReservationCubit>(
        create: (BuildContext context) {
          final AppServices appServices = GetIt.I.get<AppServices>();

          return NewReservationCubit(
            ReservationRepository(
              salonId: appServices.salonId,
              specialistId: appServices.currentSpecialist?.id,
              isUserSpecialist: appServices.isUserSpecialist,
              apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
            ),
            ServicesRepository(
              salonId: appServices.salonId,
              apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
            ),
          );
        },
        child: BlocBuilder<NewReservationCubit, NewReservationState>(
          buildWhen:
              (NewReservationState previous, NewReservationState current) =>
                  previous.runtimeType != current.runtimeType,
          builder: (BuildContext context, NewReservationState state) {
            Future.delayed(Duration(seconds: 10)).then(
              (value) => context.read<NewReservationCubit>().insertSalonData(),
            );

            return state.isDone
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : ListView(
                    children: <Widget>[
                      // Reservation status is done or not
                      Center(
                        child: BlocBuilder<NewReservationCubit,
                            NewReservationState>(
                          buildWhen: (
                            NewReservationState previous,
                            NewReservationState current,
                          ) =>
                              previous.isDone != current.isDone,
                          builder: (
                            BuildContext context,
                            NewReservationState state,
                          ) =>
                              Container(
                            margin: const EdgeInsets.symmetric(vertical: 14),
                            decoration: const BoxDecoration(
                              borderRadius: kDefaultRadius,
                              color: kLighterGrayColor,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: <Widget>[
                                  // Is done
                                  GestureDetector(
                                    onTap: () => context
                                        .read<NewReservationCubit>()
                                        .changeReservationStatus(false),
                                    child: AnimatedContainer(
                                      duration: kThemeAnimationDuration,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      height: 30,
                                      decoration: BoxDecoration(
                                        borderRadius: kDefaultRadius,
                                        color: state.isDone
                                            ? kLighterGrayColor
                                            : Colors.white,
                                        boxShadow: state.isDone
                                            ? null
                                            : <BoxShadow>[
                                                const BoxShadow(
                                                  color: kLightGrayColor,
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2),
                                                ),
                                              ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          LocaleKeys.completed.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // New
                                  GestureDetector(
                                    onTap: () => context
                                        .read<NewReservationCubit>()
                                        .changeReservationStatus(true),
                                    child: AnimatedContainer(
                                      duration: kThemeAnimationDuration,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      height: 30,
                                      decoration: BoxDecoration(
                                        borderRadius: kDefaultRadius,
                                        color: state.isDone
                                            ? Colors.white
                                            : kLighterGrayColor,
                                        boxShadow: state.isDone
                                            ? <BoxShadow>[
                                                const BoxShadow(
                                                  color: kLightGrayColor,
                                                  blurRadius: 4,
                                                  offset: Offset(0, 2),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          LocaleKeys.new_word.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Time

                      // Specialist

                      // Services

                      // Client
                    ],
                  );
          },
        ),
      ),
    );
  }
}
