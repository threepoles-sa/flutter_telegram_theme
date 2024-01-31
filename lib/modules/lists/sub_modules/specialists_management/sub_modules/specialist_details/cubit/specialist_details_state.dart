part of 'specialist_details_cubit.dart';

class SpecialistDetailsState extends Equatable {
  final RequestStatus moduleStatus;
  final Contract? contract;
  final User specialist;
  final List<Incentive> incentives;

  const SpecialistDetailsState({
    required this.specialist,
    this.moduleStatus = RequestStatus.initial,
    this.contract,
    this.incentives = const <Incentive>[],
  });

  SpecialistDetailsState copyWith({
    User? specialist,
    RequestStatus? moduleStatus,
    Contract? contract,
    List<Incentive>? incentives,
  }) =>
      SpecialistDetailsState(
        specialist: specialist ?? this.specialist,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        contract: contract ?? this.contract,
        incentives: incentives ?? this.incentives,
      );

  @override
  List<Object?> get props => <Object?>[
        specialist,
        moduleStatus,
        contract,
        incentives,
      ];
}
