part of 'opening_hours_cubit.dart';

class OpeningHoursState extends Equatable {
  final RequestStatus requestStatus;
  final List<WeekDay> weekDays;
  final List<WeekDay>? originalWeekDays;

  /// List of crossed errors in day periods.
  /// Contains names of days with crossed periods.
  final List<String>? crossedErrors;

  /// List of periods start before end.
  final List<String>? startTimeErrors;

  /// List of periods where from and to times are equal.
  final List<String>? equalTimesErrors;

  final Set<String>? periodErrors;

  final int? focusedDayIndex;

  final Placemark? address;
  final PlaceGeometry? placeGeometry;

  // Specialist working hours fields
  /// List of specialists with their working hours
  final List<User> specialists;

  /// Map of specialist ID to their custom working hours
  /// Key: specialist userId, Value: List of WeekDay for that specialist
  final Map<String, List<WeekDay>> specialistWeekDays;

  /// Map of specialist ID to their original working hours (for tracking changes)
  final Map<String, List<WeekDay>> originalSpecialistWeekDays;

  /// Currently expanded specialist ID (for UI expansion state)
  final String? expandedSpecialistId;

  /// Validation errors for specialist working hours
  /// Key format: "specialistId_dayName" for crossedErrors, startTimeErrors, equalTimesErrors
  /// Key format: "specialistId_dayIndex_periodIndex" for periodErrors
  final Map<String, List<String>> specialistCrossedErrors;
  final Map<String, List<String>> specialistStartTimeErrors;
  final Map<String, List<String>> specialistEqualTimesErrors;
  final Map<String, Set<String>> specialistPeriodErrors;

  /// Loading state for specialists
  final bool isLoadingSpecialists;

  /// Loading state for salon working hours
  final bool isLoadingSalon;

  /// Currently selected tab index for Admin tab bar (0 = Salon, 1 = Specialists)
  final int selectedTabIndex;

  /// Working hours grouped by user ID from API.
  /// Used to properly initialize specialist working hours.
  /// Key: user_id, Value: List of WeekDay for that user
  final Map<String, List<WeekDay>> workingHoursByUser;

  /// The owner's user ID (salon owner). Used to identify default salon hours.
  final String? ownerId;

  /// Set of specialist IDs that have been reset to salon defaults.
  /// These specialists' periods with IDs should be deleted on submit.
  final Set<String> resetSpecialistIds;

  /// Map of specialist ID to set of day indices that were explicitly reset to salon defaults.
  /// When a day is reset via the day reset button, we should not send delete requests
  /// for custom periods that existed in that day - only resetUserWorkingHours should be sent.
  /// Key: specialist userId, Value: Set of day indices (0-6) that were reset
  final Map<String, Set<int>> resetDaysBySpecialist;

  /// Set of user IDs (null for salon, specialistId for specialists) that failed to submit.
  /// Used for retry logic - only these will be resubmitted on next attempt.
  final Set<String?> failedSubmissions;

  /// Map of specialist ID to their excluded salon shifts (shifts that can be returned).
  /// Key: specialist userId, Value: List of WeekDay with excluded salon periods
  final Map<String, List<WeekDay>> excludedSalonShifts;

  /// Map of specialist ID to list of shift IDs to be returned (pending operation for submitForm).
  /// Key: specialist userId, Value: List of shift IDs to return
  final Map<String, List<String>> shiftsToReturn;

  /// Map of specialist ID to list of shift IDs to be excluded (pending operation for submitForm).
  /// Key: specialist userId, Value: List of shift IDs to exclude
  final Map<String, List<String>> shiftsToExclude;

  /// Map of specialist ID to list of replace operations to perform on submit.
  /// Each entry is a record: (dayIndex, excludedShiftId, customShifts, isOpen)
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
  shiftsToReplace;

  /// Map of specialist ID to list of replace operations that do not target
  /// an existing salon shift (no excludedShiftId). These should be sent
  /// to the replace endpoint without `excluded_shift_id` so the backend
  /// creates specialist-only shifts instead of creating salon shifts.
  final Map<
    String,
    List<({int dayIndex, List<Period> customShifts, bool isOpen})>
  >
  shiftsToReplaceWithoutExcluded;

