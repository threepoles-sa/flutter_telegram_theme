part of 'opening_hours_cubit.dart';

class OpeningHoursState extends Equatable {
  final RequestStatus requestStatus;
  final List<WeekDay> weekDays;

  /// Map of invalid periods
  /// Key: index of week day
  /// Value: list of invalid periods
  final Map<int, List<Period>>? crossedPeriods;

  /// Map of invalid periods
  /// Key: index of week day
  /// Value: list of invalid periods
  final Map<int, List<Period>>? startTimeErrorPeriods;

  const OpeningHoursState({
    this.requestStatus = RequestStatus.initial,
    this.weekDays = const <WeekDay>[],
    this.crossedPeriods,
    this.startTimeErrorPeriods,
  });

  OpeningHoursState copyWith({
    RequestStatus? requestStatus,
    List<WeekDay>? weekDays,
    Map<int, List<Period>>? crossedPeriods,
    Map<int, List<Period>>? startTimeErrorPeriods,
  }) =>
      OpeningHoursState(
        requestStatus: requestStatus ?? this.requestStatus,
        weekDays: weekDays ?? this.weekDays,
        crossedPeriods: crossedPeriods ?? this.crossedPeriods,
        startTimeErrorPeriods:
            startTimeErrorPeriods ?? this.startTimeErrorPeriods,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        weekDays,
        crossedPeriods,
        startTimeErrorPeriods,
      ];
}
