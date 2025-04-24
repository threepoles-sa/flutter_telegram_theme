part of 'specialist_details_cubit.dart';

class SpecialistDetailsState extends Equatable {
  final RequestStatus moduleStatus;
  final RequestStatus requestStatus;
  final User specialist;
  final QueryList<Contract> queryContracts;
  final QueryList<Incentive> queryIncentives;

  const SpecialistDetailsState({
    required this.specialist,
    this.moduleStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.queryContracts = const QueryList<Contract>(),
    this.queryIncentives = const QueryList<Incentive>(),
  });

  SpecialistDetailsState copyWith({
    User? specialist,
    RequestStatus? moduleStatus,
    RequestStatus? requestStatus,
    QueryList<Contract>? queryContracts,
    QueryList<Incentive>? queryIncentives,
  }) =>
      SpecialistDetailsState(
        specialist: specialist ?? this.specialist,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        queryContracts: queryContracts ?? this.queryContracts,
        queryIncentives: queryIncentives ?? this.queryIncentives,
      );

  @override
  List<Object?> get props => <Object?>[
        specialist,
        moduleStatus,
        requestStatus,
        queryContracts,
        queryIncentives,
      ];
}