  /// Map of specialist ID to shift IDs to toggle active status for.
  /// Used when we need to close/open existing custom shifts (PeriodType.customUserShift)
  /// without creating REPLACE operations against salon shifts.
  final Map<
    String,
    List<({int dayIndex, List<String> shiftIds, bool isActive})>
  >
  shiftsToToggle;

  /// Pending force update data for specialist working hours when 409 error occurs
  final _PendingForceUpdateData? pendingForceUpdateData;

  /// Pending force update data for salon working hours when 409 error occurs
  final _PendingSalonForceUpdateData? pendingSalonForceUpdateData;

  const OpeningHoursState({
    this.requestStatus = RequestStatus.initial,
    this.weekDays = const <WeekDay>[],
    this.originalWeekDays,
    this.crossedErrors,
    this.startTimeErrors,
    this.equalTimesErrors,
    this.periodErrors,
    this.focusedDayIndex,
    this.address,
    this.placeGeometry,
    // Specialist fields defaults
    this.specialists = const <User>[],
    this.specialistWeekDays = const <String, List<WeekDay>>{},
    this.originalSpecialistWeekDays = const <String, List<WeekDay>>{},
    this.expandedSpecialistId,
    this.specialistCrossedErrors = const <String, List<String>>{},
    this.specialistStartTimeErrors = const <String, List<String>>{},
    this.specialistEqualTimesErrors = const <String, List<String>>{},
    this.specialistPeriodErrors = const <String, Set<String>>{},
    this.isLoadingSpecialists = false,
    this.isLoadingSalon = true,
    this.selectedTabIndex = 0,
    this.workingHoursByUser = const <String, List<WeekDay>>{},
    this.ownerId,
    this.resetSpecialistIds = const <String>{},
    this.resetDaysBySpecialist = const <String, Set<int>>{},
    this.failedSubmissions = const <String?>{},
    this.excludedSalonShifts = const <String, List<WeekDay>>{},
    this.shiftsToReturn = const <String, List<String>>{},
    this.shiftsToExclude = const <String, List<String>>{},
    this.shiftsToReplace =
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
    this.shiftsToReplaceWithoutExcluded =
        const <
          String,
          List<({int dayIndex, List<Period> customShifts, bool isOpen})>
        >{},
    this.shiftsToToggle =
        const <
          String,
          List<({int dayIndex, List<String> shiftIds, bool isActive})>
        >{},
    this.pendingForceUpdateData,
    this.pendingSalonForceUpdateData,
  });

