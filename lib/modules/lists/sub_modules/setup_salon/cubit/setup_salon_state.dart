part of 'setup_salon_cubit.dart';

final class SetupSalonState extends Equatable {
  final bool isSpecialistDone;
  final bool isServicesDone;
  final bool isWorkingHoursDone;

  /// The percentage of the setup completion.
  /// The value is between 0 and 1.
  /// 0 means no setup is completed.
  /// 1 means all the setup is completed.
  double get progressPercentage =>
      (isSpecialistDone ? 1 : 0) +
      (isServicesDone ? 1 : 0) +
      (isWorkingHoursDone ? 1 : 0);

  const SetupSalonState({
    required this.isSpecialistDone,
    required this.isServicesDone,
    required this.isWorkingHoursDone,
  });

  SetupSalonState copyWith({
    bool? isSpecialistDone,
    bool? isServicesDone,
    bool? isWorkingHoursDone,
  }) =>
      SetupSalonState(
        isSpecialistDone: isSpecialistDone ?? this.isSpecialistDone,
        isServicesDone: isServicesDone ?? this.isServicesDone,
        isWorkingHoursDone: isWorkingHoursDone ?? this.isWorkingHoursDone,
      );

  @override
  List<Object> get props => <Object>[
        isSpecialistDone,
        isServicesDone,
        isWorkingHoursDone,
      ];
}
