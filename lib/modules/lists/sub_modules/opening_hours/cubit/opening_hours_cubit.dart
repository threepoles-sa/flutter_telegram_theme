import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/cubit_x.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'opening_hours_state.dart';

/// Data class to hold pending force update information for specialist working hours
class _PendingForceUpdateData {
  final String specialistId;
  final String excludedShiftId;
  final DateTime startTime;
  final DateTime endTime;

  const _PendingForceUpdateData({
    required this.specialistId,
    required this.excludedShiftId,
    required this.startTime,
    required this.endTime,
  });
}

class OpeningHoursCubit extends Cubit<OpeningHoursState> {
  final SalonRepository _salonRepository;
  final UserRepository _userRepository;

  OpeningHoursCubit(
    this._salonRepository,
    this._userRepository, {
    required List<WeekDay> weekDays,
  }) : super(
         OpeningHoursState(
           weekDays: weekDays.isNotEmpty
               ? weekDays
               : List<WeekDay>.from(_defaultWeekDays),
           originalWeekDays: weekDays.isNotEmpty
               ? List<WeekDay>.from(weekDays)
               : null,
         ),
       );

  /// Default empty week days when no data is available
  static List<WeekDay> get _defaultWeekDays => <WeekDay>[
    const WeekDay(index: 0, name: LocaleKeys.sunday, periods: <Period>[]),
    const WeekDay(index: 1, name: LocaleKeys.monday, periods: <Period>[]),
    const WeekDay(index: 2, name: LocaleKeys.tuesday, periods: <Period>[]),
    const WeekDay(index: 3, name: LocaleKeys.wednesday, periods: <Period>[]),
    const WeekDay(index: 4, name: LocaleKeys.thursday, periods: <Period>[]),
    const WeekDay(index: 5, name: LocaleKeys.friday, periods: <Period>[]),
    const WeekDay(index: 6, name: LocaleKeys.saturday, periods: <Period>[]),
  ];