  OpeningHoursState copyWith({
    RequestStatus? requestStatus,
    List<WeekDay>? weekDays,
    List<WeekDay>? originalWeekDays,
    List<String>? crossedErrors,
    List<String>? startTimeErrors,
    List<String>? equalTimesErrors,
    Set<String>? periodErrors,
    int? focusedDayIndex,
    bool clearFocusedDayIndex = false,
    Placemark? address,
    PlaceGeometry? placeGeometry,
    // Specialist fields
    List<User>? specialists,
    Map<String, List<WeekDay>>? specialistWeekDays,
    Map<String, List<WeekDay>>? originalSpecialistWeekDays,
    String? expandedSpecialistId,
    bool clearExpandedSpecialistId = false,
    Map<String, List<String>>? specialistCrossedErrors,
    Map<String, List<String>>? specialistStartTimeErrors,
    Map<String, List<String>>? specialistEqualTimesErrors,
    Map<String, Set<String>>? specialistPeriodErrors,
    bool? isLoadingSpecialists,
    bool? isLoadingSalon,
    int? selectedTabIndex,
    Map<String, List<WeekDay>>? workingHoursByUser,
    String? ownerId,
    Set<String>? resetSpecialistIds,
    Map<String, Set<int>>? resetDaysBySpecialist,
    Set<String?>? failedSubmissions,
    Map<String, List<WeekDay>>? excludedSalonShifts,
    Map<String, List<String>>? shiftsToReturn,
    Map<String, List<String>>? shiftsToExclude,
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
    >?
    shiftsToReplace,
    Map<String, List<({int dayIndex, List<String> shiftIds, bool isActive})>>?
    shiftsToToggle,
    _PendingForceUpdateData? pendingForceUpdateData,
    bool clearPendingForceUpdateData = false,
    Map<String, List<({int dayIndex, List<Period> customShifts, bool isOpen})>>?
    shiftsToReplaceWithoutExcluded,
    _PendingSalonForceUpdateData? pendingSalonForceUpdateData,
    bool clearPendingSalonForceUpdateData = false,
  }) => OpeningHoursState(
    requestStatus: requestStatus ?? this.requestStatus,
    weekDays: weekDays ?? this.weekDays,
    originalWeekDays: originalWeekDays ?? this.originalWeekDays,
    crossedErrors: crossedErrors ?? this.crossedErrors,
    startTimeErrors: startTimeErrors ?? this.startTimeErrors,
    equalTimesErrors: equalTimesErrors ?? this.equalTimesErrors,
    periodErrors: periodErrors ?? this.periodErrors,
    focusedDayIndex: clearFocusedDayIndex
        ? null
        : focusedDayIndex ?? this.focusedDayIndex,
    address: address ?? this.address,
    placeGeometry: placeGeometry ?? this.placeGeometry,
    // Specialist fields
    specialists: specialists ?? this.specialists,
    specialistWeekDays: specialistWeekDays ?? this.specialistWeekDays,
    originalSpecialistWeekDays:
        originalSpecialistWeekDays ?? this.originalSpecialistWeekDays,
    expandedSpecialistId: clearExpandedSpecialistId
        ? null
        : expandedSpecialistId ?? this.expandedSpecialistId,
    specialistCrossedErrors:
        specialistCrossedErrors ?? this.specialistCrossedErrors,
    specialistStartTimeErrors:
        specialistStartTimeErrors ?? this.specialistStartTimeErrors,
    specialistEqualTimesErrors:
        specialistEqualTimesErrors ?? this.specialistEqualTimesErrors,
    specialistPeriodErrors:
        specialistPeriodErrors ?? this.specialistPeriodErrors,
    isLoadingSpecialists: isLoadingSpecialists ?? this.isLoadingSpecialists,
    isLoadingSalon: isLoadingSalon ?? this.isLoadingSalon,
    selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
    workingHoursByUser: workingHoursByUser ?? this.workingHoursByUser,
    ownerId: ownerId ?? this.ownerId,
    resetSpecialistIds: resetSpecialistIds ?? this.resetSpecialistIds,
    resetDaysBySpecialist: resetDaysBySpecialist ?? this.resetDaysBySpecialist,
    failedSubmissions: failedSubmissions ?? this.failedSubmissions,
    excludedSalonShifts: excludedSalonShifts ?? this.excludedSalonShifts,
    shiftsToReturn: shiftsToReturn ?? this.shiftsToReturn,
    shiftsToExclude: shiftsToExclude ?? this.shiftsToExclude,
    shiftsToReplace: shiftsToReplace ?? this.shiftsToReplace,
    shiftsToReplaceWithoutExcluded:
        shiftsToReplaceWithoutExcluded ?? this.shiftsToReplaceWithoutExcluded,
    shiftsToToggle: shiftsToToggle ?? this.shiftsToToggle,
    pendingForceUpdateData: clearPendingForceUpdateData
        ? null
        : pendingForceUpdateData ?? this.pendingForceUpdateData,
    pendingSalonForceUpdateData: clearPendingSalonForceUpdateData
        ? null
        : pendingSalonForceUpdateData ?? this.pendingSalonForceUpdateData,
  );
  bool get isThereAnyChanges {
    // Check salon hours changes
    if (_areSalonHoursChanged) {
      return true;
    }

    // Check specialist hours changes
    if (_areSpecialistHoursChanged) {
      return true;
    }

    return false;
  }

  bool get _areSalonHoursChanged {
    // If no original data, treat as changed (initial state)
    if (originalWeekDays == null || originalWeekDays!.isEmpty) {
      return weekDays.isNotEmpty;
    }

    if (weekDays.length != originalWeekDays!.length) {
      return true;
    }

    for (int i = 0; i < weekDays.length; i++) {
      final WeekDay currentDay = weekDays[i];
      final WeekDay originalDay = originalWeekDays![i];

      if (currentDay.isOpen != originalDay.isOpen) {
        return true;
      }

      if (currentDay.periods.length != originalDay.periods.length) {
        return true;
      }

      // Skip period time comparison only if both days are closed AND have no periods
      if (!currentDay.isOpen &&
          !originalDay.isOpen &&
          currentDay.periods.isEmpty &&
          originalDay.periods.isEmpty) {
        continue;
      }

      for (int j = 0; j < currentDay.periods.length; j++) {
        final Period currentPeriod = currentDay.periods[j];
        final Period originalPeriod = originalDay.periods[j];

        if (currentPeriod.from.hour != originalPeriod.from.hour ||
            currentPeriod.from.minute != originalPeriod.from.minute ||
            currentPeriod.to.hour != originalPeriod.to.hour ||
            currentPeriod.to.minute != originalPeriod.to.minute) {
          return true;
        }
      }
    }
    return false;
  }

