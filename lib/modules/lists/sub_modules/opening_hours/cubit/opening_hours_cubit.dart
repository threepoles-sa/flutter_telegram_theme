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
import 'package:salon_template/utilities/date_time_utils.dart'
    as LocalDateTimeUtils;
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/utilities/date_time_utils.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/cubit_x.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'opening_hours_state.dart';

/// Data class to hold pending force update information for specialist working hours
class _PendingForceUpdateData {
  final String specialistId;
  final int dayIndex;
  final String? excludedShiftId;
  final List<Period> customShifts;

  const _PendingForceUpdateData({
    required this.specialistId,
    required this.dayIndex,
    required this.customShifts,
    this.excludedShiftId,
  });
}

/// Data class to hold pending force update information for salon working hours
class _PendingSalonForceUpdateData {
  final List<WeekDay> periodsToUpdate;

  const _PendingSalonForceUpdateData({required this.periodsToUpdate});
}

class OpeningHoursCubit extends Cubit<OpeningHoursState> {
  static const String _localShiftIdPrefix = 'local_shift_';

  String _generateLocalShiftId() {
    // A stable client-side id to reference unsaved salon shifts (e.g. for exclude)
    // before the server assigns a real id.
    return '$_localShiftIdPrefix${DateTime.now().microsecondsSinceEpoch}';
  }

  bool _isLocalShiftId(String id) => id.startsWith(_localShiftIdPrefix);

  void _debugAssertNoLocalShiftIds(
    Iterable<String> ids, {
    required String context,
  }) {
    assert(() {
      final List<String> badIds = ids.where(_isLocalShiftId).toList();
      if (badIds.isNotEmpty) {
        logger.e('Local shift IDs leaked into $context: $badIds');
      }
      return badIds.isEmpty;
    }(), 'Local shift IDs leaked into $context');
  }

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
           shiftsToReplaceWithoutExcluded:
               const <
                 String,
                 List<({int dayIndex, List<Period> customShifts, bool isOpen})>
               >{},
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
        final List<WeekDay> normalizedSalonWeekDays = salonWeekDays
            .map(
              (WeekDay day) => day.copyWith(
                periods: day.periods
                    .map((Period p) => p.copyWith(type: PeriodType.salonShift))
                    .toList(),
              ),
            )
            .toList();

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
    final DateTime now =
        LocalDateTimeUtils.DateTimeUtils.getCurrentTimeInSalonTimezone();
    final tz.Location salonLocation = now is tz.TZDateTime
        ? now.location
        : tz.UTC;
    final int todayIndex =
        LocalDateTimeUtils.DateTimeUtils.getCurrentWeekDayIndexInSalonTime();
    final int dayOffset = index - todayIndex;

    final DateTime anchorDate = tz.TZDateTime(
      salonLocation,
      now.year,
      now.month,
      now.day + dayOffset,
    );

    final DateTime maxTime = tz.TZDateTime(
      salonLocation,
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
      23,
      59,
    );

    // Check if the last period ends at 11:59 PM
    if (weekDay.periods.isNotEmpty) {
      final int latestEnd = weekDay.periods
          .map((Period p) => _minutesOfDay(p.to))
          .reduce((int a, int b) => a > b ? a : b);
      if (latestEnd == (23 * 60 + 59)) {
        return LocaleKeys.cannot_add_period_after_midnight.tr();
      }
    }

    final DateTime fromTime;
    if (weekDay.periods.isEmpty) {
      fromTime = tz.TZDateTime(
        salonLocation,
        anchorDate.year,
        anchorDate.month,
        anchorDate.day,
        now.hour,
        now.minute,
      );
    } else {
      final Period lastByEnd = weekDay.periods.reduce(
        (Period a, Period b) =>
            _minutesOfDay(a.to) >= _minutesOfDay(b.to) ? a : b,
      );
      fromTime = tz.TZDateTime(
        salonLocation,
        anchorDate.year,
        anchorDate.month,
        anchorDate.day,
        lastByEnd.to.hour,
        lastByEnd.to.minute,
      ).add(const Duration(hours: 1));
    }

    // If the start time is after maxTime (crossed midnight), don't add
    if (fromTime.isAfter(maxTime)) {
      return LocaleKeys.cannot_add_period_after_midnight.tr();
    }

    final DateTime toTime =
        fromTime.add(const Duration(hours: 1)).isAfter(maxTime)
        ? maxTime
        : fromTime.add(const Duration(hours: 1));

    // Create a new period with a stable local ID.
    // We must be able to reference newly-added salon shifts (before submit)
    // from specialist screens (exclude/return). This local ID will be stripped
    // before sending create payloads to the API.
    final Period newPeriod = Period(
      id: _generateLocalShiftId(),
      from: fromTime,
      to: toTime,
    );

    final List<Period> updatedPeriods = List<Period>.from(weekDay.periods)
      ..add(newPeriod);

    // Update all dates in periods to keep them fresh
    for (int i = 0; i < updatedPeriods.length; i++) {
      final Period period = updatedPeriods[i];
      final DateTime updatedFromTime = tz.TZDateTime(
        salonLocation,
        anchorDate.year,
        anchorDate.month,
        anchorDate.day,
        period.from.hour,
        period.from.minute,
      );
      final DateTime updatedToTime = tz.TZDateTime(
        salonLocation,
        anchorDate.year,
        anchorDate.month,
        anchorDate.day,
        period.to.hour,
        period.to.minute,
      );
      updatedPeriods[i] = period.copyWith(
        from: updatedFromTime,
        to: updatedToTime,
      );
    }

    // Ensure stable ordering by time-of-day (00:00 -> 23:59)
    updatedPeriods.sort((Period a, Period b) {
      final int c = _minutesOfDay(a.from).compareTo(_minutesOfDay(b.from));
      if (c != 0) return c;
      return _minutesOfDay(a.to).compareTo(_minutesOfDay(b.to));
    });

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

    // Align the selected period's date to the correct weekday anchor.
    final DateTime now =
        LocalDateTimeUtils.DateTimeUtils.getCurrentTimeInSalonTimezone();
    final tz.Location salonLocation = now is tz.TZDateTime
        ? now.location
        : tz.UTC;
    final int todayIndex =
        LocalDateTimeUtils.DateTimeUtils.getCurrentWeekDayIndexInSalonTime();
    final int dayOffset = weekDayIndex - todayIndex;
    final DateTime anchorDate = tz.TZDateTime(
      salonLocation,
      now.year,
      now.month,
      now.day + dayOffset,
    );

    // Update only the selected period's time.
    final Period target = periods[periodIndex];
    final DateTime pickedDateTime = tz.TZDateTime(
      salonLocation,
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
      time.hour,
      time.minute,
    );

    final Period newPeriod = isFrom
        ? target.copyWith(from: pickedDateTime)
        : target.copyWith(to: pickedDateTime);

    // Update only the targeted period; do not rewrite other periods' dates.
    periods[periodIndex] = newPeriod;

