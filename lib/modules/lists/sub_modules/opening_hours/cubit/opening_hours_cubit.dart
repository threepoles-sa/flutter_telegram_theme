import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/google_repository.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/date_time_utils.dart'
    as LocalDateTimeUtils;
import 'package:sentry_flutter/sentry_flutter.dart';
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
  final Map<String, List<WeekDay>> specialistWeekDaysMap;

  const _PendingForceUpdateData({required this.specialistWeekDaysMap});

  String? get firstSpecialistId => specialistWeekDaysMap.keys.isNotEmpty
      ? specialistWeekDaysMap.keys.first
      : null;

  List<WeekDay>? forSpecialist(String id) => specialistWeekDaysMap[id];
}

/// Data class to hold pending force update information for salon working hours
class _PendingSalonForceUpdateData {
  final List<String> idsToDelete;
  final List<WeekDay> periodsToCreate;
  final List<WeekDay> periodsToUpdate;
  final String message;

  const _PendingSalonForceUpdateData({
    required this.idsToDelete,
    required this.periodsToCreate,
    required this.periodsToUpdate,
    required this.message,
  });
}

class OpeningHoursCubit extends Cubit<OpeningHoursState> {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(minutes: 2), // Connection timeout
      receiveTimeout: const Duration(minutes: 2), // Receiving timeout
      sendTimeout: const Duration(minutes: 2), // Sending timeout
    ),
  );
  static const String _localShiftIdPrefix = 'local_shift_';

  String _generateLocalShiftId() {
    // A stable client-side id to reference unsaved salon shifts (e.g. for exclude)
    // before the server assigns a real id.
    return '$_localShiftIdPrefix${DateTime.now().microsecondsSinceEpoch}';
  }

  bool _isLocalShiftId(String id) => id.startsWith(_localShiftIdPrefix);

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
    required List<WeekDay> weekDays,
    Placemark? address,
    PlaceGeometry? placeGeometry,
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

      if (_hasWorkingHoursChanges(currentDays, originalDays ?? <WeekDay>[])) {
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

        // Include if: (1) it's a retry and this specialist failed, OR
        // (2) it's not a retry and there are schedule changes.
        final bool shouldInclude = isRetry
            ? state.failedSubmissions.contains(specialistId)
            : (_hasWorkingHoursChanges(
                currentDays,
                originalDays ?? <WeekDay>[],
              ));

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

      // Step 1.5: If we have ID mappings, update local period IDs to real IDs
      if (allLocalToRealIdMap.isNotEmpty) {
        // Update Period IDs in specialist week days: replace local IDs with real IDs
        final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
            Map<String, List<WeekDay>>.from(state.specialistWeekDays);

        for (final String specialistId in updatedSpecialistWeekDays.keys) {
          final List<WeekDay> days = updatedSpecialistWeekDays[specialistId]!;
          final List<WeekDay> updatedDays = days.map((WeekDay day) {
            final List<Period> updatedPeriods = day.periods.map((
              Period period,
            ) {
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

        emit(
          state.copyWith(
            weekDays: updatedSalonWeekDays,
            specialistWeekDays: updatedSpecialistWeekDays,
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

        // Build a combined payload for all specialists and send once.
        final Map<String, List<WeekDay>> specialistPayload =
            <String, List<WeekDay>>{};

        for (final String specialistId in specialistsToUpdate) {
          final List<WeekDay>? currentDays =
              state.specialistWeekDays[specialistId];
          final List<WeekDay>? originalDays =
              state.originalSpecialistWeekDays[specialistId];

          if (currentDays == null) {
            // No data for this specialist — treat as no-op success
            results[specialistId] = const Right<String, void>(null);
            continue;
          }

          if (!_hasWorkingHoursChanges(
            currentDays,
            originalDays ?? <WeekDay>[],
          )) {
            // Nothing to send for this specialist after salon updates
            results[specialistId] = const Right<String, void>(null);
            continue;
          }

          // Normalize periods and attach userId
          final List<WeekDay> normalizedDays = currentDays.map((WeekDay day) {
            final List<Period> normalized = day.periods
                .map(
                  (Period p) => _normalizePeriodToWeekDay(
                    p,
                    weekDay: day,
                  ).copyWith(userId: specialistId),
                )
                .toList();
            return day.copyWith(periods: normalized, userId: specialistId);
          }).toList();

          specialistPayload[specialistId] = normalizedDays;
        }

        if (specialistPayload.isNotEmpty) {
          final Either<ApiException, void> batchResult =
              await _replaceMultipleSpecialistsWithRetry(specialistPayload);

          if (batchResult.isLeft()) {
            final String err = batchResult.fold(
              (ApiException e) => e.message,
              (r) => '',
            );
            // Mark all included specialists as failed
            for (final String id in specialistPayload.keys) {
              results[id] = Left<String, void>(err);
            }
          } else {
            for (final String id in specialistPayload.keys) {
              results[id] = const Right<String, void>(null);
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
      emit(state.copyWith(failedSubmissions: <String?>{}));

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
    bool forceUpdate = false,
  }) async {
    final Map<String, String> localToRealIdMap = <String, String>{};

    // Delete first to avoid conflicts
    if (idsToDelete.isNotEmpty) {
      final Either<ApiException, void> deleteResult = await _salonRepository
          .deleteWorkingHours(idsToDelete);
      if (deleteResult.isLeft()) {
        final ApiException error = deleteResult.fold(
          (ApiException l) => l,
          (_) => throw StateError('Expected deleteWorkingHours error'),
        );
        if (error.statusNumber == 409 && !forceUpdate) {
          emit(
            state.copyWith(
              pendingSalonForceUpdateData: _PendingSalonForceUpdateData(
                idsToDelete: idsToDelete,
                periodsToCreate: periodsToCreate,
                periodsToUpdate: periodsToUpdate,
                message: error.message,
              ),
            ),
          );
        }
        return Left<String, Map<String, String>>(error.message);
      }
    }

    // Create periods and capture the ID mapping
    if (periodsToCreate.isNotEmpty) {
      final Either<ApiException, List<Period>> createResult =
          await _salonRepository.createWorkingHours(periodsToCreate);
      if (createResult.isLeft()) {
        final ApiException error = createResult.fold(
          (ApiException l) => l,
          (_) => throw StateError('Expected createWorkingHours error'),
        );
        if (error.statusNumber == 409 && !forceUpdate) {
          emit(
            state.copyWith(
              pendingSalonForceUpdateData: _PendingSalonForceUpdateData(
                idsToDelete: idsToDelete,
                periodsToCreate: periodsToCreate,
                periodsToUpdate: periodsToUpdate,
                message: error.message,
              ),
            ),
          );
        }
        return Left<String, Map<String, String>>(error.message);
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
          await _updateSalonWorkingHoursWithRetry(
            periodsToUpdate,
            forceUpdate: forceUpdate,
            pendingData: _PendingSalonForceUpdateData(
              idsToDelete: idsToDelete,
              periodsToCreate: periodsToCreate,
              periodsToUpdate: periodsToUpdate,
              message: '',
            ),
          );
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
    _PendingSalonForceUpdateData? pendingData,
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
              idsToDelete: pendingData?.idsToDelete ?? <String>[],
              periodsToCreate: pendingData?.periodsToCreate ?? <WeekDay>[],
              periodsToUpdate: periodsToUpdate,
              message: error.message,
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

        safeEmit(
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
      ),
    );
  }

  /// Mark salon shifts as excluded for a specialist (user action).
  void excludeSalonShifts(String specialistId, List<String> shiftIds) {
    if (shiftIds.isEmpty) {
      return;
    }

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

    emit(
      state.copyWith(
        specialistWeekDays: updatedSpecialistWeekDays,
        specialistCrossedErrors: updatedCrossedErrors,
        specialistStartTimeErrors: updatedStartTimeErrors,
        specialistEqualTimesErrors: updatedEqualTimesErrors,
        specialistPeriodErrors: updatedPeriodErrors,
      ),
    );
  }

  /// Collects specialist-specific working hours changes.
  /// Returns operations needed: periods to replace, IDs to delete custom shifts, IDs to exclude salon shifts, periods to create, periods to update.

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

    if (!hasChanges) {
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
      // Send the full specialist schedule (all days + their periods, with user_id)
      final List<WeekDay> normalizedDays = currentDays.map((WeekDay day) {
        final List<Period> normalized = day.periods
            .map(
              (Period p) => _normalizePeriodToWeekDay(
                p,
                weekDay: day,
              ).copyWith(userId: specialistId),
            )
            .toList();
        return day.copyWith(periods: normalized, userId: specialistId);
      }).toList();

      final Either<ApiException, void> replaceResult =
          await _replaceSpecialistWorkingHoursWithRetry(
            specialistId: specialistId,
            specialistWeekDays: normalizedDays,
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

      // Update original to match current after successful save
      final Map<String, List<WeekDay>> updatedOriginalSpecialistWeekDays =
          Map<String, List<WeekDay>>.from(state.originalSpecialistWeekDays);
      updatedOriginalSpecialistWeekDays[specialistId] = currentDays
          .map((WeekDay day) => day.copyWith())
          .toList();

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
    final WeekDay currentDay = updatedDays[dayIndex];
    updatedDays[dayIndex] = currentDay.copyWith(isOpen: isOpen);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));

    _validateSpecialistWeekDay(specialistId, updatedDays[dayIndex], dayIndex);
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

    // Update excludedSalonShifts map by removing this day (if any)
    final Map<String, List<WeekDay>> updatedExcludedShifts =
        Map<String, List<WeekDay>>.from(state.excludedSalonShifts);
    final List<WeekDay>? excludedDays = updatedExcludedShifts[specialistId];
    if (excludedDays != null) {
      updatedExcludedShifts[specialistId] = excludedDays
          .where(
            (WeekDay d) => d.name.toLowerCase() != salonDay.name.toLowerCase(),
          )
          .toList();
      if (updatedExcludedShifts[specialistId]!.isEmpty) {
        updatedExcludedShifts.remove(specialistId);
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
    required List<WeekDay> specialistWeekDays,
    bool forceUpdate = false,
  }) async {
    final Either<ApiException, Map<String, dynamic>> result =
        await _salonRepository.replaceSpecialistWorkingHours(
          specialistWeekDays: specialistWeekDays,
          forceUpdate: forceUpdate,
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
                specialistWeekDaysMap: <String, List<WeekDay>>{
                  specialistId: specialistWeekDays,
                },
              ),
            ),
          );
        }
        return Left<ApiException, void>(error);
      },
      (Map<String, dynamic> data) async =>
          const Right<ApiException, void>(null),
    );
  }

  /// Replace multiple specialists in a single batch call.
  Future<Either<ApiException, void>> _replaceMultipleSpecialistsWithRetry(
    Map<String, List<WeekDay>> specialistData, {
    bool forceUpdate = false,
  }) async {
    // Combine all WeekDay lists into a single list; each WeekDay already has userId set.
    final List<WeekDay> combined = <WeekDay>[];
    for (final List<WeekDay> days in specialistData.values) {
      combined.addAll(days);
    }

    final Either<ApiException, Map<String, dynamic>> result =
        await _salonRepository.replaceSpecialistWorkingHours(
          specialistWeekDays: combined,
          forceUpdate: forceUpdate,
        );

    return await result.fold(
      (ApiException error) {
        if (error.statusNumber == 409 && !forceUpdate) {
          emit(
            state.copyWith(
              pendingForceUpdateData: _PendingForceUpdateData(
                specialistWeekDaysMap: specialistData,
              ),
            ),
          );
        }
        return Left<ApiException, void>(error);
      },
      (Map<String, dynamic> data) async =>
          const Right<ApiException, void>(null),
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

    // Retry the replace operation with forceUpdate: true for this specialist.
    final List<WeekDay>? weekDaysForSpecialist = pendingData.forSpecialist(
      specialistId,
    );

    if (weekDaysForSpecialist == null) {
      return const Left<String, void>(
        'No pending force update for this specialist',
      );
    }

    final Either<ApiException, void> replaceResult =
        await _replaceSpecialistWorkingHoursWithRetry(
          specialistId: specialistId,
          specialistWeekDays: weekDaysForSpecialist,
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

    final Either<String, Map<String, String>> salonUpdateResult =
        await _processUserWorkingHours(
          idsToDelete: pendingData.idsToDelete,
          periodsToCreate: pendingData.periodsToCreate,
          periodsToUpdate: pendingData.periodsToUpdate,
          forceUpdate: true,
        );

    return await salonUpdateResult.fold(
      (String error) => Left<String, void>(error),
      (Map<String, String> _) async {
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
