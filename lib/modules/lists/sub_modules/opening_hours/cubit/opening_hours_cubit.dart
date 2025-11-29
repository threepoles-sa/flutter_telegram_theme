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
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'opening_hours_state.dart';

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

    // Get working hours grouped by user from the server
    final Either<ApiException, Map<String, List<WeekDay>>> result =
        await _salonRepository.getWorkingHoursByUser();

    return result.fold(
      (ApiException l) => Left<String, List<WeekDay>>(l.message),
      (Map<String, List<WeekDay>> workingHoursByUser) {
        // Find the owner's (salon) working hours
        // The owner's hours are identified by matching ownerId
        List<WeekDay> salonWeekDays = <WeekDay>[];

        if (ownerId != null && workingHoursByUser.containsKey(ownerId)) {
          salonWeekDays = workingHoursByUser[ownerId]!;
        } else if (workingHoursByUser.isNotEmpty) {
          // If owner ID not found, use the first available set of hours
          salonWeekDays = workingHoursByUser.values.first;
        }

        emit(
          state.copyWith(
            weekDays: salonWeekDays.isEmpty ? _defaultWeekDays : salonWeekDays,
            originalWeekDays: salonWeekDays.isEmpty
                ? null
                : List<WeekDay>.from(salonWeekDays),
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
          .updateWorkingHours(state.weekDays)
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

  // ============== SPECIALIST WORKING HOURS METHODS ==============

  /// Load specialists and initialize their working hours.
  ///
  /// Uses the working hours from the API grouped by user ID.
  /// For specialists without their own working hours, falls back to
  /// the salon owner's (default) working hours.
  Future<void> loadSpecialists() async {
    emit(state.copyWith(isLoadingSpecialists: true));

    final Either<ApiException, List<User>> result = await _userRepository
        .getFilteredUsers(
          statuses: <String>['active', 'inactive'],
          roles: <String>[UserRole.specialist.value, UserRole.supervisor.value],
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
        final List<WeekDay> salonHours = state.weekDays.toList();

        for (final User specialist in specialists) {
          if (specialist.id != null) {
            final String specialistId = specialist.id!;

            // First check if specialist has custom shifts from API
            if (state.workingHoursByUser.containsKey(specialistId)) {
              final List<WeekDay> specialistWorkingHours =
                  state.workingHoursByUser[specialistId]!;

              // Assign API days to this specialist, preserving userId
              // And merge with salon defaults for missing days
              final List<WeekDay> mergedDays = salonHours.map((
                WeekDay salonDay,
              ) {
                // Find matching API day by name
                final WeekDay apiDay = specialistWorkingHours.firstWhere(
                  (WeekDay day) =>
                      day.name.toLowerCase() == salonDay.name.toLowerCase() &&
                      day.periods.isNotEmpty,
                  orElse: () => salonDay,
                );

                return apiDay.copyWith(userId: specialistId);
              }).toList();

              specialistWeekDays[specialistId] = mergedDays;
              originalSpecialistWeekDays[specialistId] = mergedDays
                  .map((WeekDay day) => day.copyWith())
                  .toList();
            } else {
              // No custom shifts, use salon defaults
              final List<WeekDay> specialistHours = salonHours
                  .map((WeekDay day) => day.copyWith(userId: specialistId))
                  .toList();

              specialistWeekDays[specialistId] = specialistHours;
              originalSpecialistWeekDays[specialistId] = specialistHours
                  .map((WeekDay day) => day.copyWith())
                  .toList();
            }
          }
        }

        emit(
          state.copyWith(
            specialists: specialists,
            specialistWeekDays: specialistWeekDays,
            originalSpecialistWeekDays: originalSpecialistWeekDays,
            isLoadingSpecialists: false,
          ),
        );
      },
    );
  }

  /// Toggle expansion of a specialist card
  void toggleSpecialistExpansion(String specialistId) {
    if (state.expandedSpecialistId == specialistId) {
      emit(state.copyWith(clearExpandedSpecialistId: true));
    } else {
      emit(state.copyWith(expandedSpecialistId: specialistId));
    }
  }

  /// Reset a specialist's working hours to salon defaults
  void resetSpecialistToSalonDefaults(String specialistId) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    // Clone salon weekDays with specialist userId
    final List<WeekDay> clonedDays = state.weekDays
        .map((WeekDay day) => day.copyWith(userId: specialistId))
        .toList();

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

  /// Change day status (open/closed) for a specific specialist
  void changeSpecialistDayStatus(
    String specialistId,
    int dayIndex,
    bool isOpen,
  ) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null || dayIndex >= days.length) return;

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    updatedDays[dayIndex] = updatedDays[dayIndex].copyWith(isOpen: isOpen);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));
  }

  /// Add a period to a specific day for a specialist
  String? addSpecialistPeriod(String specialistId, int dayIndex) {
    final Map<String, List<WeekDay>> updatedSpecialistWeekDays =
        Map<String, List<WeekDay>>.from(state.specialistWeekDays);

    final List<WeekDay>? days = updatedSpecialistWeekDays[specialistId];
    if (days == null || dayIndex >= days.length) return null;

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

    final Period newPeriod = Period(from: fromTime, to: toTime);

    final List<Period> updatedPeriods = List<Period>.from(weekDay.periods)
      ..add(newPeriod);

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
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
    if (days == null || dayIndex >= days.length) return;

    final WeekDay weekDay = days[dayIndex];
    if (periodIndex >= weekDay.periods.length) return;

    final List<Period> updatedPeriods = List<Period>.from(weekDay.periods);
    updatedPeriods.removeAt(periodIndex);

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    updatedDays[dayIndex] = weekDay.copyWith(periods: updatedPeriods);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));

    // Validate the updated week day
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
    if (days == null || dayIndex >= days.length) return;

    final DateTime now = DateTime.now();
    final WeekDay weekDay = days[dayIndex];
    final List<Period> periods = List<Period>.from(weekDay.periods);

    if (periodIndex >= periods.length) return;

    // Adjust the time to the correct day
    final DateTime pickedDateTime = DateTime(
      now.year,
      now.month,
      now.day + dayIndex - now.weekday,
      time.hour,
      time.minute,
    );

    // Create a new period with the updated time
    final Period newPeriod = isFrom
        ? periods[periodIndex].copyWith(from: pickedDateTime)
        : periods[periodIndex].copyWith(to: pickedDateTime);

    periods[periodIndex] = newPeriod;

    // Sort periods by start time
    periods.sort((Period a, Period b) => a.from.compareTo(b.from));

    final List<WeekDay> updatedDays = List<WeekDay>.from(days);
    updatedDays[dayIndex] = weekDay.copyWith(periods: periods);
    updatedSpecialistWeekDays[specialistId] = updatedDays;

    emit(state.copyWith(specialistWeekDays: updatedSpecialistWeekDays));

    // Validate the updated week day
    _validateSpecialistWeekDay(specialistId, updatedDays[dayIndex], dayIndex);
  }

  /// Validate a specialist's week day and update errors
  void _validateSpecialistWeekDay(
    String specialistId,
    WeekDay weekDay,
    int dayIndex,
  ) {
    final List<WeekDay>? days = state.specialistWeekDays[specialistId];
    if (days == null) return;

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

  /// Submit specialist working hours to the server
  Future<Either<String, void>> submitSpecialistForm(String specialistId) async {
    final List<WeekDay>? weekDays = state.specialistWeekDays[specialistId];
    if (weekDays == null) {
      return const Left<String, void>('Specialist not found');
    }

    // Check for validation errors
    final List<String>? crossedErrors =
        state.specialistCrossedErrors[specialistId];
    final List<String>? startTimeErrors =
        state.specialistStartTimeErrors[specialistId];
    final List<String>? equalTimesErrors =
        state.specialistEqualTimesErrors[specialistId];

    if ((crossedErrors?.isNotEmpty ?? false) ||
        (startTimeErrors?.isNotEmpty ?? false) ||
        (equalTimesErrors?.isNotEmpty ?? false)) {
      if (equalTimesErrors?.isNotEmpty ?? false) {
        return Left<String, void>(LocaleKeys.periods_equal_time_error.tr());
      } else if (startTimeErrors?.isNotEmpty ?? false) {
        return Left<String, void>(
          LocaleKeys.there_is_work_shift_has_finish_time.tr(),
        );
      } else {
        return Left<String, void>(LocaleKeys.there_are_crossed_time_slots.tr());
      }
    }

    emit(state.copyWith(requestStatus: RequestStatus.loading));

    // Submit to server - using the same endpoint but with userId in weekDays
    final Either<ApiException, void> result = await _salonRepository
        .updateWorkingHours(weekDays);

    return result.fold(
      (ApiException error) {
        emit(state.copyWith(requestStatus: RequestStatus.failure));
        return Left<String, void>(error.message);
      },
      (_) {
        // Update original specialist weekDays
        final Map<String, List<WeekDay>> updatedOriginalWeekDays =
            Map<String, List<WeekDay>>.from(state.originalSpecialistWeekDays);
        updatedOriginalWeekDays[specialistId] = List<WeekDay>.from(weekDays);

        emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            originalSpecialistWeekDays: updatedOriginalWeekDays,
          ),
        );

        return const Right<String, void>(null);
      },
    );
  }
}
