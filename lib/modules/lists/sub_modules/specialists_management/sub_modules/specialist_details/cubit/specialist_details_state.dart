part of 'specialist_details_cubit.dart';

class SpecialistDetailsState extends Equatable {
  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;
  final List<Contract> contracts;
  final User specialist;
  final List<Incentive> incentives;

  const SpecialistDetailsState({
    required this.specialist,
    this.moduleStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.contracts = const <Contract>[],
    this.incentives = const <Incentive>[],
  });

  SpecialistDetailsState copyWith({
    User? specialist,
    RequestStatus? moduleStatus,
    RequestStatus? requestStatus,
    List<Contract>? contracts,
    List<Incentive>? incentives,
  }) =>
      SpecialistDetailsState(
        specialist: specialist ?? this.specialist,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        contracts: contracts ?? this.contracts,
        incentives: incentives ?? this.incentives,
      );

  @override
  List<Object?> get props => <Object?>[
        specialist,
        moduleStatus,
        requestStatus,
        contracts,
        incentives,
      ];
}
