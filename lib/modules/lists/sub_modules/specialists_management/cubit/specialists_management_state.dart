part of 'specialists_management_cubit.dart';

class SpecialistsManagementState extends Equatable {
  final RequestStatus moduleStatus;
  final List<User> specialists;

  const SpecialistsManagementState({
    this.moduleStatus = RequestStatus.initial,
    this.specialists = const <User>[],
  });

  SpecialistsManagementState copyWith({
    RequestStatus? moduleStatus,
    List<User>? specialists,
  }) =>
      SpecialistsManagementState(
        moduleStatus: moduleStatus ?? this.moduleStatus,
        specialists: specialists ?? this.specialists,
      );

  @override
  List<Object?> get props => <Object?>[
        moduleStatus,
        specialists,
      ];
}