    // Sort by time-of-day to keep a consistent 00:00->23:59 order.
    periods.sort((Period a, Period b) {
      final int c = _minutesOfDay(a.from).compareTo(_minutesOfDay(b.from));
      if (c != 0) return c;
      return _minutesOfDay(a.to).compareTo(_minutesOfDay(b.to));
    });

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
          (state.shiftsToReturn[specialistId]?.isNotEmpty ?? false) ||
          (state.shiftsToToggle[specialistId]?.isNotEmpty ?? false)) {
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

        final bool hasPendingOps =
            (state.shiftsToReplace[specialistId]?.isNotEmpty ?? false) ||
            (state.shiftsToExclude[specialistId]?.isNotEmpty ?? false) ||
            (state.shiftsToReturn[specialistId]?.isNotEmpty ?? false) ||
            (state.shiftsToToggle[specialistId]?.isNotEmpty ?? false);

        // Include if: (1) it's a retry and this specialist failed, OR
        // (2) it's not a retry and there are changes, pending ops, or a reset.
        final bool shouldInclude = isRetry
            ? state.failedSubmissions.contains(specialistId)
            : (_hasWorkingHoursChanges(
                    currentDays,
                    originalDays ?? <WeekDay>[],
                  ) ||
                  hasPendingOps ||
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

      // Store the ID mapping for all salon creates
      final Map<String, String> allLocalToRealIdMap = <String, String>{};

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
        final Either<String, Map<String, String>> salonResult =
            await _processUserWorkingHours(
              idsToDelete: entry.value.idsToDelete,
              periodsToCreate: entry.value.periodsToCreate,
              periodsToUpdate: entry.value.periodsToUpdate,
            );

        // Capture the ID mapping and convert to Either<String, void> for results
        salonResult.fold(
          (String error) {
            results[entry.key] = Left<String, void>(error);
          },
          (Map<String, String> idMap) {
            allLocalToRealIdMap.addAll(idMap);
            results[entry.key] = const Right<String, void>(null);
          },
        );

        // If salon update fails, stop immediately
        if (salonResult.isLeft()) {
          break;
        }
      }

      // Step 1.5: If we have ID mappings, update specialist operations to use real IDs
      if (allLocalToRealIdMap.isNotEmpty) {
        final Map<String, List<String>> updatedShiftsToExclude =
            Map<String, List<String>>.from(state.shiftsToExclude);
        final Map<
          String,
          List<
            ({
              int dayIndex,
              String excludedShiftId,
              List<Period> customShifts,
              bool isOpen,
            })
          >
        >
        updatedShiftsToReplace =
            Map<
              String,
              List<
                ({
                  int dayIndex,
                  String excludedShiftId,
                  List<Period> customShifts,
                  bool isOpen,
                })
              >
            >.from(state.shiftsToReplace);

        // Update exclude lists: replace local IDs with real IDs
        for (final String specialistId in updatedShiftsToExclude.keys) {
          final List<String> shifts =
              updatedShiftsToExclude[specialistId] ?? <String>[];
          updatedShiftsToExclude[specialistId] = shifts.map((String shiftId) {
            return allLocalToRealIdMap[shiftId] ?? shiftId;
          }).toList();
        }

        // Update replace operations: replace local IDs in excludedShiftId
        for (final String specialistId in updatedShiftsToReplace.keys) {
          final List<
            ({
              int dayIndex,
              String excludedShiftId,
              List<Period> customShifts,
              bool isOpen,
            })
          >
          operations =
              updatedShiftsToReplace[specialistId] ??
              <
                ({
                  int dayIndex,
                  String excludedShiftId,
                  List<Period> customShifts,
                  bool isOpen,
                })
              >[];

          updatedShiftsToReplace[specialistId] = operations.map((
            ({
              List<Period> customShifts,
              int dayIndex,
              String excludedShiftId,
              bool isOpen,
            })
            operation,
          ) {
            final String realShiftId =
                allLocalToRealIdMap[operation.excludedShiftId] ??
                operation.excludedShiftId;
            return (
              dayIndex: operation.dayIndex,
              excludedShiftId: realShiftId,
              customShifts: operation.customShifts,
              isOpen: operation.isOpen,
            );
          }).toList();
        }

        // Update Period IDs in specialist week days: replace local IDs with real IDs
        final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
            Map<String, List<WeekDay>>.from(state.specialistWeekDays);

        for (final String specialistId in updatedSpecialistWeekDays.keys) {
          final List<WeekDay> days = updatedSpecialistWeekDays[specialistId]!;
          final List<WeekDay> updatedDays = days.map((WeekDay day) {
            final List<Period> updatedPeriods = day.periods.map((
              Period period,
            ) {
              // If this period has a local ID that was just created, update it
              if (period.id != null &&
                  allLocalToRealIdMap.containsKey(period.id!)) {
                return period.copyWith(id: allLocalToRealIdMap[period.id!]);
              }
              return period;
            }).toList();

            return day.copyWith(periods: updatedPeriods);
          }).toList();

          updatedSpecialistWeekDays[specialistId] = updatedDays;
        }

        // Also update the salon week days themselves with real IDs
        final List<WeekDay> updatedSalonWeekDays = state.weekDays.map((
          WeekDay day,
        ) {
          final List<Period> updatedPeriods = day.periods.map((Period period) {
            if (period.id != null &&
                allLocalToRealIdMap.containsKey(period.id!)) {
              return period.copyWith(id: allLocalToRealIdMap[period.id!]);
            }
            return period;
          }).toList();

          return day.copyWith(periods: updatedPeriods);
        }).toList();

        // Emit updated state with remapped IDs in all places
        emit(
          state.copyWith(
            weekDays: updatedSalonWeekDays,
            specialistWeekDays: updatedSpecialistWeekDays,
            shiftsToExclude: updatedShiftsToExclude,
            shiftsToReplace: updatedShiftsToReplace,
          ),
        );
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

            final List<WeekDay>? existingOriginalDays =
                refreshedOriginalSpecialistWeekDays[specialistId] ??
                state.originalSpecialistWeekDays[specialistId];

            // Only refresh the "original" snapshot for days that are still
            // pure placeholders. If a day has custom edits, keep its original
            // so that submit can detect and send the specialist operations.
            final List<WeekDay> updatedOriginalDays = <WeekDay>[];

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

                updatedOriginalDays.add(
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

                if (existingOriginalDays != null &&
                    dayIndex < existingOriginalDays.length) {
                  updatedOriginalDays.add(existingOriginalDays[dayIndex]);
                } else {
                  updatedOriginalDays.add(specialistDay.copyWith());
                }
              }
            }

            refreshedSpecialistWeekDays[specialistId] = updatedDays;
            refreshedOriginalSpecialistWeekDays[specialistId] =
                updatedOriginalDays;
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

            // Remove from resetIds and also clear any day-level reset markers
            final Set<String> updatedResetIds = Set<String>.from(
              state.resetSpecialistIds,
            )..remove(specialistId);

            final Map<String, Set<int>> updatedResetDays =
                Map<String, Set<int>>.from(state.resetDaysBySpecialist);
            updatedResetDays.remove(specialistId);

            emit(
              state.copyWith(
                originalSpecialistWeekDays: updatedOriginalSpecialistWeekDays,
                resetSpecialistIds: updatedResetIds,
                resetDaysBySpecialist: updatedResetDays,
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
          shiftsToReturn: const <String, List<String>>{},
          shiftsToReplace:
              const <
                String,
                List<
                  ({
                    int dayIndex,
                    String excludedShiftId,
                    List<Period> customShifts,
                    bool isOpen,
                  })
                >
              >{},
          shiftsToReplaceWithoutExcluded:
              const <
                String,
                List<({int dayIndex, List<Period> customShifts, bool isOpen})>
              >{},
        ),
      );

      // Reload data from backend to ensure periods have server IDs.
      // If this fails, we must surface the error; otherwise flows like
      // create->submit->delete won't be able to send a delete request.
      final Either<String, List<WeekDay>> refreshResult = await init();
      if (refreshResult.isLeft()) {
        return Left<String, void>(
          refreshResult.fold((String l) => l, (List<WeekDay> r) => ''),
        );
      }

      // Update local data after refresh
      final AppServices? appServices = GetIt.I.isRegistered<AppServices>()
          ? GetIt.I<AppServices>()
          : null;

      final Salon? salon = appServices?.salon;
      final List<WeekDay>? originalSalonWeekDays = salon?.weekDays;
      bool updatedSalonSetupProgress = false;

      if (originalSalonWeekDays == null ||
          originalSalonWeekDays.isEmpty ||
          originalSalonWeekDays.expand((WeekDay day) => day.periods).isEmpty) {
        updatedSalonSetupProgress = true;
      }

      if (salon != null && updatedSalonSetupProgress) {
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
                  .customCopyWith(clearId: false, userId: specialistId)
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

  /// Normalizes a period's times to a specific weekday anchor date.
  ///
  /// Use either `weekDay` or `weekDayIndex` to specify which weekday the
  /// period belongs to. If the `to` time is earlier than or equal to the
  /// `from` time, it is treated as crossing midnight and anchored to the
  /// next calendar day.
  Period _normalizePeriodToWeekDay(
    Period period, {
    WeekDay? weekDay,
    int? weekDayIndex,
  }) {
    final DateTime now =
        LocalDateTimeUtils.DateTimeUtils.getCurrentTimeInSalonTimezone();
    final tz.Location salonLocation = now is tz.TZDateTime
        ? now.location
        : tz.UTC;
    final int targetIndex =
        weekDay?.index ??
        weekDayIndex ??
        LocalDateTimeUtils.DateTimeUtils.getCurrentWeekDayIndexInSalonTime();
    final int todayIndex =
        LocalDateTimeUtils.DateTimeUtils.getCurrentWeekDayIndexInSalonTime();
    final int dayOffset = targetIndex - todayIndex;
    final DateTime anchor = tz.TZDateTime(
      salonLocation,
      now.year,
      now.month,
      now.day,
    ).add(Duration(days: dayOffset));

    final DateTime from = tz.TZDateTime(
      salonLocation,
      anchor.year,
      anchor.month,
      anchor.day,
      period.from.hour,
      period.from.minute,
    );

    final int fromM = _minutesOfDay(period.from);
    final int toM = _minutesOfDay(period.to);

    final DateTime toAnchorDay = toM <= fromM
        ? anchor.add(const Duration(days: 1))
        : anchor;

    final DateTime to = tz.TZDateTime(
      salonLocation,
      toAnchorDay.year,
      toAnchorDay.month,
      toAnchorDay.day,
      period.to.hour,
      period.to.minute,
    );

    return period.copyWith(from: from, to: to);
  }

  int _minutesOfDay(DateTime t) => t.hour * 60 + t.minute;

  /// Finds the best salon shift id in the same day to attach a custom shift to.
  ///
  /// Preference order:
  /// 1) A salon shift whose time range contains the custom shift midpoint.
  /// 2) Nearest salon shift by midpoint distance.
  String? _findBestSalonShiftIdForCustom(
    List<Period> salonPeriodsForDay,
    Period customShift,
  ) {
    final List<Period> candidates = salonPeriodsForDay
        .where(
          (Period p) =>
              p.id != null &&
              p.id!.isNotEmpty &&
              (p.type == PeriodType.salonShift || p.type == null),
        )
        .toList();
    if (candidates.isEmpty) {
      return null;
    }

    final int start = _minutesOfDay(customShift.from);
    int end = _minutesOfDay(customShift.to);
    if (end <= start) {
      end += 24 * 60;
    }
    final int mid = ((start + end) / 2).round();

    Period? bestContained;
    for (final Period p in candidates) {
      final int s = _minutesOfDay(p.from);
      int e = _minutesOfDay(p.to);
      if (e <= s) {
        e += 24 * 60;
      }
      if (s <= mid && mid <= e) {
        bestContained = p;
        break;
      }
    }
    if (bestContained != null) {
      return bestContained.id;
    }

    Period best = candidates.first;
    int bestDist = 1 << 30;
    for (final Period p in candidates) {
      final int s = _minutesOfDay(p.from);
      int e = _minutesOfDay(p.to);
      if (e <= s) {
        e += 24 * 60;
      }
      final int pMid = ((s + e) / 2).round();
      final int dist = (pMid - mid).abs();
      if (dist < bestDist) {
        best = p;
        bestDist = dist;
      }
    }
    return best.id;
  }

  /// Ensures the excluded salon shift id exists; otherwise falls back to the
  /// nearest shift in the same day.
  String? _resolveExcludedShiftIdForReplacement({
    required int dayIndex,
    required List<Period> customShifts,
    String? excludedShiftId,
  }) {
    if (excludedShiftId == null) return null;
    if (dayIndex < 0 || dayIndex >= state.weekDays.length) {
      return excludedShiftId;
    }
    final WeekDay salonDay = state.weekDays[dayIndex];
    final bool exists = salonDay.periods.any(
      (Period p) => p.id == excludedShiftId,
    );
    if (exists) {
      return excludedShiftId;
    }

    final Period pivot = customShifts.isNotEmpty
        ? customShifts.first
        : Period(from: DateTime.now(), to: DateTime.now());

    return _findBestSalonShiftIdForCustom(salonDay.periods, pivot);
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
            .map((Period p) => _normalizePeriodToWeekDay(p, weekDay: day))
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

          final bool hasLocalId =
              period.id != null &&
              period.id!.isNotEmpty &&
              _isLocalShiftId(period.id!);
          final bool shouldTreatAsNew =
              (period.id == null || period.id!.isEmpty) ||
              (userId == null && hasLocalId);

          if (shouldTreatAsNew) {
            // New period without ID - needs to be created
            // For salon (userId == null): type should be null (server interprets as salon shift)
            // For specialists: type should be customUserShift
            createPeriods.add(
              _normalizePeriodToWeekDay(period, weekDay: day).copyWith(
                // Keep local client IDs in-memory so we can map them to the
                // real server IDs after create. The repository does not send
                // `id` in the create payload.
                id: period.id,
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
                  _normalizePeriodToWeekDay(period, weekDay: day).copyWith(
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
  /// Returns a map of local IDs to real server IDs for created periods.
  Future<Either<String, Map<String, String>>> _processUserWorkingHours({
    required List<String> idsToDelete,
    required List<WeekDay> periodsToCreate,
    required List<WeekDay> periodsToUpdate,
  }) async {
    final Map<String, String> localToRealIdMap = <String, String>{};

    // Delete first to avoid conflicts
    if (idsToDelete.isNotEmpty) {
      final Either<ApiException, void> deleteResult = await _salonRepository
          .deleteWorkingHours(idsToDelete);
      if (deleteResult.isLeft()) {
        return Left<String, Map<String, String>>(
          deleteResult.fold((ApiException l) => l.message, (r) => ''),
        );
      }
    }

    // Create periods and capture the ID mapping
    if (periodsToCreate.isNotEmpty) {
      final Either<ApiException, List<Period>> createResult =
          await _salonRepository.createWorkingHours(periodsToCreate);
      if (createResult.isLeft()) {
        return Left<String, Map<String, String>>(
          createResult.fold(
            (ApiException l) => l.message,
            (List<Period> r) => '',
          ),
        );
      }

      // Build mapping from local IDs to real IDs
      final List<Period> createdPeriods = createResult.fold(
        (ApiException l) => <Period>[],
        (List<Period> periods) => periods,
      );

      for (final Period createdPeriod in createdPeriods) {
        // Find the original period with a local ID
        for (final WeekDay day in periodsToCreate) {
          for (final Period originalPeriod in day.periods) {
            if (originalPeriod.id != null &&
                _isLocalShiftId(originalPeriod.id!) &&
                originalPeriod.from == createdPeriod.from &&
                originalPeriod.to == createdPeriod.to &&
                createdPeriod.id != null) {
              localToRealIdMap[originalPeriod.id!] = createdPeriod.id!;
              break;
            }
          }
        }
      }
    }

    // Update existing periods
    if (periodsToUpdate.isNotEmpty) {
      final Either<ApiException, void> updateResult =
          await _updateSalonWorkingHoursWithRetry(periodsToUpdate);
      if (updateResult.isLeft()) {
        return Left<String, Map<String, String>>(
          updateResult.fold((ApiException l) => l.message, (r) => ''),
        );
      }
    }

    return Right<String, Map<String, String>>(localToRealIdMap);
  }

  /// Update salon working hours with a retry hook on 409.
  ///
  /// On 409 and when forceUpdate is false, it stores pending data in state so
  /// the UI can show a confirmation sheet and then retry with forceUpdate: true.
  Future<Either<ApiException, void>> _updateSalonWorkingHoursWithRetry(
    List<WeekDay> periodsToUpdate, {
    bool forceUpdate = false,
  }) async {
    final Either<ApiException, void> result = await _salonRepository
        .updateWorkingHours(periodsToUpdate, forceUpdate: forceUpdate);

    return result.fold((ApiException error) {
      logger.e(
        'Error updating salon working hours: ${error.statusNumber} - ${error.statusCode}',
      );

      if (error.statusNumber == 409 && !forceUpdate) {
        emit(
          state.copyWith(
            pendingSalonForceUpdateData: _PendingSalonForceUpdateData(
              periodsToUpdate: periodsToUpdate,
            ),
          ),
        );
      }

      return Left<ApiException, void>(error);
    }, (void success) => Right<ApiException, void>(success));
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
              final List<WeekDay> apiDays = specialistWorkingHours
                  .map(
                    (WeekDay d) => d.copyWith(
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
                    ),
                  )
                  .toList();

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
            final List<Period> combinedPeriods =
                <Period>[...updatedDays[dayIndex].periods, ...periodsToAdd]
                  ..sort((Period a, Period b) {
                    final int c = _minutesOfDay(
                      a.from,
                    ).compareTo(_minutesOfDay(b.from));
                    if (c != 0) return c;
                    return _minutesOfDay(a.to).compareTo(_minutesOfDay(b.to));
                  });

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
        int dayIndex,
        String excludedShiftId,
        List<Period> customShifts,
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
        int dayIndex,
        String excludedShiftId,
        List<Period> customShifts,
        bool isOpen,
      })
    >
    periodsToReplace =
        <
          ({
            int dayIndex,
            String excludedShiftId,
            List<Period> customShifts,
            bool isOpen,
          })
        >[];
    final List<String> idsToDeleteCustom = <String>[];
    final List<String> idsToExcludeSalon = <String>[];
    final List<WeekDay> periodsToCreate = <WeekDay>[];
    final List<WeekDay> periodsToUpdate = <WeekDay>[];

    // Build maps for quick lookup
    final Map<String, Period> originalPeriodsById = <String, Period>{};

    if (originalWeekDays != null) {
      for (final WeekDay day in originalWeekDays) {
        for (final Period period in day.periods) {
          if (period.id != null && period.id!.isNotEmpty) {
            originalPeriodsById[period.id!] = period;
          }
        }
      }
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
    // IMPORTANT: Skip collecting deletes for periods in days that were explicitly
    // reset via the day reset button - those should be handled by resetUserWorkingHours only.
    final Set<int> resetDays =
        state.resetDaysBySpecialist[specialistId] ?? <int>{};
    for (final String originalId in originalPeriodsById.keys) {
      if (!currentIds.contains(originalId)) {
        final Period originalPeriod = originalPeriodsById[originalId]!;
        if (originalPeriod.type == PeriodType.customUserShift) {
          // Find which day this period belongs to
          int? periodDayIndex;
          if (originalWeekDays != null) {
            for (int i = 0; i < originalWeekDays.length; i++) {
              if (originalWeekDays[i].periods.any(
                (Period p) => p.id == originalId,
              )) {
                periodDayIndex = i;
                break;
              }
            }
          }

          // Only add to delete list if this period's day was NOT explicitly reset
          if (periodDayIndex == null || !resetDays.contains(periodDayIndex)) {
            idsToDeleteCustom.add(originalId);
          }
        }
      }
    }

    // Track which salon period IDs are being handled by replace operations
    final Set<String> replacedSalonPeriodIds = <String>{};
    // Track which custom shift IDs are being handled by update operations
    final Set<String> updatedCustomShiftIds = <String>{};

    // Process current periods to find replaces, excludes, and new shifts.
    // New shifts are preferably sent via REPLACE (list payload) by attaching
    // them to a matched salon shift. If no match exists, we attach them to the
    // nearest salon shift in the same day.
    for (final WeekDay currentDay in currentWeekDays) {
      final int dayIndex = currentDay.index;
      final List<Period> salonPeriodsForDay =
          (dayIndex >= 0 && dayIndex < salonWeekDays.length)
          ? salonWeekDays[dayIndex].periods
          : <Period>[];
      // Fallback buckets used only when there are no salon shifts to attach to.
      // In the normal case we prefer REPLACE for specialist edits.
      final List<Period> modifiedCustomPeriodsForUpdateFallback = <Period>[];
      final List<Period> newCustomPeriodsToCreateFallback = <Period>[];

      // Build replace payloads grouped by salon shift id.
      final Map<String, List<Period>> replaceCustomBySalonId =
          <String, List<Period>>{};

      void addReplaceShift(String salonShiftId, Period customShift) {
        final List<Period> list =
            replaceCustomBySalonId[salonShiftId] ?? <Period>[];

        // De-dupe by hour/minute times to avoid duplicate submissions.
        final bool exists = list.any(
          (Period p) =>
              p.from.hour == customShift.from.hour &&
              p.from.minute == customShift.from.minute &&
              p.to.hour == customShift.to.hour &&
              p.to.minute == customShift.to.minute,
        );
        if (!exists) {
          list.add(customShift);
          replaceCustomBySalonId[salonShiftId] = list;
        }
      }

      for (final Period currentPeriod in currentDay.periods) {
        if (currentPeriod.type == PeriodType.salonShift) {
          continue;
        }

        // New custom period: attach to a matched (or nearest) salon shift via REPLACE.
        // If there are no salon shifts in this day, fall back to CREATE.
        if (currentPeriod.id == null || currentPeriod.id!.isEmpty) {
          final Period normalized = _normalizePeriodToWeekDay(
            currentPeriod,
            weekDay: currentDay,
          ).copyWith(userId: specialistId, type: PeriodType.customUserShift);

          final String? targetSalonShiftId = _findBestSalonShiftIdForCustom(
            salonPeriodsForDay,
            normalized,
          );

          if (targetSalonShiftId != null) {
            addReplaceShift(targetSalonShiftId, normalized);
            replacedSalonPeriodIds.add(targetSalonShiftId);
          } else {
            // No salon shift exists to attach to; fall back to CREATE.
            newCustomPeriodsToCreateFallback.add(normalized);
          }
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
            // Prefer REPLACE for specialist edits, even for existing custom shifts.
            // Attach the shift to a best-matching salon shift in the same day.
            final Period normalized = _normalizePeriodToWeekDay(
              currentPeriod,
              weekDay: currentDay,
            ).copyWith(userId: specialistId, type: PeriodType.customUserShift);

            final String? targetSalonShiftId = _findBestSalonShiftIdForCustom(
              salonPeriodsForDay,
              normalized,
            );

            if (targetSalonShiftId != null) {
              addReplaceShift(targetSalonShiftId, normalized);
              replacedSalonPeriodIds.add(targetSalonShiftId);
            } else {
              // If there is no salon shift to attach to, fall back to PATCH by id.
              modifiedCustomPeriodsForUpdateFallback.add(normalized);
              updatedCustomShiftIds.add(currentPeriod.id!);
            }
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
            // Modified salon period - this is a REPLACE operation (list payload)
            final Period normalized = _normalizePeriodToWeekDay(
              currentPeriod,
              weekDay: currentDay,
            ).copyWith(userId: specialistId, type: PeriodType.customUserShift);
            addReplaceShift(currentPeriod.id!, normalized);
            replacedSalonPeriodIds.add(currentPeriod.id!);
          }
          // else: times match salon - no action needed
          continue;
        }

        // No salon match by ID: if this was originally a salon-derived period,
        // attach it to the nearest salon shift in this day.
        if (originalPeriod != null &&
            originalPeriod.type != PeriodType.customUserShift) {
          final Period normalized = _normalizePeriodToWeekDay(
            currentPeriod,
            weekDay: currentDay,
          ).copyWith(userId: specialistId, type: PeriodType.customUserShift);
          final String? targetSalonShiftId = _findBestSalonShiftIdForCustom(
            salonPeriodsForDay,
            normalized,
          );
          if (targetSalonShiftId != null) {
            addReplaceShift(targetSalonShiftId, normalized);
            replacedSalonPeriodIds.add(targetSalonShiftId);
          }
        }
      }

      // Finalize grouped REPLACE operations for this day.
      for (final MapEntry<String, List<Period>> entry
          in replaceCustomBySalonId.entries) {
        final String salonShiftId = entry.key;
        final List<Period> custom = entry.value;

        custom.sort((Period a, Period b) {
          final int c = _minutesOfDay(a.from).compareTo(_minutesOfDay(b.from));
          if (c != 0) return c;
          return _minutesOfDay(a.to).compareTo(_minutesOfDay(b.to));
        });

        periodsToReplace.add((
          dayIndex: dayIndex,
          excludedShiftId: salonShiftId,
          customShifts: custom,
          isOpen: currentDay.isOpen,
        ));
      }

      // Add day with new custom periods to create list (fallback)
      if (newCustomPeriodsToCreateFallback.isNotEmpty) {
        periodsToCreate.add(
          currentDay.copyWith(
            userId: specialistId,
            periods: newCustomPeriodsToCreateFallback,
          ),
        );
      }

      // Add day with modified custom periods to update list (fallback)
      if (modifiedCustomPeriodsForUpdateFallback.isNotEmpty) {
        periodsToUpdate.add(
          currentDay.copyWith(
            userId: specialistId,
            periods: modifiedCustomPeriodsForUpdateFallback,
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
        (state.shiftsToReturn[specialistId]?.isNotEmpty ?? false) ||
        (state.shiftsToToggle[specialistId]?.isNotEmpty ?? false);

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
        _debugAssertNoLocalShiftIds(
          shiftsToReturn,
          context: 'returnSalonShift(specialistId=$specialistId)',
        );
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
            int dayIndex,
            String excludedShiftId,
            List<Period> customShifts,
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
      // Avoid deleting any IDs that are also scheduled to be returned
      // (in `state.shiftsToReturn`) to prevent duplicate requests.
      final List<String> shiftsMarkedForReturn =
          state.shiftsToReturn[specialistId] ?? <String>[];
      final List<String> idsToDeleteFiltered = changes.idsToDeleteCustom
          .where((String id) => !shiftsMarkedForReturn.contains(id))
          .toList();

      if (idsToDeleteFiltered.isNotEmpty) {
        operations.add(
          _salonRepository.deleteSpecialistWorkingHours(
            specialistId,
            idsToDeleteFiltered,
          ),
        );
      }

      // NOTE:
      // For specialists, we prefer using the REPLACE endpoint to represent
      // overrides against salon shifts, and avoid sending generic updateWorkingHours
      // alongside replace operations.
      //
      // Edge case: if a specialist has custom shifts on a day where the salon has
      // no shifts to attach to, we fall back to create/update by id.
      if (changes.periodsToCreate.isNotEmpty) {
        for (final WeekDay d in changes.periodsToCreate) {
          final List<Period> customShifts = d.periods
              .map(
                (Period p) =>
                    _normalizePeriodToWeekDay(
                      p,
                      weekDayIndex: d.index,
                    ).copyWith(
                      userId: specialistId,
                      type: PeriodType.customUserShift,
                    ),
              )
              .toList();

          operations.add(
            _replaceSpecialistWorkingHoursWithRetry(
              specialistId: specialistId,
              dayIndex: d.index,
              excludedShiftId: null,
              customShifts: customShifts,
              isOpen: d.isOpen,
            ),
          );
        }
      }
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
              List<Period> customShifts,
              int dayIndex,
              String excludedShiftId,
              bool isOpen,
            })
            r
            in changes.periodsToReplace) {
          pendingReplaceIds.add(r.excludedShiftId);
        }
        // Add replaces queued in state for this specialist
        final List<
          ({
            List<Period> customShifts,
            int dayIndex,
            String excludedShiftId,
            bool isOpen,
          })
        >?
        queued = state.shiftsToReplace[specialistId];
        if (queued != null) {
          for (final ({
                List<Period> customShifts,
                int dayIndex,
                String excludedShiftId,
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
          _debugAssertNoLocalShiftIds(
            finalExcludes,
            context:
                'excludeSpecialistWorkingHours(specialistId=$specialistId)',
          );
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
          int dayIndex,
          String excludedShiftId,
          List<Period> customShifts,
          bool isOpen,
        })
      >
      combinedReplaces =
          <
            ({
              int dayIndex,
              String excludedShiftId,
              List<Period> customShifts,
              bool isOpen,
            })
          >[];
      combinedReplaces.addAll(changes.periodsToReplace);
      final List<
        ({
          int dayIndex,
          String excludedShiftId,
          List<Period> customShifts,
          bool isOpen,
        })
      >?
      pendingReplaces = state.shiftsToReplace[specialistId];
      if (pendingReplaces != null && pendingReplaces.isNotEmpty) {
        final Map<
          String,
          ({
            int dayIndex,
            String excludedShiftId,
            List<Period> customShifts,
            bool isOpen,
          })
        >
        byId =
            <
              String,
              ({
                int dayIndex,
                String excludedShiftId,
                List<Period> customShifts,
                bool isOpen,
              })
            >{};
        for (final ({
              String excludedShiftId,
              bool isOpen,
              int dayIndex,
              List<Period> customShifts,
            })
            r
            in combinedReplaces) {
          byId[r.excludedShiftId] = r;
        }
        for (final ({
              String excludedShiftId,
              bool isOpen,
              int dayIndex,
              List<Period> customShifts,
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
            int dayIndex,
            String excludedShiftId,
            List<Period> customShifts,
            bool isOpen,
          })
          replace
          in combinedReplaces) {
        final String? resolvedExcludedShiftId =
            _resolveExcludedShiftIdForReplacement(
              dayIndex: replace.dayIndex,
              excludedShiftId: replace.excludedShiftId,
              customShifts: replace.customShifts,
            );

        // Ensure all custom shifts are normalized and have correct type/user.
        final List<Period> customShifts = replace.customShifts
            .map(
              (Period p) =>
                  _normalizePeriodToWeekDay(
                    p,
                    weekDayIndex: replace.dayIndex,
                  ).copyWith(
                    userId: specialistId,
                    type: PeriodType.customUserShift,
                  ),
            )
            .toList();

        // Only send `isOpen` when there has been a relevant change
        // or when the new shifts are closed.
        bool? isOpenToSend;
        if (!replace.isOpen) {
          isOpenToSend = false;
        } else {
          final WeekDay? salonDay =
              (replace.dayIndex >= 0 &&
                  replace.dayIndex < state.weekDays.length)
              ? state.weekDays[replace.dayIndex]
              : null;

          final bool dayStatusChanged =
              salonDay != null && salonDay.isOpen != replace.isOpen;

          final Period? salonPeriod = salonDay?.periods
              .cast<Period?>()
              .firstWhere(
                (Period? p) => p?.id == resolvedExcludedShiftId,
                orElse: () => null,
              );

          bool timesDiffer = false;
          if (salonPeriod != null) {
            timesDiffer = customShifts.any(
              (Period p) =>
                  p.from.hour != salonPeriod.from.hour ||
                  p.from.minute != salonPeriod.from.minute ||
                  p.to.hour != salonPeriod.to.hour ||
                  p.to.minute != salonPeriod.to.minute,
            );
          }

          if (dayStatusChanged || timesDiffer) {
            isOpenToSend = true;
          }
        }

        final Either<ApiException, void> replaceResult =
            await _replaceSpecialistWorkingHoursWithRetry(
              specialistId: specialistId,
              dayIndex: replace.dayIndex,
              excludedShiftId: resolvedExcludedShiftId,
              customShifts: customShifts,
              isOpen: isOpenToSend,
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

      // Also handle queued replace operations that explicitly do NOT target
      // any salon shift (these should create specialist-only shifts).
      final List<({int dayIndex, List<Period> customShifts, bool isOpen})>?
      queuedWithout = state.shiftsToReplaceWithoutExcluded[specialistId];
      if (queuedWithout != null && queuedWithout.isNotEmpty) {
        for (final ({int dayIndex, List<Period> customShifts, bool isOpen}) r
            in queuedWithout) {
          final List<Period> customShifts = r.customShifts
              .map(
                (Period p) =>
                    _normalizePeriodToWeekDay(
                      p,
                      weekDayIndex: r.dayIndex,
                    ).copyWith(
                      userId: specialistId,
                      type: PeriodType.customUserShift,
                    ),
              )
              .toList();

          final Either<ApiException, void> replaceResult =
              await _replaceSpecialistWorkingHoursWithRetry(
                specialistId: specialistId,
                dayIndex: r.dayIndex,
                excludedShiftId: null,
                customShifts: customShifts,
                isOpen: r.isOpen,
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
      }

      // // Toggle existing custom shifts (with IDs) when closing/opening a day.
      // // These are queued by `changeSpecialistDayStatus` and must not be handled
      // // via replace against salon shift IDs.
      // final List<({int dayIndex, List<String> shiftIds, bool isActive})>?
      // pendingToggles = state.shiftsToToggle[specialistId];
      // if (pendingToggles != null && pendingToggles.isNotEmpty) {
      //   final Map<bool, Set<String>> idsByStatus = <bool, Set<String>>{};
      //   for (final ({int dayIndex, List<String> shiftIds, bool isActive}) e
      //       in pendingToggles) {
      //     final Set<String> bucket = idsByStatus.putIfAbsent(
      //       e.isActive,
      //       () => <String>{},
      //     );
      //     bucket.addAll(e.shiftIds);
      //   }

      //   for (final MapEntry<bool, Set<String>> entry in idsByStatus.entries) {
      //     if (entry.value.isEmpty) {
      //       continue;
      //     }
      //     final Either<ApiException, void> toggleResult = await _salonRepository
      //         .toggleShiftsActiveStatus(entry.value.toList(), entry.key);
      //     if (toggleResult.isLeft()) {
      //       final String errorMsg = toggleResult.fold(
      //         (ApiException l) => l.message,
      //         (r) => '',
      //       );
      //       if (!skipStatusEmit) {
      //         emit(state.copyWith(requestStatus: RequestStatus.failure));
      //       }
      //       return Left<String, void>(errorMsg);
      //     }
      //   }
      // }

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

      // Remove from shiftsToToggle since it's been saved
      final Map<
        String,
        List<({int dayIndex, List<String> shiftIds, bool isActive})>
      >
      updatedShiftsToToggle =
          Map<
            String,
            List<({int dayIndex, List<String> shiftIds, bool isActive})>
          >.from(state.shiftsToToggle);
      updatedShiftsToToggle.remove(specialistId);

      // Clear day-level reset markers for this specialist since changes have been saved
      final Map<String, Set<int>> updatedResetDays = Map<String, Set<int>>.from(
        state.resetDaysBySpecialist,
      );
      updatedResetDays.remove(specialistId);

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
            resetDaysBySpecialist: updatedResetDays,
            shiftsToReturn: updatedShiftsToReturn,
            shiftsToToggle: updatedShiftsToToggle,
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
            resetDaysBySpecialist: updatedResetDays,
            shiftsToReturn: updatedShiftsToReturn,
            shiftsToToggle: updatedShiftsToToggle,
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
  void changeSpecialistDayStatus(
    String specialistId,
    int dayIndex,
    bool isOpen,
  ) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null || dayIndex >= days.length) {
      return;
    }

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);

    // Build replace entries for ALL periods that can be mapped to salon shifts.
    // We never use exclude; all changes are sent as replace operations.
    final WeekDay currentDay = updatedDays[dayIndex];
    final WeekDay salonDay = state.weekDays.length > dayIndex
        ? state.weekDays[dayIndex]
        : WeekDay(
            index: currentDay.index,
            name: currentDay.name,
            isOpen: currentDay.isOpen,
            periods: <Period>[],
          );

    // Build replace entries for all periods that correspond to salon shifts.
    // This ensures closing/opening a whole day produces REPLACE calls
    // for salon shifts instead of creating excludes when specialist has
    // no custom periods for that day.
    final List<
      ({
        int dayIndex,
        String excludedShiftId,
        List<Period> customShifts,
        bool isOpen,
      })
    >
    dayReplaces =
        <
          ({
            int dayIndex,
            String excludedShiftId,
            List<Period> customShifts,
            bool isOpen,
          })
        >[];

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

      // If this is an existing custom shift with an ID, do NOT send a replace
      // using a salon shift id. We'll toggle the existing custom shift instead.
      if (specPeriod != null &&
          (specPeriod.type?.isCustomUserShift ?? false) &&
          specPeriod.id != null &&
          specPeriod.id!.isNotEmpty) {
        continue;
      }

      // Determine the salon shift id (prefer explicit salonPeriod.id, then specPeriod.id)
      String? salonShiftId;
      if (salonPeriod != null &&
          salonPeriod.id != null &&
          salonPeriod.id!.isNotEmpty) {
        salonShiftId = salonPeriod.id;
      } else if (specPeriod != null &&
          specPeriod.id != null &&
          specPeriod.id!.isNotEmpty) {
        salonShiftId = specPeriod.id;
      }

      // Decide times: prefer specialist's custom times when present,
      // otherwise fall back to salon period times.
      DateTime? startTime = specPeriod?.from ?? salonPeriod?.from;
      DateTime? endTime = specPeriod?.to ?? salonPeriod?.to;

      if (salonShiftId != null && startTime != null && endTime != null) {
        dayReplaces.add((
          dayIndex: dayIndex,
          excludedShiftId: salonShiftId,
          customShifts: <Period>[
            _normalizePeriodToWeekDay(
              Period(
                from: startTime,
                to: endTime,
                userId: specialistId,
                type: PeriodType.customUserShift,
              ),
              weekDayIndex: dayIndex,
            ),
          ],
          isOpen: isOpen,
        ));
      }
    }

    // Collect custom shift IDs to toggle (existing custom shifts only).
    final Set<String> idsToToggle = <String>{};
    for (final Period p in currentDay.periods) {
      if ((p.type?.isCustomUserShift ?? false) &&
          p.id != null &&
          p.id!.isNotEmpty) {
        idsToToggle.add(p.id!);
      }
    }

    final Map<
      String,
      List<({int dayIndex, List<String> shiftIds, bool isActive})>
    >
    updatedShiftsToToggle =
        Map<
          String,
          List<({int dayIndex, List<String> shiftIds, bool isActive})>
        >.from(state.shiftsToToggle);
    if (idsToToggle.isNotEmpty) {
      final List<({int dayIndex, List<String> shiftIds, bool isActive})>
      existing =
          updatedShiftsToToggle[specialistId] ??
          <({int dayIndex, List<String> shiftIds, bool isActive})>[];

      // Merge by dayIndex so the latest change wins.
      final Map<int, ({int dayIndex, List<String> shiftIds, bool isActive})>
      mergedByDay =
          <int, ({int dayIndex, List<String> shiftIds, bool isActive})>{};
      for (final ({int dayIndex, List<String> shiftIds, bool isActive}) e
          in existing) {
        mergedByDay[e.dayIndex] = e;
      }
      mergedByDay[dayIndex] = (
        dayIndex: dayIndex,
        shiftIds: idsToToggle.toList(),
        isActive: isOpen,
      );
      updatedShiftsToToggle[specialistId] = mergedByDay.values.toList();
    }

    final Map<
      String,
      List<
        ({
          int dayIndex,
          String excludedShiftId,
          List<Period> customShifts,
          bool isOpen,
        })
      >
    >
    updatedShiftsToReplace =
        Map<
          String,
          List<
            ({
              int dayIndex,
              String excludedShiftId,
              List<Period> customShifts,
              bool isOpen,
            })
          >
        >.from(state.shiftsToReplace);
    if (dayReplaces.isNotEmpty) {
      final List<
        ({
          int dayIndex,
          String excludedShiftId,
          List<Period> customShifts,
          bool isOpen,
        })
      >
      existing =
          updatedShiftsToReplace[specialistId] ??
          <
            ({
              int dayIndex,
              String excludedShiftId,
              List<Period> customShifts,
              bool isOpen,
            })
          >[];
      // merge, replacing entries with same excludedShiftId
      final Map<
        String,
        ({
          int dayIndex,
          String excludedShiftId,
          List<Period> customShifts,
          bool isOpen,
        })
      >
      mergedById =
          <
            String,
            ({
              int dayIndex,
              String excludedShiftId,
              List<Period> customShifts,
              bool isOpen,
            })
          >{};
      for (final ({
            String excludedShiftId,
            bool isOpen,
            int dayIndex,
            List<Period> customShifts,
          })
          e
          in existing) {
        mergedById[e.excludedShiftId] = e;
      }
      for (final ({
            String excludedShiftId,
            bool isOpen,
            int dayIndex,
            List<Period> customShifts,
          })
          e
          in dayReplaces) {
        mergedById[e.excludedShiftId] = e;
      }
      updatedShiftsToReplace[specialistId] = mergedById.values.toList();
    }

    // Apply updated day
    updatedDays[dayIndex] = currentDay.copyWith(isOpen: isOpen);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(
      state.copyWith(
        specialistWeekDays: updatedSpecialistWeekDays,
        shiftsToReplace: updatedShiftsToReplace,
        shiftsToToggle: updatedShiftsToToggle,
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
    final DateTime now =
        LocalDateTimeUtils.DateTimeUtils.getCurrentTimeInSalonTimezone();
    final tz.Location salonLocation = now is tz.TZDateTime
        ? now.location
        : tz.UTC;
    final int todayIndex =
        LocalDateTimeUtils.DateTimeUtils.getCurrentWeekDayIndexInSalonTime();
    final int dayOffset = dayIndex - todayIndex;

    final DateTime anchorDate = tz.TZDateTime(
      salonLocation,
      now.year,
      now.month,
      now.day + dayOffset,
    );

    final DateTime maxTime = tz.TZDateTime(
      salonLocation,
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
      23,
      59,
    );

    // Check if the last period ends at 11:59 PM
    if (weekDay.periods.isNotEmpty) {
      final int latestEnd = weekDay.periods
          .map((Period p) => _minutesOfDay(p.to))
          .reduce((int a, int b) => a > b ? a : b);
      if (latestEnd == (23 * 60 + 59)) {
        return LocaleKeys.cannot_add_period_after_midnight.tr();
      }
    }

    final DateTime fromTime;
    if (weekDay.periods.isEmpty) {
      fromTime = tz.TZDateTime(
        salonLocation,
        anchorDate.year,
        anchorDate.month,
        anchorDate.day,
        now.hour,
        now.minute,
      );
    } else {
      final Period lastByEnd = weekDay.periods.reduce(
        (Period a, Period b) =>
            _minutesOfDay(a.to) >= _minutesOfDay(b.to) ? a : b,
      );
      fromTime = tz.TZDateTime(
        salonLocation,
        anchorDate.year,
        anchorDate.month,
        anchorDate.day,
        lastByEnd.to.hour,
        lastByEnd.to.minute,
      ).add(const Duration(hours: 1));
    }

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

    // Ensure stable ordering by time-of-day (00:00 -> 23:59)
    updatedPeriods.sort((Period a, Period b) {
      final int c = _minutesOfDay(a.from).compareTo(_minutesOfDay(b.from));
      if (c != 0) return c;
      return _minutesOfDay(a.to).compareTo(_minutesOfDay(b.to));
    });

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

    final List<Period> updatedPeriods = List<Period>.from(weekDay.periods);
    final Period removed = updatedPeriods.removeAt(periodIndex);

    // If the removed period id actually matches a salon shift id for the same day,
    // cascade the removal to the salon instead and avoid producing specialist-only ops.
    if (removed.id != null &&
        removed.id!.isNotEmpty &&
        dayIndex < state.weekDays.length) {
      final List<WeekDay> updatedSalonDays = List<WeekDay>.from(state.weekDays);
      final WeekDay salonDay = updatedSalonDays[dayIndex];
      final int salonIndex = salonDay.periods.indexWhere(
        (Period p) => p.id != null && p.id == removed.id,
      );
      if (salonIndex != -1) {
        final List<Period> salonPeriods = List<Period>.from(salonDay.periods);
        final Period removedSalon = salonPeriods.removeAt(salonIndex);
        updatedSalonDays[dayIndex] = salonDay.copyWith(periods: salonPeriods);

        final Map<String, List<WeekDay>> updatedSpecialists =
            _applyAllSalonChangesToSpecialists(
              dayIndex,
              updatedSalonDays[dayIndex],
              removedPeriod: removedSalon,
            );

        // Ensure the initiating specialist also removes any matching id period
        // (regardless of type) so the UI reflects the action immediately.
        final List<WeekDay>? currentSpecialistDays =
            updatedSpecialists[specialistId];
        if (currentSpecialistDays != null &&
            dayIndex < currentSpecialistDays.length) {
          final WeekDay spDay = currentSpecialistDays[dayIndex];
          final List<Period> spPeriods = List<Period>.from(spDay.periods)
            ..removeWhere((Period p) => p.id != null && p.id == removed.id);
          final List<WeekDay> newSpDays = List<WeekDay>.from(
            currentSpecialistDays,
          );
          newSpDays[dayIndex] = spDay.copyWith(periods: spPeriods);
          updatedSpecialists[specialistId] = newSpDays;
        }

        emit(
          state.copyWith(
            weekDays: updatedSalonDays,
            specialistWeekDays: updatedSpecialists,
          ),
        );

        _isWeekDayValid(updatedSalonDays[dayIndex], dayIndex);
        _validateAffectedSpecialists(updatedSpecialists, dayIndex);
        _validateSpecialistWeekDay(
          specialistId,
          (updatedSpecialists[specialistId] ?? days)[dayIndex],
          dayIndex,
        );
        return;
      }
    }

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    // Mark day as non-placeholder when edited
    updatedDays[dayIndex] = weekDay.copyWith(periods: updatedPeriods);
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
  /// - Records this day as explicitly reset so that submit won't send delete requests
  ///   for the custom shifts that existed before the reset.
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

    // Record that this day was explicitly reset via the day reset button
    final Map<String, Set<int>> updatedResetDays = Map<String, Set<int>>.from(
      state.resetDaysBySpecialist,
    );
    final Set<int> specialistResetDays =
        updatedResetDays[specialistId] ?? <int>{};
    updatedResetDays[specialistId] = <int>{...specialistResetDays, dayIndex};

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
        resetDaysBySpecialist: updatedResetDays,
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

    // Align the selected period's date to the correct weekday anchor.
    final DateTime now =
        LocalDateTimeUtils.DateTimeUtils.getCurrentTimeInSalonTimezone();
    final tz.Location salonLocation = now is tz.TZDateTime
        ? now.location
        : tz.UTC;
    final int todayIndex =
        LocalDateTimeUtils.DateTimeUtils.getCurrentWeekDayIndexInSalonTime();
    final int dayOffset = dayIndex - todayIndex;
    final DateTime anchorDate = tz.TZDateTime(
      salonLocation,
      now.year,
      now.month,
      now.day + dayOffset,
    );

    // Update only the selected period's time
    final Period target = periods[periodIndex];
    final DateTime pickedDateTime = tz.TZDateTime(
      salonLocation,
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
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

    // Sort by time-of-day
    realPeriods.sort((Period a, Period b) {
      final int c = _minutesOfDay(a.from).compareTo(_minutesOfDay(b.from));
      if (c != 0) return c;
      return _minutesOfDay(a.to).compareTo(_minutesOfDay(b.to));
    });

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    // Mark day as non-placeholder when edited
    updatedDays[dayIndex] = weekDay.copyWith(periods: realPeriods);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));

    // Validate the updated week day
    _validateSpecialistWeekDay(specialistId, updatedDays[dayIndex], dayIndex);
  }

  /// Replace specialist working hours with retry on 409 error
  /// Returns the result of the replace operation
  /// On 409 error, emits state with showForceUpdateDialog flag
  Future<Either<ApiException, void>> _replaceSpecialistWorkingHoursWithRetry({
    required String specialistId,
    required int dayIndex,
    required List<Period> customShifts,
    String? excludedShiftId,
    bool? isOpen,
    bool forceUpdate = false,
  }) async {
    if (excludedShiftId != null) {
      _debugAssertNoLocalShiftIds(<String>[
        excludedShiftId,
      ], context: 'replaceSpecialistWorkingHours(userId=$specialistId)');
    }
    final Either<ApiException, Map<String, dynamic>> result =
        await _salonRepository.replaceSpecialistWorkingHours(
          userId: specialistId,
          excludedShiftId: excludedShiftId,
          customShifts: customShifts,
          forceUpdate: forceUpdate,
          isOpen: isOpen,
        );

    return await result.fold(
      (ApiException error) {
        logger.e(
          'Error replacing specialist working hours: ${error.statusNumber} - ${error.statusCode}',
        );
        if (error.statusNumber == 409 && !forceUpdate) {
          emit(
            state.copyWith(
              pendingForceUpdateData: _PendingForceUpdateData(
                specialistId: specialistId,
                dayIndex: dayIndex,
                excludedShiftId: excludedShiftId,
                customShifts: customShifts,
              ),
            ),
          );
        }
        return Left<ApiException, void>(error);
      },
      (Map<String, dynamic> data) async {
        // After replace, if caller requested an explicit isOpen value, toggle
        // the newly created shifts' active status accordingly.
        if (isOpen != null) {
          final List<String> createdIds = <String>[];

          try {
            if (data['custom_shifts'] is List) {
              for (final dynamic item in data['custom_shifts'] as List) {
                if (item is Map && item['id'] != null) {
                  createdIds.add(item['id'].toString());
                }
              }
            }
          } catch (e) {
            logger.w('Failed to parse replace response IDs: $e');
          }

          if (createdIds.isNotEmpty) {
            final Either<ApiException, void> toggleResult =
                await _salonRepository.toggleShiftsActiveStatus(
                  createdIds,
                  isOpen,
                );

            // If toggle failed, surface the error
            if (toggleResult.isLeft()) {
              return toggleResult.fold(
                (ApiException err) => Left<ApiException, void>(err),
                (_) => const Right<ApiException, void>(null),
              );
            }
          }
        }

        return const Right<ApiException, void>(null);
      },
    );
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

    // Retry the replace operation with forceUpdate: true.
    // The backend is responsible for handling force updates; we should not
    // issue an extra updateWorkingHours request here.
    final Either<ApiException, void> replaceResult =
        await _replaceSpecialistWorkingHoursWithRetry(
          specialistId: pendingData.specialistId,
          dayIndex: pendingData.dayIndex,
          excludedShiftId: pendingData.excludedShiftId,
          customShifts: pendingData.customShifts,
          forceUpdate: true,
        );

    return await replaceResult.fold(
      (ApiException error) => Left<String, void>(error.message),
      (void _) async {
        // Refresh salon working hours from the API so state reflects server truth
        // and we don't accidentally re-send salon updates.
        final Either<ApiException, List<WeekDay>> salonFetchResult =
            await _salonRepository.getSalonWorkingHours();

        salonFetchResult.fold((ApiException _) {}, (List<WeekDay> fetched) {
          emit(state.copyWith(weekDays: fetched, originalWeekDays: fetched));
        });

        // Now continue with regular submit to process specialist-side operations
        return await submitForm();
      },
    );
  }

  /// Retry the pending salon force update after user confirmation.
  /// This retries salon `updateWorkingHours` with `forceUpdate: true`, then
  /// continues the normal submit flow to process any remaining specialist ops.
  Future<Either<String, void>> retryForceUpdateSalonWorkingHours() async {
    final _PendingSalonForceUpdateData? pendingData =
        state.pendingSalonForceUpdateData;

    if (pendingData == null) {
      return const Left<String, void>('No pending salon force update');
    }

    // Clear pending data before retrying.
    emit(state.copyWith(clearPendingSalonForceUpdateData: true));

    final Either<ApiException, void> salonUpdateResult =
        await _updateSalonWorkingHoursWithRetry(
          pendingData.periodsToUpdate,
          forceUpdate: true,
        );

    return await salonUpdateResult.fold(
      (ApiException error) => Left<String, void>(error.message),
      (void _) async {
        // Mark salon as successfully saved to prevent re-sending salon changes
        // on the follow-up submit.
        final Set<String?> updatedFailed = Set<String?>.from(
          state.failedSubmissions,
        )..remove(null);

        emit(
          state.copyWith(
            originalWeekDays: state.weekDays,
            failedSubmissions: updatedFailed,
          ),
        );

        return await submitForm();
      },
    );
  }

  /// Cancel the pending salon force update.
  void cancelSalonForceUpdate() {
    emit(state.copyWith(clearPendingSalonForceUpdateData: true));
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