  Future<Either<String, List<WeekDay>>> init() async {
    // Get the owner's user ID
    final String? ownerId = GetIt.I.isRegistered<AppServices>()
        ? GetIt.I<AppServices>().user?.id
        : null;

    // Get salon's default working hours from the server
    final Either<ApiException, List<WeekDay>> salonResult =
        await _salonRepository.getSalonWorkingHours();

    // Get working hours grouped by user for specialists
    final Either<ApiException, Map<String, List<WeekDay>>> userHoursResult =
        await _salonRepository.getWorkingHoursByUser();

    return salonResult.fold(
      (ApiException l) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            isLoadingSalon: false,
          ),
        );
        return Left<String, List<WeekDay>>(l.message);
      },
      (List<WeekDay> salonWeekDays) {
        // Get working hours by user if available
        final Map<String, List<WeekDay>> workingHoursByUser = userHoursResult
            .fold(
              (ApiException l) => <String, List<WeekDay>>{},
              (Map<String, List<WeekDay>> hours) => hours,
            );

        // Ensure all salon periods have the correct type set
        final List<WeekDay> normalizedSalonWeekDays = salonWeekDays.map((
          WeekDay day,
        ) => day.copyWith(
            periods: day.periods
                .map((Period p) => p.copyWith(type: PeriodType.salonShift))
                .toList(),
          )).toList();

        safeEmit(
          state.copyWith(
            weekDays: salonWeekDays.isEmpty
                ? _defaultWeekDays
                : normalizedSalonWeekDays,
            originalWeekDays: salonWeekDays.isEmpty
                ? null
                : List<WeekDay>.from(normalizedSalonWeekDays),
            requestStatus: RequestStatus.success,
            isLoadingSalon: false,
            workingHoursByUser: workingHoursByUser,
            ownerId: ownerId,
          ),
        );

        loadSpecialists();

        return Right<String, List<WeekDay>>(salonWeekDays);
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

    // Create new period without ID and without type.
    // The absence of ID signals it's new and needs to be created.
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

    // Apply consolidated sync and emit once
    final Map<String, List<WeekDay>> updatedSpecialists =
        _applyAllSalonChangesToSpecialists(index, weekDays[index]);

    emit(
      state.copyWith(
        weekDays: weekDays,
        specialistWeekDays: updatedSpecialists,
      ),
    );

    // Validate the updated week day.
    _isWeekDayValid(weekDays[index], index);
    _validateAffectedSpecialists(updatedSpecialists, index);

    return null; // Successfully added
  }

  void removePeriod({required int weekDayIndex, required int periodIndex}) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = weekDays[weekDayIndex];
    final List<Period> periods = weekDay.periods.toList();
    final Period removed = periods.removeAt(periodIndex);

    weekDays[weekDayIndex] = weekDay.copyWith(periods: periods);

    // Apply consolidated sync with removed period context and emit once
    final Map<String, List<WeekDay>> updatedSpecialists =
        _applyAllSalonChangesToSpecialists(
          weekDayIndex,
          weekDays[weekDayIndex],
          removedPeriod: removed,
        );

    emit(
      state.copyWith(
        weekDays: weekDays,
        specialistWeekDays: updatedSpecialists,
      ),
    );

    // Validate the updated week day.
    _isWeekDayValid(weekDays[weekDayIndex], weekDayIndex);
    _validateAffectedSpecialists(updatedSpecialists, weekDayIndex);
  }

  void changeStatus(int index, bool status) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = state.weekDays[index].copyWith(isOpen: status);

    weekDays[index] = weekDay;

    // Apply consolidated sync and emit once
    final Map<String, List<WeekDay>> updatedSpecialists =
        _applyAllSalonChangesToSpecialists(index, weekDays[index]);

    emit(
      state.copyWith(
        weekDays: weekDays,
        specialistWeekDays: updatedSpecialists,
      ),
    );

    // Validate the updated week day.
    _isWeekDayValid(weekDays[index], index);
    _validateAffectedSpecialists(updatedSpecialists, index);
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

    // Apply consolidated sync and emit once
    final Map<String, List<WeekDay>> updatedSpecialists =
        _applyAllSalonChangesToSpecialists(
          weekDayIndex,
          weekDays[weekDayIndex],
        );

    emit(
      state.copyWith(
        weekDays: weekDays,
        specialistWeekDays: updatedSpecialists,
      ),
    );

    // Validate the updated week day.
    _isWeekDayValid(weekDays[weekDayIndex], weekDayIndex);
    _validateAffectedSpecialists(updatedSpecialists, weekDayIndex);
  }

  void setTime({
    required int weekDayIndex,
    required int periodIndex,
    required DateTime time,
    required bool isFrom,
  }) {
    // Create a copy of the current list of week days.
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = weekDays[weekDayIndex];
    final List<Period> periods = weekDay.periods.toList();

    // Update only the selected period's time, keeping its original date.
    final Period target = periods[periodIndex];
    final DateTime pickedDateTime = isFrom
        ? DateTime(
            target.from.year,
            target.from.month,
            target.from.day,
            time.hour,
            time.minute,
          )
        : DateTime(
            target.to.year,
            target.to.month,
            target.to.day,
            time.hour,
            time.minute,
          );

    final Period newPeriod = isFrom
        ? target.copyWith(from: pickedDateTime)
        : target.copyWith(to: pickedDateTime);

    // Update only the targeted period; do not rewrite other periods' dates.
    periods[periodIndex] = newPeriod;

    // Sort periods to ensure each period starts after the end of the previous period.
    periods.sort((Period a, Period b) => a.from.compareTo(b.from));

    weekDays[weekDayIndex] = weekDay.copyWith(periods: periods);

    // Apply consolidated sync and emit once
    final Map<String, List<WeekDay>> updatedSpecialists =
        _applyAllSalonChangesToSpecialists(
          weekDayIndex,
          weekDays[weekDayIndex],
        );

    emit(
      state.copyWith(
        weekDays: weekDays,
        specialistWeekDays: updatedSpecialists,
      ),
    );

    // Validate the updated week day.
    _isWeekDayValid(weekDays[weekDayIndex], weekDayIndex);
    _validateAffectedSpecialists(updatedSpecialists, weekDayIndex);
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

  /// Update the selected tab index in the state instead of using local setState
  void setSelectedTabIndex(int index) {
    emit(state.copyWith(selectedTabIndex: index));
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
    // Determine if there are salon or specialist changes separately.
    // We only show `noChanges` when neither salon nor any specialist has changes.
    final ({
      List<String> idsToDelete,
      List<WeekDay> periodsToCreate,
      List<WeekDay> periodsToUpdate,
    })
    salonChanges = _collectWorkingHoursChanges(
      currentWeekDays: state.weekDays,
      originalWeekDays: state.originalWeekDays,
      userId: null,
    );

    final bool salonHasChanges =
        salonChanges.idsToDelete.isNotEmpty ||
        salonChanges.periodsToCreate.isNotEmpty ||
        salonChanges.periodsToUpdate.isNotEmpty;

    bool specialistsHaveChanges = false;
    for (final String specialistId in state.specialistWeekDays.keys) {
      final List<WeekDay>? currentDays = state.specialistWeekDays[specialistId];
      final List<WeekDay>? originalDays =
          state.originalSpecialistWeekDays[specialistId];
      if (currentDays == null) {
        continue;
      }

      if (_hasWorkingHoursChanges(currentDays, originalDays ?? <WeekDay>[]) ||
          state.resetSpecialistIds.contains(specialistId) ||
          (state.shiftsToReplace[specialistId]?.isNotEmpty ?? false) ||
          (state.shiftsToExclude[specialistId]?.isNotEmpty ?? false) ||
          (state.shiftsToReturn[specialistId]?.isNotEmpty ?? false)) {
        specialistsHaveChanges = true;
        break;
      }
    }

    if (!salonHasChanges && !specialistsHaveChanges) {
      return const Left<String, void>(AppStrings.noChanges);
    }

    emit(state.copyWith(requestStatus: RequestStatus.loading));

    // Perform validation for salon working hours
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
    }

    // Validate all specialists
    for (final String specialistId in state.specialistWeekDays.keys) {
      final List<WeekDay>? days = state.specialistWeekDays[specialistId];
      if (days == null) {
        continue;
      }

      final Map<String, dynamic> specialistValidation = _performValidation(
        days,
      );
      final List<String> specialistCrossed =
          specialistValidation['crossedPeriods'] as List<String>;
      final List<String> specialistStartTimeErrors =
          specialistValidation['startTimeErrors'] as List<String>;
      final List<String> specialistEqualTimes =
          specialistValidation['equalTimesErrors'] as List<String>;

      if (specialistCrossed.isNotEmpty ||
          specialistStartTimeErrors.isNotEmpty ||
          specialistEqualTimes.isNotEmpty) {
        emit(state.copyWith(requestStatus: RequestStatus.failure));

        String errorMessage;
        if (specialistEqualTimes.isNotEmpty) {
          errorMessage = LocaleKeys.periods_equal_time_error.tr();
        } else if (specialistStartTimeErrors.isNotEmpty) {
          errorMessage = LocaleKeys.there_is_work_shift_has_finish_time.tr();
        } else {
          errorMessage = LocaleKeys.there_are_crossed_time_slots.tr();
        }

        return Left<String, void>(errorMessage);
      }
    }

    // Clear errors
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

    try {
      // Determine if this is a retry (we have failed submissions)
      final bool isRetry = state.failedSubmissions.isNotEmpty;

      // Collect all changes first (no I/O, fast)
      final Map<
        String?,
        ({
          List<WeekDay> periodsToCreate,
          List<WeekDay> periodsToUpdate,
          List<String> idsToDelete,
        })
      >
      userChanges =
          <
            String?,
            ({
              List<WeekDay> periodsToCreate,
              List<WeekDay> periodsToUpdate,
              List<String> idsToDelete,
            })
          >{};

      // Salon changes (userId = null)
      if (!isRetry || state.failedSubmissions.contains(null)) {
        final ({
          List<String> idsToDelete,
          List<WeekDay> periodsToCreate,
          List<WeekDay> periodsToUpdate,
        })
        changes = _collectWorkingHoursChanges(
          currentWeekDays: state.weekDays,
          originalWeekDays: state.originalWeekDays,
          userId: null,
        );
        // Only add if there are actual changes
        if (changes.idsToDelete.isNotEmpty ||
            changes.periodsToCreate.isNotEmpty ||
            changes.periodsToUpdate.isNotEmpty) {
          userChanges[null] = changes;
        }
      }

      // Specialist changes - will be handled separately using specialist-specific endpoints
      final List<String> specialistsToUpdate = <String>[];
      for (final String specialistId in state.specialistWeekDays.keys) {
        final List<WeekDay>? currentDays =
            state.specialistWeekDays[specialistId];
        final List<WeekDay>? originalDays =
            state.originalSpecialistWeekDays[specialistId];

        if (currentDays == null) {
          continue;
        }

        // Include if: (1) it's a retry and this specialist failed, OR (2) it's not a retry and there are changes
        final bool shouldInclude = isRetry
            ? state.failedSubmissions.contains(specialistId)
            : (_hasWorkingHoursChanges(
                    currentDays,
                    originalDays ?? <WeekDay>[],
                  ) ||
                  state.resetSpecialistIds.contains(specialistId));

        if (shouldInclude) {
          specialistsToUpdate.add(specialistId);
        }
      }

      // If no changes, skip API calls
      if (userChanges.isEmpty && specialistsToUpdate.isEmpty) {
        emit(state.copyWith(requestStatus: RequestStatus.success));
        return const Right<String, void>(null);
      }

      // Execute operations: salon first, then specialists
      final Map<String?, Either<String, void>> results =
          <String?, Either<String, void>>{};

      // Step 1: Process salon working hours first using _processUserWorkingHours
      for (final MapEntry<
            String?,
            ({
              List<String> idsToDelete,
              List<WeekDay> periodsToCreate,
              List<WeekDay> periodsToUpdate,
            })
          >
          entry
          in userChanges.entries) {
        final Either<String, void> salonResult = await _processUserWorkingHours(
          idsToDelete: entry.value.idsToDelete,
          periodsToCreate: entry.value.periodsToCreate,
          periodsToUpdate: entry.value.periodsToUpdate,
        );
        results[entry.key] = salonResult;

        // If salon update fails, stop immediately
        if (salonResult.isLeft()) {
          break;
        }
      }

      // Step 2: Process specialists sequentially (only if salon updates succeeded)
      final bool salonUpdatesFailed = results.values.any(
        (Either<String, void> r) => r.isLeft(),
      );
      if (!salonUpdatesFailed) {
        // IMPORTANT: After salon updates, refresh specialists' placeholder shifts
        // to match the new salon shifts. This prevents spurious "exclude" operations
        // for specialists who are just using default salon hours.
        if (userChanges.isNotEmpty) {
          final Map<String, List<WeekDay>> refreshedSpecialistWeekDays =
              Map<String, List<WeekDay>>.from(state.specialistWeekDays);
          final Map<String, List<WeekDay>> refreshedOriginalSpecialistWeekDays =
              Map<String, List<WeekDay>>.from(state.originalSpecialistWeekDays);

          for (final String specialistId in state.specialistWeekDays.keys) {
            final List<WeekDay>? specialistDays =
                refreshedSpecialistWeekDays[specialistId];
            if (specialistDays == null) {
              continue;
            }

            // Update placeholder periods to match new salon shifts
            final List<WeekDay> updatedDays = <WeekDay>[];
            for (
              int dayIndex = 0;
              dayIndex < specialistDays.length;
              dayIndex++
            ) {
              final WeekDay specialistDay = specialistDays[dayIndex];
              final WeekDay salonDay = state.weekDays[dayIndex];

              // If day has only placeholders, replace with new salon periods
              final bool hasOnlyPlaceholders = specialistDay.periods.every(
                (Period p) => p.type == PeriodType.salonShift,
              );

              if (hasOnlyPlaceholders) {
                // Replace entire day with new salon defaults
                updatedDays.add(
                  salonDay.copyWith(
                    periods: salonDay.periods
                        .map(
                          (Period p) => p.copyWith(type: PeriodType.salonShift),
                        )
                        .toList(),
                  ),
                );
              } else {
                // Keep custom periods, but update any placeholder periods to match new salon
                final List<Period> updatedPeriods = specialistDay.periods.map((
                  Period p,
                ) {
                  if (p.type == PeriodType.salonShift) {
                    // Try to find matching salon period by index
                    final int periodIndex = specialistDay.periods.indexOf(p);
                    if (periodIndex < salonDay.periods.length) {
                      return salonDay.periods[periodIndex].copyWith(
                        type: PeriodType.salonShift,
                      );
                    }
                  }
                  return p;
                }).toList();

                updatedDays.add(
                  specialistDay.copyWith(periods: updatedPeriods),
                );
              }
            }

            refreshedSpecialistWeekDays[specialistId] = updatedDays;
            refreshedOriginalSpecialistWeekDays[specialistId] = updatedDays
                .map((WeekDay day) => day.copyWith())
                .toList();
          }

          // Update state with refreshed specialist shifts
          emit(
            state.copyWith(
              specialistWeekDays: refreshedSpecialistWeekDays,
              originalSpecialistWeekDays: refreshedOriginalSpecialistWeekDays,
            ),
          );
        }

        for (final String specialistId in specialistsToUpdate) {
          // Handle reset operations
          if (state.resetSpecialistIds.contains(specialistId)) {
            final Either<ApiException, void> resetResult =
                await _salonRepository.resetUserWorkingHours(specialistId);

            if (resetResult.isLeft()) {
              final String errorMsg = resetResult.fold(
                (ApiException l) => l.message,
                (r) => '',
              );
              results[specialistId] = Left<String, void>(errorMsg);
              continue;
            }

            // Update original after successful reset
            final Map<String, List<WeekDay>> updatedOriginalSpecialistWeekDays =
                Map<String, List<WeekDay>>.from(
                  state.originalSpecialistWeekDays,
                );
            final List<WeekDay>? currentDays =
                state.specialistWeekDays[specialistId];
            if (currentDays != null) {
              updatedOriginalSpecialistWeekDays[specialistId] = currentDays
                  .map((WeekDay day) => day.copyWith())
                  .toList();
            }

            // Remove from resetIds
            final Set<String> updatedResetIds = Set<String>.from(
              state.resetSpecialistIds,
            )..remove(specialistId);

            emit(
              state.copyWith(
                originalSpecialistWeekDays: updatedOriginalSpecialistWeekDays,
                resetSpecialistIds: updatedResetIds,
              ),
            );

            results[specialistId] = const Right<String, void>(null);
          } else {
            // Regular specialist hours update
            final Either<String, void> specialistResult =
                await saveSpecialistWorkingHours(
                  specialistId,
                  skipStatusEmit: true,
                );

            // A specialist can end up in `specialistsToUpdate` due to placeholder
            // refresh calculations, but after salon updates are applied there may
            // be nothing to send for that specialist. Do not treat that as a
            // failure; otherwise we surface a misleading "no changes" warning
            // even though salon updates succeeded.
            results[specialistId] = specialistResult.fold(
              (String message) => message == AppStrings.noChanges
                  ? const Right<String, void>(null)
                  : Left<String, void>(message),
              (_) => const Right<String, void>(null),
            );

            // If there are queued custom user-shift updates for this specialist,
            // send them via repository as part of the aggregated submit.
            final List<WeekDay>? queuedDays =
                state.customShiftsToUpdate[specialistId];
            if (queuedDays != null && queuedDays.isNotEmpty) {
              final bool priorFailed = results[specialistId]?.isLeft() ?? false;
              if (!priorFailed) {
                final Either<ApiException, void> updRes = await _salonRepository
                    .updateWorkingHours(queuedDays);
                if (updRes.isLeft()) {
                  final String err = updRes.fold(
                    (ApiException l) => l.message,
                    (r) => '',
                  );
                  results[specialistId] = Left<String, void>(err);
                } else {
                  final Map<String, List<WeekDay>>
                  updatedOriginalSpecialistWeekDays =
                      Map<String, List<WeekDay>>.from(
                        state.originalSpecialistWeekDays,
                      );
                  final List<WeekDay>? currentDays =
                      state.specialistWeekDays[specialistId];
                  if (currentDays != null) {
                    updatedOriginalSpecialistWeekDays[specialistId] =
                        currentDays
                            .map((WeekDay day) => day.copyWith())
                            .toList();
                  }
                  emit(
                    state.copyWith(
                      originalSpecialistWeekDays:
                          updatedOriginalSpecialistWeekDays,
                    ),
                  );
                }
              }
            }
          }
        }
      }

      // Track which submissions failed
      final Set<String?> newFailedSubmissions = <String?>{};
      String? firstError;

      for (final MapEntry<String?, Either<String, void>> entry
          in results.entries) {
        if (entry.value.isLeft()) {
          newFailedSubmissions.add(entry.key);
          firstError ??= entry.value.fold((String l) => l, (r) => '');
        }
      }

      // If any failures occurred, update state with failed submissions and return error
      if (newFailedSubmissions.isNotEmpty) {
        safeEmit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            failedSubmissions: newFailedSubmissions,
          ),
        );
        return Left<String, void>(firstError ?? 'Some operations failed');
      }

      // Clear pending flags BEFORE refreshing; `init()` uses state.copyWith and
      // will preserve any fields we don't overwrite.
      emit(
        state.copyWith(
          failedSubmissions: <String?>{},
          resetSpecialistIds: <String>{},
          shiftsToExclude: const <String, List<String>>{},
          customShiftsToUpdate: const <String, List<WeekDay>>{},
          shiftsToReturn: const <String, List<String>>{},
          shiftsToReplace:
              const <
                String,
                List<
                  ({
                    String excludedShiftId,
                    DateTime startTime,
                    DateTime endTime,
                    bool isOpen,
                  })
                >
              >{},
        ),
      );

      // Reload data from backend to ensure periods have server IDs.
      // If this fails, we must surface the error; otherwise flows like
      // create->submit->delete won't be able to send a delete request.
      final Either<String, List<WeekDay>> refreshResult = await init();
      if (refreshResult.isLeft()) {
        return Left<String, void>(
          refreshResult.fold((String l) => l, (r) => ''),
        );
      }

      // Update local data after refresh
      final AppServices? appServices = GetIt.I.isRegistered<AppServices>()
          ? GetIt.I<AppServices>()
          : null;

      if (appServices != null && appServices.isAbleToCompleteSetupProcess) {
        GetIt.I<AppServices>()
          ..updateSalon(
            GetIt.I<AppServices>().salon!.copyWith(weekDays: state.weekDays),
          )
          ..updateSetupProgress(isWorkingHoursCompleted: true);
      }

      return const Right<String, void>(null);
    } catch (error) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Left<String, void>(error.toString());
    }
  }

  /// Check if there are changes between current and original working hours
  bool _hasWorkingHoursChanges(
    List<WeekDay> currentDays,
    List<WeekDay> originalDays,
  ) {
    if (currentDays.length != originalDays.length) {
      return true;
    }

    for (int i = 0; i < currentDays.length; i++) {
      final WeekDay current = currentDays[i];
      final WeekDay original = originalDays[i];

      if (current.isOpen != original.isOpen) {
        return true;
      }
      if (current.periods.length != original.periods.length) {
        return true;
      }

      for (int j = 0; j < current.periods.length; j++) {
        final Period currentPeriod = current.periods[j];
        final Period originalPeriod = original.periods[j];

        // Compare times by hour and minute only, not full DateTime
        if (currentPeriod.id != originalPeriod.id ||
            currentPeriod.from.hour != originalPeriod.from.hour ||
            currentPeriod.from.minute != originalPeriod.from.minute ||
            currentPeriod.to.hour != originalPeriod.to.hour ||
            currentPeriod.to.minute != originalPeriod.to.minute) {
          return true;
        }
      }
    }

    return false;
  }

  /// Consolidated method to apply all salon changes to specialists
  /// Returns updated specialist week days without emitting
  /// Handles: full day sync, period updates, period removals, day status changes
  Map<String, List<WeekDay>> _applyAllSalonChangesToSpecialists(
    int dayIndex,
    WeekDay newSalonDay, {
    Period? removedPeriod,
  }) {
    final Map<String, List<WeekDay>> updated = Map<String, List<WeekDay>>.from(
      state.specialistWeekDays,
    );

    final List<String> salonPeriodIds = newSalonDay.periods
        .map((Period p) => p.id)
        .whereType<String>()
        .toList();

    for (final String specialistId in updated.keys) {
      final List<WeekDay>? currentDays = updated[specialistId];
      if (currentDays == null || dayIndex >= currentDays.length) {
        continue;
      }

      final WeekDay currentDay = currentDays[dayIndex];
      final bool hasCustomShifts = currentDay.periods.any(
        (Period p) =>
            p.type == PeriodType.customUserShift ||
            p.type?.isCustomUserShift == true,
      );

      final List<WeekDay> updatedDays = List<WeekDay>.from(currentDays);

      if (!hasCustomShifts) {
        // No custom shifts: replace entire day with salon defaults
        final List<Period> clearedPeriods = newSalonDay.periods
            .map(
              (Period p) => p
                  .customCopyWith(clearId: true, userId: specialistId)
                  .copyWith(type: PeriodType.salonShift),
            )
            .toList();

        updatedDays[dayIndex] = newSalonDay.copyWith(
          userId: specialistId,
          periods: clearedPeriods,
        );
      } else {
        // Has custom shifts: apply targeted updates to salon-shift periods only
        final List<Period> periods = List<Period>.from(currentDay.periods);
        bool changed = false;

        // Handle removed period
        if (removedPeriod != null &&
            removedPeriod.id != null &&
            removedPeriod.id!.isNotEmpty) {
          periods.removeWhere(
            (Period p) =>
                p.id == removedPeriod.id && p.type?.isSalonShift == true,
          );
          changed = true;
        }

        // Update existing salon-shift periods that match salon period IDs
        for (int i = 0; i < periods.length; i++) {
          final Period p = periods[i];
          if (p.id != null &&
              p.id!.isNotEmpty &&
              p.type?.isSalonShift == true) {
            // Find matching salon period
            final Period? matchingSalon = newSalonDay.periods
                .cast<Period?>()
                .firstWhere((Period? sp) => sp?.id == p.id, orElse: () => null);

            if (matchingSalon != null) {
              // Update times to match salon
              periods[i] = matchingSalon.copyWith(
                userId: specialistId,
                type: PeriodType.salonShift,
              );
              changed = true;
            }
          }
        }

        // Handle day status change for salon-shift periods
        if (currentDay.isOpen != newSalonDay.isOpen) {
          final bool hasMatchingSalon = periods.any(
            (Period p) =>
                p.id != null &&
                salonPeriodIds.contains(p.id) &&
                p.type?.isSalonShift == true,
          );

          if (hasMatchingSalon) {
            if (!newSalonDay.isOpen) {
              // Remove salon-shift periods when day is closed
              periods.removeWhere(
                (Period p) =>
                    p.id != null &&
                    salonPeriodIds.contains(p.id) &&
                    p.type?.isSalonShift == true,
              );
            }
            updatedDays[dayIndex] = currentDay.copyWith(
              isOpen: newSalonDay.isOpen,
              periods: periods,
            );
            changed = true;
          }
        }

        if (changed) {
          updatedDays[dayIndex] = currentDay.copyWith(periods: periods);
        }
      }

      updated[specialistId] = updatedDays;
    }

    return updated;
  }

  /// Validate all specialists affected by a salon day change
  void _validateAffectedSpecialists(
    Map<String, List<WeekDay>> updatedSpecialists,
    int dayIndex,
  ) {
    for (final MapEntry<String, List<WeekDay>> entry
        in updatedSpecialists.entries) {
      final String specialistId = entry.key;
      final List<WeekDay> days = entry.value;
      if (dayIndex < days.length) {
        _validateSpecialistWeekDay(specialistId, days[dayIndex], dayIndex);
      }
    }
  }

  /// Normalizes a period's times to use the current day's date.
  /// This ensures consistent date handling when sending to the API.
  Period _normalizePeriodToCurrentDay(Period period) {
    final DateTime now = DateTime.now();
    return period.copyWith(
      from: DateTime(
        now.year,
        now.month,
        now.day,
        period.from.hour,
        period.from.minute,
      ),
      to: DateTime(
        now.year,
        now.month,
        now.day,
        period.to.hour,
        period.to.minute,
      ),
    );
  }

  /// Collects the working hours changes for a user without executing API calls.
  /// Returns a record with periodsToCreate, periodsToUpdate, and idsToDelete.
  ({
    List<WeekDay> periodsToCreate,
    List<WeekDay> periodsToUpdate,
    List<String> idsToDelete,
  })
  _collectWorkingHoursChanges({
    required List<WeekDay> currentWeekDays,
    required List<WeekDay>? originalWeekDays,
    required String? userId,
  }) {
    final List<WeekDay> periodsToCreate = <WeekDay>[];
    final List<WeekDay> periodsToUpdate = <WeekDay>[];
    final List<String> idsToDelete = <String>[];

    // If this specialist was reset, collect all original period IDs for deletion
    if (userId != null && state.resetSpecialistIds.contains(userId)) {
      if (originalWeekDays != null) {
        for (final WeekDay day in originalWeekDays) {
          for (final Period period in day.periods) {
            if (period.id != null && period.id!.isNotEmpty) {
              idsToDelete.add(period.id!);
            }
          }
        }
      }
      // All current non-placeholder periods should be created
      // Normalize times to current day before sending
      for (final WeekDay day in currentWeekDays) {
        final List<Period> realPeriods = day.periods
            .where((Period p) => p.type != PeriodType.salonShift)
            .map(_normalizePeriodToCurrentDay)
            .toList();
        if (realPeriods.isNotEmpty) {
          periodsToCreate.add(
            day.copyWith(userId: userId, periods: realPeriods),
          );
        }
      }
    } else {
      // Build a map of original periods by ID for quick lookup
      final Map<String, Period> originalPeriodsById = <String, Period>{};
      // Also map original days by canonical name to detect isOpen changes
      final Map<String, WeekDay> originalDaysByName = <String, WeekDay>{};
      if (originalWeekDays != null) {
        for (final WeekDay day in originalWeekDays) {
          // store by lowercased day name for case-insensitive match
          originalDaysByName[day.name.toLowerCase()] = day;
          for (final Period period in day.periods) {
            if (period.id != null) {
              originalPeriodsById[period.id!] = period;
            }
          }
        }
      }

      // Process current periods
      // For specialists (userId != null), periods with type `salonShift` are UI
      // placeholders and must be skipped.
      // For salon (userId == null), `salonShift` is the real persisted type and
      // must be processed.
      for (final WeekDay day in currentWeekDays) {
        final List<Period> createPeriods = <Period>[];
        final List<Period> updatePeriods = <Period>[];

        for (final Period period in day.periods) {
          final bool isSpecialistPlaceholder =
              userId != null && period.type == PeriodType.salonShift;

          // Skip specialist placeholders only
          if (isSpecialistPlaceholder) {
            continue;
          }

          if (period.id == null || period.id!.isEmpty) {
            // New period without ID - needs to be created
            // For salon (userId == null): type should be null (server interprets as salon shift)
            // For specialists: type should be customUserShift
            createPeriods.add(
              _normalizePeriodToCurrentDay(period).copyWith(
                userId: userId,
                type: userId != null ? PeriodType.customUserShift : null,
              ),
            );
          } else {
            // Existing period - check if it changed
            final Period? original = originalPeriodsById[period.id];

            if (original != null) {
              // Compare times by hour and minute only, not full DateTime
              final bool timeChanged =
                  original.from.hour != period.from.hour ||
                  original.from.minute != period.from.minute ||
                  original.to.hour != period.to.hour ||
                  original.to.minute != period.to.minute;

              // Also detect day-level isOpen changes (e.g., toggling day off/on)
              final WeekDay? originalDay =
                  originalDaysByName[day.name.toLowerCase()];
              final bool activeChanged =
                  originalDay != null && (originalDay.isOpen != day.isOpen);

              if (timeChanged || activeChanged) {
                // Normalize to current day before sending
                // For salon, preserve original type; for specialists, use customUserShift
                updatePeriods.add(
                  _normalizePeriodToCurrentDay(period).copyWith(
                    userId: userId,
                    type: userId != null
                        ? PeriodType.customUserShift
                        : original.type,
                  ),
                );
              }
              // Remove from map to track what's left (deleted periods)
              originalPeriodsById.remove(period.id);
            }
            // If original is null but period has ID, it means the period already exists in DB
            // and hasn't been modified in this session (e.g., after reload), so skip it
          }
        }

        if (createPeriods.isNotEmpty) {
          periodsToCreate.add(
            day.copyWith(periods: createPeriods, userId: userId),
          );
        }

        if (updatePeriods.isNotEmpty) {
          periodsToUpdate.add(
            day.copyWith(periods: updatePeriods, userId: userId),
          );
        }
      }

      // Determine deleted IDs by comparing original IDs vs current IDs
      final Set<String> currentIds = <String>{};
      for (final WeekDay d in currentWeekDays) {
        for (final Period p in d.periods) {
          if (p.id != null && p.id!.isNotEmpty) {
            currentIds.add(p.id!);
          }
        }
      }

      final Set<String> originalIds = <String>{};
      if (originalWeekDays != null) {
        for (final WeekDay d in originalWeekDays) {
          for (final Period p in d.periods) {
            if (p.id != null && p.id!.isNotEmpty) {
              originalIds.add(p.id!);
            }
          }
        }
      }

      final Set<String> deletedIds = originalIds.difference(currentIds);
      idsToDelete.addAll(deletedIds);
    }

    return (
      periodsToCreate: periodsToCreate,
      periodsToUpdate: periodsToUpdate,
      idsToDelete: idsToDelete,
    );
  }

  /// Process working hours changes for a single user: delete, create, update
  /// Each operation is executed sequentially for the user to maintain data integrity.
  Future<Either<String, void>> _processUserWorkingHours({
    required List<String> idsToDelete,
    required List<WeekDay> periodsToCreate,
    required List<WeekDay> periodsToUpdate,
  }) async {
    // Delete first to avoid conflicts
    if (idsToDelete.isNotEmpty) {
      final Either<ApiException, void> deleteResult = await _salonRepository
          .deleteWorkingHours(idsToDelete);
      if (deleteResult.isLeft()) {
        return Left<String, void>(
          deleteResult.fold((ApiException l) => l.message, (r) => ''),
        );
      }
    }

    // Create and update can run in parallel as they don't conflict
    final List<Future<Either<ApiException, void>>> parallelCalls =
        <Future<Either<ApiException, void>>>[];

    if (periodsToCreate.isNotEmpty) {
      parallelCalls.add(_salonRepository.createWorkingHours(periodsToCreate));
    }

    if (periodsToUpdate.isNotEmpty) {
      parallelCalls.add(_salonRepository.updateWorkingHours(periodsToUpdate));
    }

    if (parallelCalls.isNotEmpty) {
      final List<Either<ApiException, void>> results = await Future.wait(
        parallelCalls,
      );

      for (final Either<ApiException, void> res in results) {
        if (res.isLeft()) {
          return Left<String, void>(
            res.fold((ApiException l) => l.message, (r) => ''),
          );
        }
      }
    }

    return const Right<String, void>(null);
  }

  // ============== SPECIALIST WORKING HOURS METHODS ==============

  /// Load specialists and initialize their working hours.
  ///
  /// Uses the working hours from the API grouped by user ID.
  /// For specialists without their own working hours, falls back to
  /// the salon owner's (default) working hours.
  Future<void> loadSpecialists() async {
    emit(state.copyWith(isLoadingSpecialists: true));

    // Fetch working hours by user if not already loaded
    Map<String, List<WeekDay>> workingHoursByUser = state.workingHoursByUser;
    if (workingHoursByUser.isEmpty) {
      final Either<ApiException, Map<String, List<WeekDay>>> userHoursResult =
          await _salonRepository.getWorkingHoursByUser();
      workingHoursByUser = userHoursResult.fold(
        (ApiException l) => <String, List<WeekDay>>{},
        (Map<String, List<WeekDay>> hours) => hours,
      );
    }

    final Either<ApiException, List<User>> result = await _userRepository
        .getFilteredUsers(
          excludeOwnerUser: true,
          roles: <String>[UserRole.specialist.value],
        );

    result.fold(
      (ApiException error) {
        emit(state.copyWith(isLoadingSpecialists: false));
      },
      (List<User> specialists) {
        final Map<String, List<WeekDay>> specialistWeekDays =
            <String, List<WeekDay>>{};
        final Map<String, List<WeekDay>> originalSpecialistWeekDays =
            <String, List<WeekDay>>{};

        // Get the owner's hours as fallback (same as salon hours)

        final Map<String, List<WeekDay>> excludedSalonShifts =
            <String, List<WeekDay>>{};

        for (final User specialist in specialists) {
          if (specialist.id != null) {
            final String specialistId = specialist.id!;

            // Use API-provided specialist shifts only. Do NOT merge salon defaults
            // into specialist data — showing salon shifts as placeholders prevents
            // proper exclude operations. If the API returns days for the
            // specialist, use them; otherwise create empty days (no periods)
            // to indicate the specialist has no custom shifts.
            if (workingHoursByUser.containsKey(specialistId)) {
              final List<WeekDay> specialistWorkingHours =
                  workingHoursByUser[specialistId]!;

              // Build a set of all salon period IDs for quick lookup
              final Set<String> salonPeriodIds = <String>{};
              for (final WeekDay day in state.weekDays) {
                for (final Period p in day.periods) {
                  if (p.id != null && p.id!.isNotEmpty) {
                    salonPeriodIds.add(p.id!);
                  }
                }
              }

              // Properly type periods based on whether they match salon periods
              final List<WeekDay> apiDays = specialistWorkingHours.map((
                WeekDay d,
              ) => d.copyWith(
                  userId: specialistId,
                  periods: d.periods.map((Period p) {
                    // If period ID matches a salon period, mark as salonShift
                    // Otherwise mark as customUserShift
                    final bool isSalonPeriod =
                        p.id != null &&
                        p.id!.isNotEmpty &&
                        salonPeriodIds.contains(p.id);
                    return p.copyWith(
                      type: isSalonPeriod
                          ? PeriodType.salonShift
                          : PeriodType.customUserShift,
                    );
                  }).toList(),
                )).toList();

              specialistWeekDays[specialistId] = apiDays;
              originalSpecialistWeekDays[specialistId] = apiDays
                  .map((WeekDay day) => day.copyWith())
                  .toList();

              // Identify excluded salon shifts by comparing with salon's default hours
              final List<WeekDay> excluded = _findExcludedSalonShifts(
                salonWeekDays: state.weekDays,
                specialistWeekDays: apiDays,
                specialistId: specialistId,
              );
              if (excluded.isNotEmpty) {
                excludedSalonShifts[specialistId] = excluded;
              }
            } else {
              // No custom shifts — provide empty days (no salon placeholders).
              final List<WeekDay> emptyDays = DateTimeUtils.weekDays
                  .map(
                    (String dayName) => WeekDay.fromString(
                      dayName: dayName,
                      periods: <String>[],
                      isUtc: false,
                    ).copyWith(userId: specialistId),
                  )
                  .toList();

              specialistWeekDays[specialistId] = emptyDays;
              originalSpecialistWeekDays[specialistId] = emptyDays
                  .map((WeekDay d) => d.copyWith())
                  .toList();

              // All salon shifts are excluded for specialists with no custom hours
              final List<WeekDay> excluded = state.weekDays
                  .map((WeekDay day) => day.copyWith(userId: specialistId))
                  .toList();
              excludedSalonShifts[specialistId] = excluded;
            }
          }
        }

        emit(
          state.copyWith(
            specialists: specialists,
            specialistWeekDays: specialistWeekDays,
            originalSpecialistWeekDays: originalSpecialistWeekDays,
            workingHoursByUser: workingHoursByUser,
            excludedSalonShifts: excludedSalonShifts,
            isLoadingSpecialists: false,
          ),
        );
      },
    );
  }

  /// Find excluded salon shifts for a specialist by comparing salon and specialist hours.
  /// Returns a list of WeekDays containing only the excluded salon periods.
  List<WeekDay> _findExcludedSalonShifts({
    required List<WeekDay> salonWeekDays,
    required List<WeekDay> specialistWeekDays,
    required String specialistId,
  }) {
    final List<WeekDay> excluded = <WeekDay>[];

    for (int dayIndex = 0; dayIndex < salonWeekDays.length; dayIndex++) {
      final WeekDay salonDay = salonWeekDays[dayIndex];
      final WeekDay? specialistDay = dayIndex < specialistWeekDays.length
          ? specialistWeekDays[dayIndex]
          : null;

      if (salonDay.periods.isEmpty) {
        continue;
      }

      // Find which salon periods are NOT in the specialist's day
      final List<Period> excludedPeriods = <Period>[];

      for (final Period salonPeriod in salonDay.periods) {
        // Check if this salon period ID exists in specialist's periods
        final bool isPresent =
            specialistDay?.periods.any((Period p) => p.id == salonPeriod.id) ??
            false;

        if (!isPresent && salonPeriod.id != null) {
          // This salon shift is excluded - mark it for display
          excludedPeriods.add(salonPeriod);
        }
      }

      if (excludedPeriods.isNotEmpty) {
        excluded.add(
          salonDay.copyWith(periods: excludedPeriods, userId: specialistId),
        );
      }
    }

    return excluded;
  }

  /// Toggle expansion of a specialist card
  void toggleSpecialistExpansion(String specialistId) {
    if (state.expandedSpecialistId == specialistId) {
      emit(state.copyWith(clearExpandedSpecialistId: true));
    } else {
      emit(state.copyWith(expandedSpecialistId: specialistId));
    }
  }

  /// Return excluded salon shifts to a specialist.
  /// This marks the shifts for return; the actual API call happens in submitForm.
  void returnExcludedSalonShifts(String specialistId, List<String> shiftIds) {
    if (shiftIds.isEmpty) {
      return;
    }

    // Track shifts to be returned
    final Map<String, List<String>> updatedShiftsToReturn =
        Map<String, List<String>>.from(state.shiftsToReturn);

    final List<String> existingShifts =
        updatedShiftsToReturn[specialistId] ?? <String>[];
    updatedShiftsToReturn[specialistId] = <String>{
      ...existingShifts,
      ...shiftIds,
    }.toList();

    // Add the excluded shifts to the specialist's current schedule
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);
    final List<WeekDay>? excludedDays = state.excludedSalonShifts[specialistId];
    final List<WeekDay>? currentDays = updatedSpecialistWeekDays[specialistId];

    if (excludedDays != null && currentDays != null) {
      final List<WeekDay> updatedDays = List<WeekDay>.from(currentDays);

      for (final WeekDay excludedDay in excludedDays) {
        final int dayIndex = updatedDays.indexWhere(
          (WeekDay d) => d.name.toLowerCase() == excludedDay.name.toLowerCase(),
        );

        if (dayIndex >= 0) {
          final List<Period> periodsToAdd = excludedDay.periods
              .where((Period p) => shiftIds.contains(p.id))
              .toList();

          if (periodsToAdd.isNotEmpty) {
            final List<Period> combinedPeriods = <Period>[
              ...updatedDays[dayIndex].periods,
              ...periodsToAdd,
            ]..sort((Period a, Period b) => a.from.compareTo(b.from));

            updatedDays[dayIndex] = updatedDays[dayIndex].copyWith(
              periods: combinedPeriods,
            );
          }
        }
      }

      updatedSpecialistWeekDays[specialistId] = updatedDays;
    }

    // Remove returned shifts from excluded list
    final Map<String, List<WeekDay>> updatedExcludedShifts =
        Map<String, List<WeekDay>>.from(state.excludedSalonShifts);

    if (excludedDays != null) {
      final List<WeekDay> filteredExcluded = excludedDays
          .map((WeekDay day) {
            final List<Period> remainingPeriods = day.periods
                .where((Period p) => !shiftIds.contains(p.id))
                .toList();
            return day.copyWith(periods: remainingPeriods);
          })
          .where((WeekDay day) => day.periods.isNotEmpty)
          .toList();

      if (filteredExcluded.isEmpty) {
        updatedExcludedShifts.remove(specialistId);
      } else {
        updatedExcludedShifts[specialistId] = filteredExcluded;
      }
    }

    emit(
      state.copyWith(
        specialistWeekDays: updatedSpecialistWeekDays,
        excludedSalonShifts: updatedExcludedShifts,
        shiftsToReturn: updatedShiftsToReturn,
      ),
    );
  }

  /// Mark salon shifts as excluded for a specialist (user action).
  /// The actual API call will happen in submitForm where `shiftsToExclude` is read.
  void excludeSalonShifts(String specialistId, List<String> shiftIds) {
    if (shiftIds.isEmpty) {
      return;
    }

    // Update shiftsToExclude
    final Map<String, List<String>> updatedShiftsToExclude =
        Map<String, List<String>>.from(state.shiftsToExclude);
    final List<String> existing =
        updatedShiftsToExclude[specialistId] ?? <String>[];
    updatedShiftsToExclude[specialistId] = <String>{
      ...existing,
      ...shiftIds,
    }.toList();

    // Update excludedSalonShifts map to include these ids for UI
    final Map<String, List<WeekDay>> updatedExcluded =
        Map<String, List<WeekDay>>.from(state.excludedSalonShifts);

    final List<WeekDay> salonDays = state.weekDays;
    final List<WeekDay>? currentDays = state.specialistWeekDays[specialistId];

    if (currentDays != null) {
      // Build excluded days entries from salonDays for these ids
      final Map<String, List<Period>> periodsByDay = <String, List<Period>>{};
      for (final WeekDay sDay in salonDays) {
        final List<Period> matched = sDay.periods
            .where((Period p) => p.id != null && shiftIds.contains(p.id))
            .toList();
        if (matched.isNotEmpty) {
          periodsByDay[sDay.name.toLowerCase()] = matched;
        }
      }

      final List<WeekDay> toAdd = <WeekDay>[];
      periodsByDay.forEach((String dayName, List<Period> periods) {
        toAdd.add(
          WeekDay.fromString(
            dayName: dayName,
            periods: const <String>[],
          ).copyWith(periods: periods, userId: specialistId),
        );
      });

      if (toAdd.isNotEmpty) {
        final List<WeekDay> existingExcluded =
            updatedExcluded[specialistId] ?? <WeekDay>[];
        // Merge by day name
        for (final WeekDay d in toAdd) {
          final int idx = existingExcluded.indexWhere(
            (WeekDay e) => e.name.toLowerCase() == d.name.toLowerCase(),
          );
          if (idx >= 0) {
            final List<Period> merged = <Period>[
              ...existingExcluded[idx].periods,
              ...d.periods,
            ];
            existingExcluded[idx] = existingExcluded[idx].copyWith(
              periods: merged,
            );
          } else {
            existingExcluded.add(d);
          }
        }
        updatedExcluded[specialistId] = existingExcluded;
      }
    }

    // Remove these periods from specialistWeekDays locally so they appear excluded
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);
    final List<WeekDay>? specDays = updatedSpecialistWeekDays[specialistId];
    if (specDays != null) {
      final List<WeekDay> newDays = specDays.map((WeekDay d) {
        final List<Period> kept = d.periods
            .where((Period p) => p.id == null || !shiftIds.contains(p.id))
            .toList();
        return d.copyWith(periods: kept);
      }).toList();
      updatedSpecialistWeekDays[specialistId] = newDays;
    }

    emit(
      state.copyWith(
        excludedSalonShifts: updatedExcluded,
        shiftsToExclude: updatedShiftsToExclude,
        specialistWeekDays: updatedSpecialistWeekDays,
      ),
    );
  }

  /// Reset a specialist's working hours to salon defaults
  /// Mark specialist to be reset to salon defaults
  /// The actual reset API call will happen in submitForm
  void resetSpecialistToSalonDefaults(String specialistId) {
    // Update local state to reflect reset
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    // Clone salon weekDays with isPlaceholder set to true (these are defaults)
    final List<WeekDay> clonedDays = state.weekDays.map((WeekDay day) {
      final List<Period> clearedPeriods = day.periods
          .map((Period p) => p.copyWith(type: PeriodType.salonShift))
          .toList();
      return day.copyWith(periods: clearedPeriods);
    }).toList();

    updatedSpecialistWeekDays[specialistId] = clonedDays;

    // Clear any errors for this specialist
    final Map<String, List<String>> updatedCrossedErrors =
        Map<String, List<String>>.from(state.specialistCrossedErrors);
    final Map<String, List<String>> updatedStartTimeErrors =
        Map<String, List<String>>.from(state.specialistStartTimeErrors);
    final Map<String, List<String>> updatedEqualTimesErrors =
        Map<String, List<String>>.from(state.specialistEqualTimesErrors);
    final Map<String, Set<String>> updatedPeriodErrors =
        Map<String, Set<String>>.from(state.specialistPeriodErrors);

    updatedCrossedErrors.remove(specialistId);
    updatedStartTimeErrors.remove(specialistId);
    updatedEqualTimesErrors.remove(specialistId);
    updatedPeriodErrors.remove(specialistId);

    // Add to reset IDs to be processed in submitForm
    final Set<String> updatedResetIds = Set<String>.from(
      state.resetSpecialistIds,
    )..add(specialistId);

    emit(
      state.copyWith(
        specialistWeekDays: updatedSpecialistWeekDays,
        specialistCrossedErrors: updatedCrossedErrors,
        specialistStartTimeErrors: updatedStartTimeErrors,
        specialistEqualTimesErrors: updatedEqualTimesErrors,
        specialistPeriodErrors: updatedPeriodErrors,
        resetSpecialistIds: updatedResetIds,
      ),
    );
  }

  /// Collects specialist-specific working hours changes.
  /// Returns operations needed: periods to replace, IDs to delete custom shifts, IDs to exclude salon shifts, periods to create, periods to update.
  ({
    List<
      ({
        String excludedShiftId,
        DateTime startTime,
        DateTime endTime,
        bool isOpen,
      })
    >
    periodsToReplace,
    List<String> idsToDeleteCustom,
    List<String> idsToExcludeSalon,
    List<WeekDay> periodsToCreate,
    List<WeekDay> periodsToUpdate,
  })
  _collectSpecialistWorkingHoursChanges({
    required String specialistId,
    required List<WeekDay> currentWeekDays,
    required List<WeekDay>? originalWeekDays,
    required List<WeekDay> salonWeekDays,
  }) {
    final List<
      ({
        String excludedShiftId,
        DateTime startTime,
        DateTime endTime,
        bool isOpen,
      })
    >
    periodsToReplace =
        <
          ({
            DateTime endTime,
            String excludedShiftId,
            DateTime startTime,
            bool isOpen,
          })
        >[];
    final List<String> idsToDeleteCustom = <String>[];
    final List<String> idsToExcludeSalon = <String>[];
    final List<WeekDay> periodsToCreate = <WeekDay>[];
    final List<WeekDay> periodsToUpdate = <WeekDay>[];

    // Build maps for quick lookup
    final Map<String, Period> originalPeriodsById = <String, Period>{};
    final Map<String, List<Period>> salonPeriodsByDay =
        <String, List<Period>>{};

    if (originalWeekDays != null) {
      for (final WeekDay day in originalWeekDays) {
        for (final Period period in day.periods) {
          if (period.id != null && period.id!.isNotEmpty) {
            originalPeriodsById[period.id!] = period;
          }
        }
      }
    }

    // Map salon periods by day name
    for (final WeekDay day in salonWeekDays) {
      salonPeriodsByDay[day.name.toLowerCase()] = day.periods;
    }

    // Collect all salon period ids for quick lookup (to detect removed salon periods)
    final Set<String> salonPeriodIds = <String>{};
    for (final WeekDay sDay in salonWeekDays) {
      for (final Period p in sDay.periods) {
        if (p.id != null && p.id!.isNotEmpty) {
          salonPeriodIds.add(p.id!);
        }
      }
    }

    // Collect current specialist period IDs
    final Set<String> currentIds = <String>{};
    for (final WeekDay day in currentWeekDays) {
      for (final Period period in day.periods) {
        if (period.type != PeriodType.salonShift &&
            period.id != null &&
            period.id!.isNotEmpty) {
          currentIds.add(period.id!);
        }
      }
    }

    // Find deleted periods - separate by type
    // NOTE: Do NOT auto-add salon period IDs to exclusion here. Exclusion
    // must be explicit (user-marked). Only custom user shifts should be
    // collected for deletion automatically when removed.
    for (final String originalId in originalPeriodsById.keys) {
      if (!currentIds.contains(originalId)) {
        final Period originalPeriod = originalPeriodsById[originalId]!;
        if (originalPeriod.type == PeriodType.customUserShift) {
          idsToDeleteCustom.add(originalId);
        }
      }
    }

    // Track which salon period IDs are being handled by replace operations
    final Set<String> replacedSalonPeriodIds = <String>{};
    // Track which custom shift IDs are being handled by update operations
    final Set<String> updatedCustomShiftIds = <String>{};

    // Process current periods to find replaces, excludes, and new periods to create
    for (final WeekDay currentDay in currentWeekDays) {
      final List<Period> salonPeriodsForDay =
          salonPeriodsByDay[currentDay.name.toLowerCase()] ?? <Period>[];
      final List<Period> newCustomPeriods = <Period>[];
      final List<Period> modifiedCustomPeriods = <Period>[];

      for (final Period currentPeriod in currentDay.periods) {
        if (currentPeriod.type == PeriodType.salonShift) {
          continue;
        }

        // Check if this period has no ID - it's a completely new custom period
        if (currentPeriod.id == null || currentPeriod.id!.isEmpty) {
          // New custom period - needs to be created
          newCustomPeriods.add(
            _normalizePeriodToCurrentDay(
              currentPeriod,
            ).copyWith(userId: specialistId, type: PeriodType.customUserShift),
          );
          continue;
        }

        // Check if this is an existing custom user shift that was modified
        final Period? originalPeriod = originalPeriodsById[currentPeriod.id];
        if (originalPeriod != null &&
            originalPeriod.type == PeriodType.customUserShift) {
          // Check if times were modified
          final bool timesDiffer =
              originalPeriod.from.hour != currentPeriod.from.hour ||
              originalPeriod.from.minute != currentPeriod.from.minute ||
              originalPeriod.to.hour != currentPeriod.to.hour ||
              originalPeriod.to.minute != currentPeriod.to.minute;

          if (timesDiffer) {
            // Modified custom shift - this is an UPDATE operation
            modifiedCustomPeriods.add(
              _normalizePeriodToCurrentDay(currentPeriod).copyWith(
                userId: specialistId,
                type: PeriodType.customUserShift,
              ),
            );
            // Track this custom shift as being handled by update
            updatedCustomShiftIds.add(currentPeriod.id!);
          }
          continue;
        }

        // Check if this period's ID matches a salon period
        final Period? matchingSalonPeriod = salonPeriodsForDay
            .cast<Period?>()
            .firstWhere(
              (Period? p) => p?.id == currentPeriod.id,
              orElse: () => null,
            );

        if (matchingSalonPeriod != null) {
          // This period has a salon ID - check if times were modified
          final bool timesDiffer =
              matchingSalonPeriod.from.hour != currentPeriod.from.hour ||
              matchingSalonPeriod.from.minute != currentPeriod.from.minute ||
              matchingSalonPeriod.to.hour != currentPeriod.to.hour ||
              matchingSalonPeriod.to.minute != currentPeriod.to.minute;

          if (timesDiffer) {
            // Modified salon period - this is a REPLACE operation
            periodsToReplace.add((
              excludedShiftId: currentPeriod.id!,
              startTime: currentPeriod.from,
              endTime: currentPeriod.to,
              isOpen: currentDay.isOpen,
            ));
            // Track this salon period as being handled by replace
            replacedSalonPeriodIds.add(currentPeriod.id!);
          }
          // else: times match salon - no action needed
        }
      }

      // Add day with new custom periods to create list
      if (newCustomPeriods.isNotEmpty) {
        periodsToCreate.add(
          currentDay.copyWith(userId: specialistId, periods: newCustomPeriods),
        );
      }

      // Add day with modified custom periods to update list
      if (modifiedCustomPeriods.isNotEmpty) {
        periodsToUpdate.add(
          currentDay.copyWith(
            userId: specialistId,
            periods: modifiedCustomPeriods,
          ),
        );
      }

      // NOTE: Do not auto-detect excluded salon periods here.
      // Exclusion must be explicit: only include IDs that the user marked
      // for return/exclusion (tracked in `state.shiftsToReturn`). We'll
      // collect exclusions after processing all days to avoid duplicates
      // and to keep replace/update precedence.
    }

    // Collect explicit excludes only (user-marked). We track excludes in
    // `shiftsToExclude` map (user-selected salon shifts to exclude).
    // Remove any IDs that are currently handled by replace operations to avoid conflicts.
    final List<String> explicitExcludes =
        state.shiftsToExclude[specialistId] ?? <String>[];
    for (final String id in explicitExcludes) {
      if (!replacedSalonPeriodIds.contains(id)) {
        idsToExcludeSalon.add(id);
      }
    }

    return (
      periodsToReplace: periodsToReplace,
      idsToDeleteCustom: idsToDeleteCustom,
      idsToExcludeSalon: idsToExcludeSalon,
      periodsToCreate: periodsToCreate,
      periodsToUpdate: periodsToUpdate,
    );
  }

  /// Save working hours for a specific specialist
  /// - [skipStatusEmit] if true, will not emit loading/success/failure status (used when called from submitForm)
  Future<Either<String, void>> saveSpecialistWorkingHours(
    String specialistId, {
    bool skipStatusEmit = false,
  }) async {
    final List<WeekDay>? currentDays = state.specialistWeekDays[specialistId];
    if (currentDays == null) {
      return const Left<String, void>('Specialist working hours not found');
    }

    // Check if there are changes
    final List<WeekDay>? originalDays =
        state.originalSpecialistWeekDays[specialistId];
    final bool hasChanges = _hasWorkingHoursChanges(
      currentDays,
      originalDays ?? <WeekDay>[],
    );

    final bool hasPendingOps =
        (state.shiftsToReplace[specialistId]?.isNotEmpty ?? false) ||
        (state.shiftsToExclude[specialistId]?.isNotEmpty ?? false) ||
        (state.shiftsToReturn[specialistId]?.isNotEmpty ?? false);

    if (!hasChanges &&
        !hasPendingOps &&
        !state.resetSpecialistIds.contains(specialistId)) {
      return const Left<String, void>(AppStrings.noChanges);
    }

    if (!skipStatusEmit) {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
    }

    // Validate specialist working hours
    final Map<String, dynamic> validationResult = _performValidation(
      currentDays,
    );

    final List<String> crossedPeriods =
        validationResult['crossedPeriods'] as List<String>;
    final List<String> startTimeErrorPeriods =
        validationResult['startTimeErrors'] as List<String>;
    final List<String> equalTimesPeriods =
        validationResult['equalTimesErrors'] as List<String>;
    final Set<String> specificPeriodErrors =
        validationResult['specificPeriodErrors'] as Set<String>;

    if (crossedPeriods.isNotEmpty ||
        startTimeErrorPeriods.isNotEmpty ||
        equalTimesPeriods.isNotEmpty) {
      // Update specialist-specific errors
      final Map<String, List<String>> updatedCrossedErrors =
          Map<String, List<String>>.from(state.specialistCrossedErrors);
      final Map<String, List<String>> updatedStartTimeErrors =
          Map<String, List<String>>.from(state.specialistStartTimeErrors);
      final Map<String, List<String>> updatedEqualTimesErrors =
          Map<String, List<String>>.from(state.specialistEqualTimesErrors);
      final Map<String, Set<String>> updatedPeriodErrors =
          Map<String, Set<String>>.from(state.specialistPeriodErrors);

      updatedCrossedErrors[specialistId] = crossedPeriods;
      updatedStartTimeErrors[specialistId] = startTimeErrorPeriods;
      updatedEqualTimesErrors[specialistId] = equalTimesPeriods;
      updatedPeriodErrors[specialistId] = specificPeriodErrors;

      if (!skipStatusEmit) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            specialistCrossedErrors: updatedCrossedErrors,
            specialistStartTimeErrors: updatedStartTimeErrors,
            specialistEqualTimesErrors: updatedEqualTimesErrors,
            specialistPeriodErrors: updatedPeriodErrors,
          ),
        );
      }

      String errorMessage;
      if (equalTimesPeriods.isNotEmpty) {
        errorMessage = LocaleKeys.periods_equal_time_error.tr();
      } else if (startTimeErrorPeriods.isNotEmpty) {
        errorMessage = LocaleKeys.there_is_work_shift_has_finish_time.tr();
      } else {
        errorMessage = LocaleKeys.there_are_crossed_time_slots.tr();
      }

      return Left<String, void>(errorMessage);
    }

    try {
      // Handle reset operation if this specialist is marked for reset
      if (state.resetSpecialistIds.contains(specialistId)) {
        final Either<ApiException, void> resetResult = await _salonRepository
            .resetUserWorkingHours(specialistId);

        if (resetResult.isLeft()) {
          final String errorMsg = resetResult.fold(
            (ApiException l) => l.message,
            (r) => '',
          );
          if (!skipStatusEmit) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
          }
          return Left<String, void>(errorMsg);
        }
      }

      // Handle return shifts operation if this specialist has shifts to return
      final List<String>? shiftsToReturn = state.shiftsToReturn[specialistId];
      if (shiftsToReturn != null && shiftsToReturn.isNotEmpty) {
        final Either<ApiException, void> returnResult = await _salonRepository
            .returnSalonShift(specialistId, shiftsToReturn);

        if (returnResult.isLeft()) {
          final String errorMsg = returnResult.fold(
            (ApiException l) => l.message,
            (r) => '',
          );
          if (!skipStatusEmit) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
          }
          return Left<String, void>(errorMsg);
        }
      }

      // Collect specialist-specific operations
      final ({
        List<String> idsToDeleteCustom,
        List<String> idsToExcludeSalon,
        List<WeekDay> periodsToCreate,
        List<
          ({
            DateTime endTime,
            String excludedShiftId,
            DateTime startTime,
            bool isOpen,
          })
        >
        periodsToReplace,
        List<WeekDay> periodsToUpdate,
      })
      changes = _collectSpecialistWorkingHoursChanges(
        specialistId: specialistId,
        currentWeekDays: currentDays,
        originalWeekDays: originalDays,
        salonWeekDays: state.weekDays,
      );

      // Execute operations in parallel
      final List<Future<Either<ApiException, void>>> operations =
          <Future<Either<ApiException, void>>>[];

      // Delete custom shifts (type: customUserShift)
      if (changes.idsToDeleteCustom.isNotEmpty) {
        operations.add(
          _salonRepository.deleteSpecialistWorkingHours(
            specialistId,
            changes.idsToDeleteCustom,
          ),
        );
      }

      // Create new custom shifts
      if (changes.periodsToCreate.isNotEmpty) {
        operations.add(
          _salonRepository.createWorkingHours(changes.periodsToCreate),
        );
      }

      // Update existing custom shifts
      if (changes.periodsToUpdate.isNotEmpty) {
        operations.add(
          _salonRepository.updateWorkingHours(changes.periodsToUpdate),
        );
      }

      // Exclude salon shifts (type: salonShift or null)
      // Do not schedule excludes for any salon IDs that are going to be
      // replaced (either detected in `changes.periodsToReplace` or queued
      // in `state.shiftsToReplace`). This ensures a replace prevails and
      // avoids sending an exclude when we actually intend to REPLACE the
      // salon shift (e.g., when closing a whole weekday).
      if (changes.idsToExcludeSalon.isNotEmpty) {
        final Set<String> pendingReplaceIds = <String>{};
        // Add replaces detected by collector
        for (final ({
              DateTime endTime,
              String excludedShiftId,
              DateTime startTime,
              bool isOpen,
            })
            r
            in changes.periodsToReplace) {
          pendingReplaceIds.add(r.excludedShiftId);
        }
        // Add replaces queued in state for this specialist
        final List<
          ({
            DateTime endTime,
            String excludedShiftId,
            DateTime startTime,
            bool isOpen,
          })
        >?
        queued = state.shiftsToReplace[specialistId];
        if (queued != null) {
          for (final ({
                DateTime endTime,
                String excludedShiftId,
                DateTime startTime,
                bool isOpen,
              })
              r
              in queued) {
            pendingReplaceIds.add(r.excludedShiftId);
          }
        }

        final List<String> finalExcludes = <String>[];
        for (final String id in changes.idsToExcludeSalon) {
          if (!pendingReplaceIds.contains(id)) {
            finalExcludes.add(id);
          }
        }

        if (finalExcludes.isNotEmpty) {
          operations.add(
            _salonRepository.excludeSpecialistWorkingHours(
              specialistId,
              finalExcludes,
            ),
          );
        }
      }

      // Replace salon shifts with custom times
      final List<
        ({
          DateTime endTime,
          String excludedShiftId,
          DateTime startTime,
          bool isOpen,
        })
      >
      combinedReplaces =
          <
            ({
              DateTime endTime,
              String excludedShiftId,
              DateTime startTime,
              bool isOpen,
            })
          >[];
      combinedReplaces.addAll(changes.periodsToReplace);
      final List<
        ({
          DateTime endTime,
          String excludedShiftId,
          DateTime startTime,
          bool isOpen,
        })
      >?
      pendingReplaces = state.shiftsToReplace[specialistId];
      if (pendingReplaces != null && pendingReplaces.isNotEmpty) {
        final Map<
          String,
          ({
            DateTime endTime,
            String excludedShiftId,
            DateTime startTime,
            bool isOpen,
          })
        >
        byId =
            <
              String,
              ({
                DateTime endTime,
                String excludedShiftId,
                DateTime startTime,
                bool isOpen,
              })
            >{};
        for (final ({
              DateTime endTime,
              String excludedShiftId,
              bool isOpen,
              DateTime startTime,
            })
            r
            in combinedReplaces) {
          byId[r.excludedShiftId] = r;
        }
        for (final ({
              DateTime endTime,
              String excludedShiftId,
              bool isOpen,
              DateTime startTime,
            })
            r
            in pendingReplaces) {
          byId[r.excludedShiftId] = r;
        }
        combinedReplaces
          ..clear()
          ..addAll(byId.values);
      }

      for (final ({
            DateTime endTime,
            String excludedShiftId,
            DateTime startTime,
            bool isOpen,
          })
          replace
          in combinedReplaces) {
        final Either<ApiException, void> replaceResult =
            await _replaceSpecialistWorkingHoursWithRetry(
              specialistId: specialistId,
              excludedShiftId: replace.excludedShiftId,
              startTime: replace.startTime,
              endTime: replace.endTime,
              isOpen: replace.isOpen,
            );

        if (replaceResult.isLeft()) {
          final String errorMsg = replaceResult.fold(
            (ApiException l) => l.message,
            (r) => '',
          );
          if (!skipStatusEmit) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
          }
          return Left<String, void>(errorMsg);
        }
      }

      // Wait for delete/exclude operations
      if (operations.isNotEmpty) {
        final List<Either<ApiException, void>> results = await Future.wait(
          operations,
        );

        // Check for errors
        for (final Either<ApiException, void> result in results) {
          if (result.isLeft()) {
            final String errorMsg = result.fold(
              (ApiException l) => l.message,
              (r) => '',
            );
            if (!skipStatusEmit) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
            }
            return Left<String, void>(errorMsg);
          }
        }
      }

      // Update original to match current after successful save
      final Map<String, List<WeekDay>> updatedOriginalSpecialistWeekDays =
          Map<String, List<WeekDay>>.from(state.originalSpecialistWeekDays);
      updatedOriginalSpecialistWeekDays[specialistId] = currentDays
          .map((WeekDay day) => day.copyWith())
          .toList();

      // Remove from reset IDs since it's been saved
      final Set<String> updatedResetIds = Set<String>.from(
        state.resetSpecialistIds,
      )..remove(specialistId);

      // Remove from shiftsToReturn since it's been saved
      final Map<String, List<String>> updatedShiftsToReturn =
          Map<String, List<String>>.from(state.shiftsToReturn);
      updatedShiftsToReturn.remove(specialistId);

      // Clear any errors for this specialist
      final Map<String, List<String>> updatedCrossedErrors =
          Map<String, List<String>>.from(state.specialistCrossedErrors);
      final Map<String, List<String>> updatedStartTimeErrors =
          Map<String, List<String>>.from(state.specialistStartTimeErrors);
      final Map<String, List<String>> updatedEqualTimesErrors =
          Map<String, List<String>>.from(state.specialistEqualTimesErrors);
      final Map<String, Set<String>> updatedPeriodErrors =
          Map<String, Set<String>>.from(state.specialistPeriodErrors);

      updatedCrossedErrors.remove(specialistId);
      updatedStartTimeErrors.remove(specialistId);
      updatedEqualTimesErrors.remove(specialistId);
      updatedPeriodErrors.remove(specialistId);

      if (!skipStatusEmit) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            originalSpecialistWeekDays: updatedOriginalSpecialistWeekDays,
            specialistCrossedErrors: updatedCrossedErrors,
            specialistStartTimeErrors: updatedStartTimeErrors,
            specialistEqualTimesErrors: updatedEqualTimesErrors,
            specialistPeriodErrors: updatedPeriodErrors,
            resetSpecialistIds: updatedResetIds,
            shiftsToReturn: updatedShiftsToReturn,
          ),
        );
      } else {
        // When skipStatusEmit is true, only update specialist-specific state without requestStatus
        emit(
          state.copyWith(
            originalSpecialistWeekDays: updatedOriginalSpecialistWeekDays,
            specialistCrossedErrors: updatedCrossedErrors,
            specialistStartTimeErrors: updatedStartTimeErrors,
            specialistEqualTimesErrors: updatedEqualTimesErrors,
            specialistPeriodErrors: updatedPeriodErrors,
            resetSpecialistIds: updatedResetIds,
            shiftsToReturn: updatedShiftsToReturn,
          ),
        );
      }

      return const Right<String, void>(null);
    } catch (error) {
      if (!skipStatusEmit) {
        emit(state.copyWith(requestStatus: RequestStatus.failure));
      }
      return Left<String, void>(error.toString());
    }
  }

  /// Change day status (open/closed) for a specific specialist
  Future<void> changeSpecialistDayStatus(
    String specialistId,
    int dayIndex,
    bool isOpen,
  ) async {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null || dayIndex >= days.length) {
      return;
    }

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);

    // For salon shifts: mark them as excluded for this specialist.
    // For custom user shifts: call SalonRepository.updateWorkingHours
    // to update the existing shift status immediately.
    final WeekDay currentDay = updatedDays[dayIndex];
    final WeekDay salonDay = state.weekDays.length > dayIndex
        ? state.weekDays[dayIndex]
        : WeekDay(
            index: currentDay.index,
            name: currentDay.name,
            isOpen: currentDay.isOpen,
            periods: <Period>[],
          );

    // Build lists of salon shift ids to exclude and custom user shifts
    // to be updated via the repository.
    final List<String> salonShiftIdsToExclude = <String>[];
    final List<Period> customUserShiftsToUpdate = <Period>[];

    final int maxLen = (currentDay.periods.length > salonDay.periods.length)
        ? currentDay.periods.length
        : salonDay.periods.length;

    for (int i = 0; i < maxLen; i++) {
      Period? specPeriod = i < currentDay.periods.length
          ? currentDay.periods[i]
          : null;
      Period? salonPeriod = i < salonDay.periods.length
          ? salonDay.periods[i]
          : null;

      // Decide which kind of shift this is.
      final Period? realSpecPeriod = specPeriod;
      final Period? realSalonPeriod = salonPeriod;

      // If either period is explicitly a salon shift, treat it as salonShift
      final bool isSalonShift =
          (realSpecPeriod?.type == PeriodType.salonShift) ||
          (realSalonPeriod?.type == PeriodType.salonShift);

      if (isSalonShift) {
        final String? shiftId = realSalonPeriod?.id ?? realSpecPeriod?.id;
        if (shiftId != null && shiftId.isNotEmpty) {
          salonShiftIdsToExclude.add(shiftId);
        }
        continue;
      }

      // If it's a custom user shift, collect it for an update call.
      final bool isCustom =
          (realSpecPeriod?.type == PeriodType.customUserShift) ||
          (realSalonPeriod?.type == PeriodType.customUserShift);
      if (isCustom) {
        final Period? p = realSpecPeriod ?? realSalonPeriod;
        if (p != null) {
          customUserShiftsToUpdate.add(p);
        }
      }
    }

    // Update shiftsToExclude map by adding new salon shift excludes.
    final Map<String, List<String>> updatedShiftsToExclude =
        Map<String, List<String>>.from(state.shiftsToExclude);
    if (salonShiftIdsToExclude.isNotEmpty) {
      final List<String> existing =
          updatedShiftsToExclude[specialistId] ?? <String>[];
      final Set<String> merged = <String>{
        ...existing,
        ...salonShiftIdsToExclude,
      };
      updatedShiftsToExclude[specialistId] = merged.toList();
    }

    // If there are custom user shifts, queue them to be updated during submitForm
    final Map<String, List<WeekDay>> updatedCustomShiftsToUpdate =
        Map<String, List<WeekDay>>.from(state.customShiftsToUpdate);
    if (customUserShiftsToUpdate.isNotEmpty) {
      final WeekDay payloadDay = WeekDay(
        index: currentDay.index,
        name: currentDay.name,
        isOpen: isOpen,
        periods: customUserShiftsToUpdate,
      );
      final List<WeekDay> existing =
          updatedCustomShiftsToUpdate[specialistId] ?? <WeekDay>[];
      final List<WeekDay> merged =
          existing.where((WeekDay d) => d.index != payloadDay.index).toList()
            ..add(payloadDay);
      updatedCustomShiftsToUpdate[specialistId] = merged;
    }

    // Apply updated day and emit with updated exclude map
    updatedDays[dayIndex] = currentDay.copyWith(isOpen: isOpen);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(
      state.copyWith(
        specialistWeekDays: updatedSpecialistWeekDays,
        shiftsToExclude: updatedShiftsToExclude,
        customShiftsToUpdate: updatedCustomShiftsToUpdate,
      ),
    );
  }

  /// Add a period to a specific day for a specialist
  String? addSpecialistPeriod(String specialistId, int dayIndex) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null || dayIndex >= days.length) {
      return null;
    }

    final WeekDay weekDay = days[dayIndex];
    final DateTime now = DateTime.now();
    final int dayOffset = dayIndex - now.weekday;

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

    // New period is always real (not placeholder)
    final Period newPeriod = Period(
      from: fromTime,
      to: toTime,
      type: PeriodType.customUserShift,
    );

    // Convert all existing placeholder periods to real when adding new period
    final List<Period> updatedPeriods =
        weekDay.periods
            .map(
              (Period p) => p.type == PeriodType.salonShift
                  ? p.copyWith(type: PeriodType.customUserShift)
                  : p,
            )
            .toList()
          ..add(newPeriod);

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    // Mark day as non-placeholder when edited
    updatedDays[dayIndex] = weekDay.copyWith(periods: updatedPeriods);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));

    // Validate the updated week day
    _validateSpecialistWeekDay(specialistId, updatedDays[dayIndex], dayIndex);

    return null;
  }

  /// Remove a period from a specific day for a specialist
  void removeSpecialistPeriod(
    String specialistId,
    int dayIndex,
    int periodIndex,
  ) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null || dayIndex >= days.length) {
      return;
    }

    final WeekDay weekDay = days[dayIndex];
    if (periodIndex >= weekDay.periods.length) {
      return;
    }

    // Convert remaining placeholder periods to real when removing
    final List<Period> updatedPeriods = List<Period>.from(weekDay.periods);
    updatedPeriods.removeAt(periodIndex);
    final List<Period> realPeriods = updatedPeriods
        .map(
          (Period p) => p.type == PeriodType.salonShift
              ? p.copyWith(type: PeriodType.customUserShift)
              : p,
        )
        .toList();

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    // Mark day as non-placeholder when edited
    updatedDays[dayIndex] = weekDay.copyWith(periods: realPeriods);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));

    // Validate the updated week day
    _validateSpecialistWeekDay(specialistId, updatedDays[dayIndex], dayIndex);
  }

  /// Remove or reset a specialist's single period.
  /// If the period is a custom user shift, replace it with the salon shift
  /// for the same day/index; otherwise remove the period.
  void removeOrResetSpecialistPeriod(
    String specialistId,
    int dayIndex,
    int periodIndex,
  ) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null || dayIndex >= days.length) {
      return;
    }

    final WeekDay weekDay = days[dayIndex];
    if (periodIndex >= weekDay.periods.length) {
      return;
    }

    final List<Period> updatedPeriods = List<Period>.from(weekDay.periods);
    final Period target = updatedPeriods[periodIndex];

    logger.i('Attempting to remove/reset period\n$target');

    // If custom user shift -> replace with salon shift for same day/index
    if (target.type?.isCustomUserShift ?? false) {
      // Find salon period for the day at same index
      final WeekDay salonDay = state.weekDays[dayIndex];
      if (salonDay.periods.length > periodIndex) {
        final Period salonPeriod = salonDay.periods[periodIndex];
        updatedPeriods[periodIndex] = salonPeriod.copyWith(
          type: PeriodType.salonShift,
        );
        logger.i(
          'Resetting custom period at index $periodIndex for specialist $specialistId on day ${weekDay.name} to salon period',
        );
      } else {
        // No salon period at this index, fallback to removal
        updatedPeriods.removeAt(periodIndex);

        logger.i(
          'No salon period found at index $periodIndex for day ${salonDay.name}, removing period instead',
        );
      }
    } else {
      // Non-custom shift -> remove
      updatedPeriods.removeAt(periodIndex);

      logger.i(
        'Removing non-custom period at index $periodIndex for specialist $specialistId on day ${weekDay.name}',
      );
    }

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    // Mark day as non-placeholder when edited
    updatedDays[dayIndex] = weekDay.copyWith(periods: updatedPeriods);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));

    // Validate the updated week day
    _validateSpecialistWeekDay(specialistId, updatedDays[dayIndex], dayIndex);
  }

  /// Reset a single specialist day back to salon defaults.
  /// - Restores all salon shifts for that day.
  /// - Removes custom user shifts for that day.
  /// - Marks previously-excluded salon shifts for return (server-side) if present.
  void resetSpecialistDayToSalonDefaults(String specialistId, int dayIndex) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);
    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null ||
        dayIndex >= days.length ||
        dayIndex >= state.weekDays.length) {
      return;
    }

    final WeekDay salonDay = state.weekDays[dayIndex];

    // Mark excluded salon shifts for this day to be returned on submit
    final List<WeekDay>? excludedDays = state.excludedSalonShifts[specialistId];
    final List<String> idsToReturnForDay = <String>[];
    if (excludedDays != null) {
      try {
        final WeekDay excludedDay = excludedDays.firstWhere(
          (WeekDay d) => d.name.toLowerCase() == salonDay.name.toLowerCase(),
        );
        for (final Period p in excludedDay.periods) {
          if (p.id != null && p.id!.isNotEmpty) {
            idsToReturnForDay.add(p.id!);
          }
        }
      } catch (_) {
        // ignore not found
      }
    }

    // Update shiftsToReturn map
    final Map<String, List<String>> updatedShiftsToReturn =
        Map<String, List<String>>.from(state.shiftsToReturn);
    if (idsToReturnForDay.isNotEmpty) {
      final List<String> existing =
          updatedShiftsToReturn[specialistId] ?? <String>[];
      updatedShiftsToReturn[specialistId] = <String>{
        ...existing,
        ...idsToReturnForDay,
      }.toList();
    }

    // Update excludedSalonShifts map (remove returned ids for this day)
    final Map<String, List<WeekDay>> updatedExcludedShifts =
        Map<String, List<WeekDay>>.from(state.excludedSalonShifts);
    if (excludedDays != null && idsToReturnForDay.isNotEmpty) {
      final List<WeekDay> newExcludedDays = excludedDays
          .map((WeekDay d) {
            if (d.name.toLowerCase() != salonDay.name.toLowerCase()) {
              return d;
            }
            final List<Period> kept = d.periods
                .where(
                  (Period p) =>
                      p.id == null || !idsToReturnForDay.contains(p.id),
                )
                .toList();
            return d.copyWith(periods: kept);
          })
          .where((WeekDay d) => d.periods.isNotEmpty)
          .toList();
      if (newExcludedDays.isEmpty) {
        updatedExcludedShifts.remove(specialistId);
      } else {
        updatedExcludedShifts[specialistId] = newExcludedDays;
      }
    }

    // Restore salon periods for the day (as salonShift)
    final List<Period> restoredPeriods = salonDay.periods
        .map((Period p) => p.copyWith(type: PeriodType.salonShift))
        .toList();

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    updatedDays[dayIndex] = updatedDays[dayIndex].copyWith(
      isOpen: salonDay.isOpen,
      periods: restoredPeriods,
    );
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(
      state.copyWith(
        specialistWeekDays: updatedSpecialistWeekDays,
        excludedSalonShifts: updatedExcludedShifts,
        shiftsToReturn: updatedShiftsToReturn,
      ),
    );

    _validateSpecialistWeekDay(specialistId, updatedDays[dayIndex], dayIndex);
  }

  /// Set time for a period for a specialist
  void setSpecialistTime({
    required String specialistId,
    required int dayIndex,
    required int periodIndex,
    required DateTime time,
    required bool isFrom,
  }) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null || dayIndex >= days.length) {
      return;
    }

    final WeekDay weekDay = days[dayIndex];
    final List<Period> periods = List<Period>.from(weekDay.periods);

    if (periodIndex >= periods.length) {
      return;
    }

    // Update only the selected period's time, preserving its original date
    final Period target = periods[periodIndex];
    final DateTime pickedDateTime = isFrom
        ? DateTime(
            target.from.year,
            target.from.month,
            target.from.day,
            time.hour,
            time.minute,
          )
        : DateTime(
            target.to.year,
            target.to.month,
            target.to.day,
            time.hour,
            time.minute,
          );

    final Period newPeriod = isFrom
        ? target.copyWith(
            from: pickedDateTime,
            type: PeriodType.customUserShift,
          )
        : target.copyWith(to: pickedDateTime, type: PeriodType.customUserShift);

    periods[periodIndex] = newPeriod;

    // Convert placeholders to real when editing, without changing dates
    final List<Period> realPeriods = periods
        .map(
          (Period p) => p.type == PeriodType.salonShift
              ? p.copyWith(type: PeriodType.customUserShift)
              : p,
        )
        .toList();

    // Sort periods by start time
    realPeriods.sort((Period a, Period b) => a.from.compareTo(b.from));

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    // Mark day as non-placeholder when edited
    updatedDays[dayIndex] = weekDay.copyWith(periods: realPeriods);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));

    // Validate the updated week day
    _validateSpecialistWeekDay(specialistId, updatedDays[dayIndex], dayIndex);
  }

  /// Replace specialist working hours with retry on 422 error
  /// Returns the result of the replace operation
  /// On 422 error, emits state with showForceUpdateDialog flag
  Future<Either<ApiException, void>> _replaceSpecialistWorkingHoursWithRetry({
    required String specialistId,
    required String excludedShiftId,
    required DateTime startTime,
    required DateTime endTime,
    required bool isOpen,
    bool forceUpdate = false,
  }) async {
    final Either<ApiException, void> result = await _salonRepository
        .replaceSpecialistWorkingHours(
          userId: specialistId,
          excludedShiftId: excludedShiftId,
          startTime: startTime,
          endTime: endTime,
          isOpen: isOpen,
          forceUpdate: forceUpdate,
        );

    return result.fold((ApiException error) {
      logger.e(
        'Error replacing specialist working hours: ${error.statusNumber} - ${error.statusCode}',
      );
      // Check if it's a 409 validation error (shift time exceeds salon boundaries)
      if (error.statusNumber == 409 && !forceUpdate) {
        // Emit state with pending retry data for UI to show confirmation dialog
        emit(
          state.copyWith(
            pendingForceUpdateData: _PendingForceUpdateData(
              specialistId: specialistId,
              excludedShiftId: excludedShiftId,
              startTime: startTime,
              endTime: endTime,
            ),
          ),
        );
      }
      return Left<ApiException, void>(error);
    }, (void success) => Right<ApiException, void>(success));
  }

  /// Retry the pending force update after user confirmation
  /// This updates the salon's working hours to accommodate the specialist's shift
  Future<Either<String, void>> retryForceUpdateWorkingHours(
    String specialistId,
  ) async {
    final _PendingForceUpdateData? pendingData = state.pendingForceUpdateData;

    if (pendingData == null) {
      return const Left<String, void>('No pending force update');
    }

    // Clear pending data
    emit(state.copyWith(clearPendingForceUpdateData: true));

    // Find which salon day needs to be updated based on the specialist's shift
    final List<WeekDay> updatedSalonWeekDays = state.weekDays.map((
      WeekDay day,
    ) {
      // Find if any period needs to be adjusted
      bool dayNeedsUpdate = false;
      final List<Period> updatedPeriods = day.periods.map((Period period) {
        if (period.id == pendingData.excludedShiftId) {
          dayNeedsUpdate = true;
          // Expand the salon shift to cover the specialist's shift
          final DateTime newStart = period.from.isBefore(pendingData.startTime)
              ? period.from
              : pendingData.startTime;
          final DateTime newEnd = period.to.isAfter(pendingData.endTime)
              ? period.to
              : pendingData.endTime;
          return period.copyWith(from: newStart, to: newEnd);
        }
        return period;
      }).toList();

      return dayNeedsUpdate ? day.copyWith(periods: updatedPeriods) : day;
    }).toList();

    // Update state with new salon hours
    emit(state.copyWith(weekDays: updatedSalonWeekDays));

    // Now save both salon and specialist working hours
    return await submitForm();
  }

  /// Cancel the pending force update
  void cancelForceUpdate() {
    emit(state.copyWith(clearPendingForceUpdateData: true));
  }

  /// Validate a specialist's week day and update errors
  void _validateSpecialistWeekDay(
    String specialistId,
    WeekDay weekDay,
    int dayIndex,
  ) {
    final List<WeekDay>? days = state.specialistWeekDays[specialistId];
    if (days == null) {
      return;
    }

    final Map<String, dynamic> validationResult = _performValidation(days);

    final List<String> crossedPeriods =
        validationResult['crossedPeriods'] as List<String>;
    final List<String> startTimeErrorPeriods =
        validationResult['startTimeErrors'] as List<String>;
    final List<String> equalTimesPeriods =
        validationResult['equalTimesErrors'] as List<String>;
    final Set<String> specificPeriodErrors =
        validationResult['specificPeriodErrors'] as Set<String>;

    final Map<String, List<String>> updatedCrossedErrors =
        Map<String, List<String>>.from(state.specialistCrossedErrors);
    final Map<String, List<String>> updatedStartTimeErrors =
        Map<String, List<String>>.from(state.specialistStartTimeErrors);
    final Map<String, List<String>> updatedEqualTimesErrors =
        Map<String, List<String>>.from(state.specialistEqualTimesErrors);
    final Map<String, Set<String>> updatedPeriodErrors =
        Map<String, Set<String>>.from(state.specialistPeriodErrors);

    if (crossedPeriods.isEmpty) {
      updatedCrossedErrors.remove(specialistId);
    } else {
      updatedCrossedErrors[specialistId] = crossedPeriods;
    }

    if (startTimeErrorPeriods.isEmpty) {
      updatedStartTimeErrors.remove(specialistId);
    } else {
      updatedStartTimeErrors[specialistId] = startTimeErrorPeriods;
    }

    if (equalTimesPeriods.isEmpty) {
      updatedEqualTimesErrors.remove(specialistId);
    } else {
      updatedEqualTimesErrors[specialistId] = equalTimesPeriods;
    }

    if (specificPeriodErrors.isEmpty) {
      updatedPeriodErrors.remove(specialistId);
    } else {
      updatedPeriodErrors[specialistId] = specificPeriodErrors;
    }

    emit(
      state.copyWith(
        specialistCrossedErrors: updatedCrossedErrors,
        specialistStartTimeErrors: updatedStartTimeErrors,
        specialistEqualTimesErrors: updatedEqualTimesErrors,
        specialistPeriodErrors: updatedPeriodErrors,
      ),
    );
  }
}
