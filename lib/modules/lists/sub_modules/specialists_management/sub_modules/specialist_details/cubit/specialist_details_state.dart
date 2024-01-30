part of 'specialist_details_cubit.dart';

class SpecialistDetailsState extends Equatable {
  final RequestStatus moduleStatus;
  final Contract? contract;

  const SpecialistDetailsState({
    this.moduleStatus = RequestStatus.initial,
    this.contract,
  });

  SpecialistDetailsState copyWith({
    RequestStatus? moduleStatus,
    Contract? contract,
  }) =>
      SpecialistDetailsState(
        moduleStatus: moduleStatus ?? this.moduleStatus,
        contract: contract ?? this.contract,
      );

  @override
  List<Object?> get props => <Object?>[
        moduleStatus,
        contract,
      ];
}
