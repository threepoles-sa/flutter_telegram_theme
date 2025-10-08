import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'opening_hours_state.dart';

class OpeningHoursCubit extends Cubit<OpeningHoursState> {
  final SalonRepository _salonRepository;

  OpeningHoursCubit(this._salonRepository, {required List<WeekDay> weekDays})
    : super(
        OpeningHoursState(
          weekDays: weekDays.isNotEmpty
              ? weekDays
              : <WeekDay>[
                  const WeekDay(
                    index: 0,
                    name: LocaleKeys.sunday,
                    periods: <Period>[],
                  ),
                  const WeekDay(
                    index: 1,
                    name: LocaleKeys.monday,
                    periods: <Period>[],
                  ),
                  const WeekDay(
                    index: 2,
                    name: LocaleKeys.tuesday,
                    periods: <Period>[],
                  ),
                  const WeekDay(
                    index: 3,
                    name: LocaleKeys.wednesday,
                    periods: <Period>[],
                  ),
                  const WeekDay(
                    index: 4,
                    name: LocaleKeys.thursday,
                    periods: <Period>[],
                  ),
                  const WeekDay(
                    index: 5,
                    name: LocaleKeys.friday,
                    periods: <Period>[],
                  ),
                  const WeekDay(
                    index: 6,
                    name: LocaleKeys.saturday,
                    periods: <Period>[],
                  ),
                ],
          originalWeekDays: weekDays.isNotEmpty
              ? List<WeekDay>.from(weekDays)
              : null,
        ),
      );

  Future<Either<String, List<WeekDay>>> init() async {
    // Get the current working hours from the server
    final Either<ApiException, List<WeekDay>> result = await _salonRepository
        .getWorkingHours();

    return result.fold(
      (ApiException l) => Left<String, List<WeekDay>>(l.message),
      (List<WeekDay> weekDays) {
        emit(
          state.copyWith(
            weekDays: weekDays.isEmpty
                ? <WeekDay>[
                    const WeekDay(
                      index: 0,
                      name: LocaleKeys.sunday,
                      periods: <Period>[],
                    ),
                    const WeekDay(
                      index: 1,
                      name: LocaleKeys.monday,
                      periods: <Period>[],
                    ),
                    const WeekDay(
                      index: 2,
                      name: LocaleKeys.tuesday,
                      periods: <Period>[],
                    ),
                    const WeekDay(
                      index: 3,
                      name: LocaleKeys.wednesday,
                      periods: <Period>[],
                    ),
                    const WeekDay(
                      index: 4,
                      name: LocaleKeys.thursday,
                      periods: <Period>[],
                    ),
                    const WeekDay(
                      index: 5,
                      name: LocaleKeys.friday,
                      periods: <Period>[],
                    ),
                    const WeekDay(
                      index: 6,
                      name: LocaleKeys.saturday,
                      periods: <Period>[],
                    ),
                  ]
                : weekDays,
            requestStatus: RequestStatus.success,
          ),
        );

        return Right<String, List<WeekDay>>(weekDays);
      },
    );
  }

  void addPeriod(int index, Period period) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final List<Period> periods = weekDays[index].periods.toList();
    periods.add(period);

    weekDays[index] = weekDays[index].copyWith(periods: periods);

