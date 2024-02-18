import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/period.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/setup_salon_helper.dart';

part 'opening_hours_state.dart';

class OpeningHoursCubit extends Cubit<OpeningHoursState> {
  final SalonRepository _salonRepository;

  OpeningHoursCubit(
    this._salonRepository,
  ) : super(
          OpeningHoursState(
            weekDays: <WeekDay>[
              WeekDay(
                index: 0,
                name: 'sunday',
                periods: <Period>[
                  Period(
                    from: DateTime(2021, 1, 1, 8, 30),
                    to: DateTime(2021, 1, 1, 13, 30),
                  ),
                  Period(
                    from: DateTime(2021, 1, 1, 15, 30),
                    to: DateTime(2021, 1, 1, 20, 30),
                  ),
                ],
              ),
              WeekDay(
                index: 1,
                name: 'monday',
                periods: <Period>[
                  Period(
                    from: DateTime(2021, 1, 1, 8, 30),
                    to: DateTime(2021, 1, 1, 13, 30),
                  ),
                  Period(
                    from: DateTime(2021, 1, 1, 15, 30),
                    to: DateTime(2021, 1, 1, 20, 30),
                  ),
                ],
              ),
              WeekDay(
                index: 2,
                name: 'tuesday',
                periods: <Period>[
                  Period(
                    from: DateTime(2021, 1, 1, 8, 30),
                    to: DateTime(2021, 1, 1, 13, 30),
                  ),
                  Period(
                    from: DateTime(2021, 1, 1, 15, 30),
                    to: DateTime(2021, 1, 1, 20, 30),
                  ),
                ],
              ),
              WeekDay(
                index: 3,
                name: 'wednesday',
                periods: <Period>[
                  Period(
                    from: DateTime(2021, 1, 1, 8, 30),
                    to: DateTime(2021, 1, 1, 13, 30),
                  ),
                  Period(
                    from: DateTime(2021, 1, 1, 15, 30),
                    to: DateTime(2021, 1, 1, 20, 30),
                  ),
                ],
              ),
              WeekDay(
                index: 4,
                name: 'thursday',
                periods: <Period>[
                  Period(
                    from: DateTime(2021, 1, 1, 8, 30),
                    to: DateTime(2021, 1, 1, 13, 30),
                  ),
                  Period(
                    from: DateTime(2021, 1, 1, 15, 30),
                    to: DateTime(2021, 1, 1, 20, 30),
                  ),
                ],
              ),
              WeekDay(
                index: 5,
                name: 'friday',
                periods: <Period>[
                  Period(
                    from: DateTime(2021, 1, 1, 8, 30),
                    to: DateTime(2021, 1, 1, 13, 30),
                  ),
                  Period(
                    from: DateTime(2021, 1, 1, 15, 30),
                    to: DateTime(2021, 1, 1, 20, 30),
                  ),
                ],
              ),
              WeekDay(
                index: 6,
                name: 'saturday',
                periods: <Period>[
                  Period(
                    from: DateTime(2021, 1, 1, 8, 30),
                    to: DateTime(2021, 1, 1, 13, 30),
                  ),
                  Period(
                    from: DateTime(2021, 1, 1, 15, 30),
                    to: DateTime(2021, 1, 1, 20, 30),
                  ),
                ],
              ),
            ],
          ),
        );

  void addPeriod(int index, Period period) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final List<Period> periods = weekDays[index].periods.toList();
    periods.add(period);

    weekDays[index] = weekDays[index].copyWith(periods: periods);