  bool get _areSpecialistHoursChanged {
    for (final String specialistId in specialistWeekDays.keys) {
      final List<WeekDay>? currentDays = specialistWeekDays[specialistId];
      final List<WeekDay>? originalDays =
          originalSpecialistWeekDays[specialistId];

      if (currentDays == null || originalDays == null) {
        continue;
      }
      if (currentDays.length != originalDays.length) {
        return true;
      }

      for (int i = 0; i < currentDays.length; i++) {
        final WeekDay currentDay = currentDays[i];
        final WeekDay originalDay = originalDays[i];

        if (currentDay.isOpen != originalDay.isOpen) {
          return true;
        }

        if (currentDay.periods.length != originalDay.periods.length) {
          return true;
        }

        // Skip period time comparison only if both days are closed AND have no periods
        if (!currentDay.isOpen &&
            !originalDay.isOpen &&
            currentDay.periods.isEmpty &&
            originalDay.periods.isEmpty) {
          continue;
        }

        for (int j = 0; j < currentDay.periods.length; j++) {
          final Period currentPeriod = currentDay.periods[j];
          final Period originalPeriod = originalDay.periods[j];

          if (currentPeriod.from.hour != originalPeriod.from.hour ||
              currentPeriod.from.minute != originalPeriod.from.minute ||
              currentPeriod.to.hour != originalPeriod.to.hour ||
              currentPeriod.to.minute != originalPeriod.to.minute) {
            return true;
          }
        }
      }
    }
    return false;
  }

  /// Check if a specific specialist has changes from the salon default hours
  bool hasSpecialistChangesFromSalon(String specialistId) {
    final List<WeekDay>? specialistDays = specialistWeekDays[specialistId];
    if (specialistDays == null) {
      return false;
    }
    if (specialistDays.length != weekDays.length) {
      return true;
    }

    for (int i = 0; i < specialistDays.length; i++) {
      final WeekDay specialistDay = specialistDays[i];
      final WeekDay salonDay = weekDays[i];

      if (specialistDay.isOpen != salonDay.isOpen) {
        return true;
      }
      if (!specialistDay.isOpen && !salonDay.isOpen) {
        continue;
      }
      if (specialistDay.periods.length != salonDay.periods.length) {
        return true;
      }

      for (int j = 0; j < specialistDay.periods.length; j++) {
        final Period sPeriod = specialistDay.periods[j];
        final Period salPeriod = salonDay.periods[j];

        if (sPeriod.from.hour != salPeriod.from.hour ||
            sPeriod.from.minute != salPeriod.from.minute ||
            sPeriod.to.hour != salPeriod.to.hour ||
            sPeriod.to.minute != salPeriod.to.minute) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  List<Object?> get props => <Object?>[
    requestStatus,
    weekDays,
    originalWeekDays,
    crossedErrors,
    startTimeErrors,
    equalTimesErrors,
    periodErrors,
    focusedDayIndex,
    address,
    placeGeometry,
    // Specialist fields
    specialists,
    specialistWeekDays,
    originalSpecialistWeekDays,
    expandedSpecialistId,
    specialistCrossedErrors,
    specialistStartTimeErrors,
    specialistEqualTimesErrors,
    specialistPeriodErrors,
    isLoadingSpecialists,
    isLoadingSalon,
    selectedTabIndex,
    workingHoursByUser,
    ownerId,
    resetSpecialistIds,
    failedSubmissions,
    excludedSalonShifts,
    shiftsToReturn,
    shiftsToExclude,
    shiftsToReplace,
    shiftsToReplaceWithoutExcluded,
    shiftsToToggle,
    pendingForceUpdateData,
    pendingSalonForceUpdateData,
  ];
}
