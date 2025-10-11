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

  /// Insert a new period to the list of periods in a specific week day.
  ///
  /// - [index] The index of the week day in the list of week days.
  ///
  /// Returns an error message if the period cannot be added, null otherwise.
  String? addPeriod(int index) {
    final WeekDay weekDay = state.weekDays[index];
    final DateTime now = DateTime.now();
    final int dayOffset = index - now.weekday;

    final DateTime maxTime = DateTime(
      now.year,
      now.month,
      now.day + dayOffset,
      23,
      59,
    );

    // Check if the last period ends at 11:59 PM
    if (weekDay.periods.isNotEmpty &&
        weekDay.periods.last.to.hour == 23 &&
        weekDay.periods.last.to.minute == 59) {
      return LocaleKeys.cannot_add_period_after_midnight.tr();
    }

    final DateTime fromTime = weekDay.periods.isEmpty
        ? DateTime(
            now.year,
            now.month,
            now.day + dayOffset,
            now.hour,
            now.minute,
          )
        : DateTime(
            now.year,
            now.month,
            now.day + dayOffset,
            weekDay.periods.last.to.hour,
            weekDay.periods.last.to.minute,
          ).add(const Duration(hours: 1));

    // If the start time is after maxTime (crossed midnight), don't add
    if (fromTime.isAfter(maxTime)) {
      return LocaleKeys.cannot_add_period_after_midnight.tr();
    }

    final DateTime toTime =
        fromTime.add(const Duration(hours: 1)).isAfter(maxTime)
        ? maxTime
        : fromTime.add(const Duration(hours: 1));

    final Period newPeriod = Period(from: fromTime, to: toTime);

    final List<Period> updatedPeriods = List<Period>.from(weekDay.periods)
      ..add(newPeriod);

    // Update all dates in periods to keep them fresh
    for (int i = 0; i < updatedPeriods.length; i++) {
      final Period period = updatedPeriods[i];
      final DateTime updatedFromTime = DateTime(
        now.year,
        now.month,
        now.day + dayOffset,
        period.from.hour,
        period.from.minute,
      );
      final DateTime updatedToTime = DateTime(
        now.year,
        now.month,
        now.day + dayOffset,
        period.to.hour,
        period.to.minute,
      );
      updatedPeriods[i] = period.copyWith(
        from: updatedFromTime,
        to: updatedToTime,
      );
    }

    final List<WeekDay> weekDays = List<WeekDay>.from(state.weekDays);
    weekDays[index] = weekDay.copyWith(periods: updatedPeriods);

    emit(state.copyWith(weekDays: weekDays));

    // Validate the updated week day.
    _isWeekDayValid(weekDays[index], index);

    return null; // Successfully added
  }

  void removePeriod({required int weekDayIndex, required int periodIndex}) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = weekDays[weekDayIndex];
    final List<Period> periods = weekDay.periods.toList();
    periods.removeAt(periodIndex);

    weekDays[weekDayIndex] = weekDay.copyWith(periods: periods);

    emit(state.copyWith(weekDays: weekDays));

    // Validate the updated week day.
    _isWeekDayValid(weekDays[weekDayIndex], weekDayIndex);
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
    // Create a copy of the current list of week days.
    final DateTime now = DateTime.now();
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = weekDays[weekDayIndex];
    final List<Period> periods = weekDay.periods.toList();

    // Adjust the time to the correct day.
    final DateTime pickedDateTime = DateTime(
      now.year,
      now.month,
      now.day + weekDayIndex - now.weekday,
      time.hour,
      time.minute,
    );

    // Create a new period with the updated time.
    final Period newPeriod = isFrom
        ? periods[periodIndex].copyWith(from: pickedDateTime)
        : periods[periodIndex].copyWith(to: pickedDateTime);

    // Update the period in the list of periods.
    periods[periodIndex] = newPeriod;

    // Update all dates in periods to keep them fresh.
    for (int i = 0; i < periods.length; i++) {
      final Period period = periods[i];
      final DateTime fromTime = DateTime(
        now.year,
        now.month,
        now.day + weekDayIndex - now.weekday,
        period.from.hour,
        period.from.minute,
      );
      final DateTime toTime = DateTime(
        now.year,
        now.month,
        now.day + weekDayIndex - now.weekday,
        period.to.hour,
        period.to.minute,
      );

      periods[i] = period.copyWith(from: fromTime, to: toTime);
    }

    // Sort periods to ensure each period starts after the end of the previous period.
    periods.sort((Period a, Period b) => a.from.compareTo(b.from));

    weekDays[weekDayIndex] = weekDay.copyWith(periods: periods);

    emit(state.copyWith(weekDays: weekDays));

    // Validate the updated week day.
    _isWeekDayValid(weekDays[weekDayIndex], weekDayIndex);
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
      final List<Period> periods = weekDays[weekDayIndex].periods;

      // Sort periods by start time for validation
      final List<Period> sortedPeriods = List<Period>.from(periods);
      sortedPeriods.sort((Period a, Period b) {
        final int aMinutes = a.from.hour * 60 + a.from.minute;
        final int bMinutes = b.from.hour * 60 + b.from.minute;
        return aMinutes.compareTo(bMinutes);
      });

      // Create map to track original indices
      final Map<Period, int> originalIndices = <Period, int>{};
      for (int i = 0; i < periods.length; i++) {
        originalIndices[periods[i]] = i;
      }

      for (int index = 0; index < sortedPeriods.length; index++) {
        final Period currentPeriod = sortedPeriods[index];
        final int originalIndex = originalIndices[currentPeriod]!;

        // Check if end time is before start time (crossing midnight - not allowed)
        if (currentPeriod.from.hour > currentPeriod.to.hour ||
            (currentPeriod.from.hour == currentPeriod.to.hour &&
                currentPeriod.from.minute > currentPeriod.to.minute)) {
          startTimeErrorPeriods.add(weekDays[weekDayIndex].name);
          specificPeriodErrors.add('${weekDayIndex}_$originalIndex');
          errorDayIndex ??= weekDayIndex;
        }

        // Check if from and to times are equal
        if (currentPeriod.from.hour == currentPeriod.to.hour &&
            currentPeriod.from.minute == currentPeriod.to.minute) {
          equalTimesPeriods.add(weekDays[weekDayIndex].name);
          specificPeriodErrors.add('${weekDayIndex}_$originalIndex');
          errorDayIndex ??= weekDayIndex;
        }

        // Check for overlaps with next period
        if (index < sortedPeriods.length - 1) {
          final Period nextPeriod = sortedPeriods[index + 1];
          final int nextOriginalIndex = originalIndices[nextPeriod]!;

          // Convert to minutes for comparison
          final int currentEndMinutes =
              currentPeriod.to.hour * 60 + currentPeriod.to.minute;
          final int nextStartMinutes =
              nextPeriod.from.hour * 60 + nextPeriod.from.minute;

          // Check if current period ends after next period starts (overlap)
          if (currentEndMinutes > nextStartMinutes) {
            crossedPeriods.add(weekDays[weekDayIndex].name);
            specificPeriodErrors.add('${weekDayIndex}_$originalIndex');
            specificPeriodErrors.add('${weekDayIndex}_$nextOriginalIndex');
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

  /// Check if the week day is valid or not.
  /// Then update the state with the new value.
  /// It will auto validate the week day.
  void _isWeekDayValid(WeekDay weekDay, int weekDayIndex) {
    final List<Period> periods = weekDay.periods;

    // Create copies of current errors
    final List<String> crossedErrors = state.crossedErrors != null
        ? List<String>.from(state.crossedErrors!)
        : <String>[];
    final List<String> startTimeErrors = state.startTimeErrors != null
        ? List<String>.from(state.startTimeErrors!)
        : <String>[];
    final List<String> equalTimesErrors = state.equalTimesErrors != null
        ? List<String>.from(state.equalTimesErrors!)
        : <String>[];
    final Set<String> periodErrors = state.periodErrors != null
        ? Set<String>.from(state.periodErrors!)
        : <String>{};

    // Remove old errors for this day
    crossedErrors.removeWhere((String name) => name == weekDay.name);
    startTimeErrors.removeWhere((String name) => name == weekDay.name);
    equalTimesErrors.removeWhere((String name) => name == weekDay.name);
    periodErrors.removeWhere(
      (String error) => error.startsWith('${weekDayIndex}_'),
    );

    for (int index = 0; index < periods.length; index++) {
      final Period currentPeriod = periods[index];
      final Period? previousPeriod = index > 0 ? periods[index - 1] : null;

      // Check if end time is before or equal to start time
      if (currentPeriod.from.isAfter(currentPeriod.to)) {
        startTimeErrors.add(weekDay.name);
        periodErrors.add('${weekDayIndex}_$index');
      }

      // Check if from and to times are equal
      if (currentPeriod.from.isAtSameMomentAs(currentPeriod.to)) {
        equalTimesErrors.add(weekDay.name);
        periodErrors.add('${weekDayIndex}_$index');
      }

      // Check if the current period has crossed time slot with previous
      if (previousPeriod != null &&
          previousPeriod.to.isAfter(currentPeriod.from)) {
        crossedErrors.add(weekDay.name);
        periodErrors.add('${weekDayIndex}_${index - 1}');
        periodErrors.add('${weekDayIndex}_$index');
      }
    }

    emit(
      state.copyWith(
        crossedErrors: crossedErrors,
        startTimeErrors: startTimeErrors,
        equalTimesErrors: equalTimesErrors,
        periodErrors: periodErrors,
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

      // Return the most relevant error message
      String errorMessage;
      if (equalTimesPeriods.isNotEmpty) {
        errorMessage = LocaleKeys.periods_equal_time_error.tr();
      } else if (startTimeErrorPeriods.isNotEmpty) {
        errorMessage = LocaleKeys.there_is_work_shift_has_finish_time.tr();
      } else {
        errorMessage = LocaleKeys.there_are_crossed_time_slots.tr();
      }

      return Left<String, void>(errorMessage);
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
}
