part of 'specialists_management_cubit.dart';

class SpecialistsManagementState extends Equatable {
  final RequestStatus moduleStatus;
  final Map<String, RequestStatus> specialistAvailabilityStatus;
  final List<User> specialists;

  const SpecialistsManagementState({
    this.moduleStatus = RequestStatus.initial,
    this.specialists = const <User>[],
    this.specialistAvailabilityStatus = const <String, RequestStatus>{},
  });

  SpecialistsManagementState copyWith({
    RequestStatus? moduleStatus,
    List<User>? specialists,
    Map<String, RequestStatus>? specialistAvailabilityStatus,
  }) =>
      SpecialistsManagementState(
        moduleStatus: moduleStatus ?? this.moduleStatus,
        specialists: specialists ?? this.specialists,
        specialistAvailabilityStatus:
            specialistAvailabilityStatus ?? this.specialistAvailabilityStatus,
      );

  @override
  List<Object?> get props => <Object?>[
        moduleStatus,
        specialists,
        specialistAvailabilityStatus,
      ];
}