    _validatePeriods(weekDays);
  }

  void removePeriod({required int weekDayIndex, required int periodIndex}) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final List<Period> periods = weekDays[weekDayIndex].periods.toList();
    periods.removeAt(periodIndex);

    weekDays[weekDayIndex] = weekDays[weekDayIndex].copyWith(periods: periods);

    _validatePeriods(weekDays);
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

    _validatePeriods(weekDays);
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
  }) => emit(
    state.copyWith(
      address: address,
      placeGeometry: placeGeometry,
      weekDays: weekDays,
    ),
  );

  Map<String, dynamic> _performValidation(List<WeekDay> weekDays) {
    final List<String> crossedPeriods = <String>[];
    final List<String> startTimeErrorPeriods = <String>[];
    final List<String> equalTimesPeriods = <String>[];
    final Set<String> specificPeriodErrors = <String>{};
    int? errorDayIndex;

    // Validate the form
    for (int weekDayIndex = 0; weekDayIndex < 7; weekDayIndex++) {
      // Ensure periods are sorted by start time for consistent validation
      final List<Period> periods = List<Period>.from(
        weekDays[weekDayIndex].periods,
      );

      // Create a map to track original indices before sorting
      final Map<Period, int> originalIndices = <Period, int>{};
      for (int i = 0; i < weekDays[weekDayIndex].periods.length; i++) {
        originalIndices[weekDays[weekDayIndex].periods[i]] = i;
      }

      periods.sort((Period a, Period b) => a.from.compareTo(b.from));

      for (int index = 0; index < periods.length; index++) {
        final Period currentShift = periods[index];
        final Period? previousShift = index > 0 ? periods[index - 1] : null;
        final int originalIndex = originalIndices[currentShift]!;

        // Check if the end time is after start time
        if (_isTimeAfter(currentShift.from, currentShift.to)) {
          startTimeErrorPeriods.add(weekDays[weekDayIndex].name);
          specificPeriodErrors.add('${weekDayIndex}_$originalIndex');
          errorDayIndex ??= weekDayIndex;
        }

        // Check if from and to times are equal
        if (currentShift.from.hour == currentShift.to.hour &&
            currentShift.from.minute == currentShift.to.minute) {
          equalTimesPeriods.add(weekDays[weekDayIndex].name);
          specificPeriodErrors.add('${weekDayIndex}_$originalIndex');
          errorDayIndex ??= weekDayIndex;
        }

        // Check if the current shift has crossed time slot
        if (previousShift != null) {
          if (_isTimeAfter(previousShift.to, currentShift.from)) {
            crossedPeriods.add(weekDays[weekDayIndex].name);
            specificPeriodErrors.add('${weekDayIndex}_$originalIndex');
            // Also mark the previous period as having an error
            final int prevOriginalIndex = originalIndices[previousShift]!;
            specificPeriodErrors.add('${weekDayIndex}_$prevOriginalIndex');
            errorDayIndex ??= weekDayIndex;
          }
        }
      }
    }

    return <String, dynamic>{
      'crossedPeriods': crossedPeriods,
      'startTimeErrors': startTimeErrorPeriods,
      'equalTimesErrors': equalTimesPeriods,
      'specificPeriodErrors': specificPeriodErrors,
      'errorDayIndex': errorDayIndex,
    };
  }

  /// Validate periods in real-time and emit errors
  void _validatePeriods(List<WeekDay> weekDays) {
    final Map<String, dynamic> validationResult = _performValidation(weekDays);

    emit(
      state.copyWith(
        weekDays: weekDays,
        crossedErrors: validationResult['crossedPeriods'] as List<String>,
        startTimeErrors: validationResult['startTimeErrors'] as List<String>,
        equalTimesErrors: validationResult['equalTimesErrors'] as List<String>,
        periodErrors: validationResult['specificPeriodErrors'] as Set<String>,
      ),
    );
  }

  Future<Either<String, void>> submitForm() async {
    if (!state.isThereAnyChanges) {
      return const Left<String, void>(AppStrings.noChanges);
    }

    emit(state.copyWith(requestStatus: RequestStatus.loading));

    // Perform validation using the shared validation function
    final Map<String, dynamic> validationResult = _performValidation(
      state.weekDays,
    );

    final List<String> crossedPeriods =
        validationResult['crossedPeriods'] as List<String>;
    final List<String> startTimeErrorPeriods =
        validationResult['startTimeErrors'] as List<String>;
    final List<String> equalTimesPeriods =
        validationResult['equalTimesErrors'] as List<String>;
    final Set<String> specificPeriodErrors =
        validationResult['specificPeriodErrors'] as Set<String>;
    final int? errorDayIndex = validationResult['errorDayIndex'] as int?;

    if (crossedPeriods.isNotEmpty ||
        startTimeErrorPeriods.isNotEmpty ||
        equalTimesPeriods.isNotEmpty) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          crossedErrors: crossedPeriods,
          startTimeErrors: startTimeErrorPeriods,
          equalTimesErrors: equalTimesPeriods,
          periodErrors: specificPeriodErrors,
          focusedDayIndex: errorDayIndex,
        ),
      );

      return Left<String, void>(
        equalTimesPeriods.isNotEmpty
            ? LocaleKeys.from_and_to_times_cannot_be_equal.tr()
            : startTimeErrorPeriods.isNotEmpty
            ? LocaleKeys.there_is_work_shift_has_finish_time.tr()
            : LocaleKeys.there_are_crossed_time_slots.tr(),
      );
    } else {
      // Clear errors if exit
      if ((state.startTimeErrors?.isNotEmpty ?? false) ||
          (state.crossedErrors?.isNotEmpty ?? false) ||
          (state.equalTimesErrors?.isNotEmpty ?? false) ||
          (state.periodErrors?.isNotEmpty ?? false)) {
        emit(
          state.copyWith(
            crossedErrors: <String>[],
            startTimeErrors: <String>[],
            equalTimesErrors: <String>[],
            periodErrors: <String>{},
          ),
        );
      }

      // Submit form to the server
      return _salonRepository
          .updateOpeningHours(state.weekDays)
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<String, void>(l.message);
              },
              (r) async {
                // Update local data
                final AppServices? appServices =
                    GetIt.I.isRegistered<AppServices>()
                    ? GetIt.I<AppServices>()
                    : null;

                if (appServices != null &&
                    appServices.isAbleToCompleteSetupProcess &&
                    !(appServices.salon?.hasWeekDays ?? false)) {
                  GetIt.I<AppServices>()
                    ..updateSalon(
                      GetIt.I<AppServices>().salon!.copyWith(
                        weekDays: state.weekDays,
                      ),
                    )
                    ..updateSetupProgress(isWorkingHoursCompleted: true);
                }

                emit(
                  state.copyWith(
                    requestStatus: RequestStatus.success,
                    originalWeekDays: List<WeekDay>.from(state.weekDays),
                  ),
                );

                return const Right<String, void>(null);
              },
            ),
          );
    }
  }

  bool _isTimeAfter(DateTime time1, DateTime time2) {
    if (time1.hour > time2.hour) {
      return true;
    }
    if (time1.hour < time2.hour) {
      return false;
    }
    if (time1.minute > time2.minute) {
      return true;
    }
    if (time1.minute < time2.minute) {
      return false;
    }
    return time1.second > time2.second;
  }
}