    emit(state.copyWith(weekDays: weekDays));
  }

  void removePeriod({
    required int weekDayIndex,
    required int periodIndex,
  }) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final List<Period> periods = weekDays[weekDayIndex].periods.toList();
    periods.removeAt(periodIndex);

    weekDays[weekDayIndex] = weekDays[weekDayIndex].copyWith(periods: periods);

    emit(state.copyWith(weekDays: weekDays));
  }

  void changeStatus(int index, bool status) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = state.weekDays[index].copyWith(isOpen: status);
    weekDays[index] = weekDay;

    emit(state.copyWith(weekDays: weekDays));
  }

  void changePeriod({
    required int weekDayIndex,
    required int periodIndex,
    required Period period,
  }) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = weekDays[weekDayIndex];
    weekDay.periods[periodIndex] = period;
    weekDays[weekDayIndex] = weekDay;

    emit(state.copyWith(weekDays: weekDays));
  }

  void setTime({
    required int weekDayIndex,
    required int periodIndex,
    required DateTime time,
    required bool isFrom,
  }) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = weekDays[weekDayIndex];
    final List<Period> periods = weekDay.periods.toList();
    periods[periodIndex] = isFrom
        ? periods[periodIndex].copyWith(from: time)
        : periods[periodIndex].copyWith(to: time);
    weekDays[weekDayIndex] = weekDay.copyWith(periods: periods);

    emit(state.copyWith(weekDays: weekDays));
  }

  void changeFocusedDayIndex(int? index) {
    emit(
      state.copyWith(
        focusedDayIndex: index,
        clearFocusedDayIndex: index == null,
      ),
    );
  }

  void setFocusedDayIndex(int? index) {
    emit(
      state.copyWith(
        focusedDayIndex: index,
        clearFocusedDayIndex: index == null,
      ),
    );
  }

  /// Update address
  ///
  /// param:
  /// - [Placemark] address
  /// - [PlaceGeometry] placeGeometry
  void updateWorkHors({
    required Placemark address,
    required PlaceGeometry placeGeometry,
    required List<WeekDay> weekDays,
  }) =>
      emit(
        state.copyWith(
          address: address,
          placeGeometry: placeGeometry,
          weekDays: weekDays,
        ),
      );

  Future<void> submitForm({required BuildContext context}) async {
    // Validate form
    // Check if there any crossed time slots
    final List<String> crossedPeriods = <String>[];
    final List<String> startTimeErrorPeriods = <String>[];
    int? errorDayIndex;

    emit(state.copyWith(requestStatus: RequestStatus.loading));

    for (int weekDayIndex = 0; weekDayIndex < 7; weekDayIndex++) {
      final List<Period> periods = state.weekDays[weekDayIndex].periods;
      for (int index = 0; index < periods.length; index++) {
        final Period currentShift = periods[index];
        final Period? previousShift = index > 0 ? periods[index - 1] : null;

        // Check if the end time after start time
        if (currentShift.from.isAfterInTime(currentShift.to)) {
          startTimeErrorPeriods.add(
            state.weekDays[weekDayIndex].name,
          );
          errorDayIndex ??= weekDayIndex;
        }

        // Check if the current shit has crossed time slot
        if (previousShift != null) {
          if (previousShift.to.isAfterInTime(currentShift.from)) {
            crossedPeriods.add(
              state.weekDays[weekDayIndex].name,
            );
            errorDayIndex ??= weekDayIndex;
          }
        }
      }
    }

    if (crossedPeriods.isNotEmpty || startTimeErrorPeriods.isNotEmpty) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          crossedErrors: crossedPeriods,
          startTimeErrors: startTimeErrorPeriods,
          focusedDayIndex: errorDayIndex,
        ),
      );

      startTimeErrorPeriods.isNotEmpty
          ? CustomSnackBar.error(
              context,
              message: LocaleKeys.there_is_work_shift_has_finish_time.tr(),
            )
          : CustomSnackBar.error(
              context,
              message: LocaleKeys.there_are_crossed_time_slots.tr(),
            );
    } else {
      await _salonRepository.updateOpeningHours(state.weekDays).then(
            (Either<ApiException, void> value) => value.fold((ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              CustomSnackBar.error(
                context,
                message: l.message,
              );
            }, (r) {
              // Update setup data
              if (GetIt.I.isRegistered<SetupSalonHelper>()) {
                GetIt.I<SetupSalonHelper>().updateSpecialistSetupStatus(false);

                // Update locla data
                GetIt.I<AppServices>().updateWorkingHoursSetupStatus(
                  isWorkingHoursCompleted: true,
                  permanently: true,
                );
              }
              emit(state.copyWith(requestStatus: RequestStatus.success));
              CustomSnackBar.successful(
                context,
                message: LocaleKeys.changes_saved.tr(),
              );
            }),
          );
    }
  }
}
