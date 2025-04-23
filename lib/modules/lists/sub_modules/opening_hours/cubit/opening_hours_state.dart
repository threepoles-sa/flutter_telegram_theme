part of 'opening_hours_cubit.dart';

class OpeningHoursState extends Equatable {
  final RequestStatus requestStatus;
  final List<WeekDay> weekDays;

  /// List of crossed errors in day periods.
  /// Contains names of days with crossed periods.
  final List<String>? crossedErrors;

  /// List of periods start before end.
  final List<String>? startTimeErrors;

  final int? focusedDayIndex;

  final Placemark? address;
  final PlaceGeometry? placeGeometry;

  const OpeningHoursState({
    this.requestStatus = RequestStatus.initial,
    this.weekDays = const <WeekDay>[],
    this.crossedErrors,
    this.startTimeErrors,
    this.focusedDayIndex,
    this.address,
    this.placeGeometry,
  });

  OpeningHoursState copyWith({
    RequestStatus? requestStatus,
    List<WeekDay>? weekDays,
    List<String>? crossedErrors,
    List<String>? startTimeErrors,
    int? focusedDayIndex,
    bool clearFocusedDayIndex = false,
    Placemark? address,
    PlaceGeometry? placeGeometry,
  }) =>
      OpeningHoursState(
        requestStatus: requestStatus ?? this.requestStatus,
        weekDays: weekDays ?? this.weekDays,
        crossedErrors: crossedErrors ?? this.crossedErrors,
        startTimeErrors: startTimeErrors ?? this.startTimeErrors,
        focusedDayIndex: clearFocusedDayIndex
            ? null
            : focusedDayIndex ?? this.focusedDayIndex,
        address: address ?? this.address,
        placeGeometry: placeGeometry ?? this.placeGeometry,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        weekDays,
        crossedErrors,
        startTimeErrors,
        focusedDayIndex,
        address,
        placeGeometry,
      ];
}
