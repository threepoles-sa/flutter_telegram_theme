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
  );

  bool get isThereAnyChanges {
    if (originalWeekDays == null || originalWeekDays!.isEmpty) {
      return true;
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

      if (!currentDay.isOpen && !originalDay.isOpen) {
        continue;
      }

      if (currentDay.periods.length != originalDay.periods.length) {
        return true;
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
  ];
}
