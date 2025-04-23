part of 'new_contract_cubit.dart';

class NewContractState extends Equatable {
  final RequestStatus requestStatus;
  final ContractType contractType;

  final double salary;
  final double percentage;

  const NewContractState({
    this.requestStatus = RequestStatus.initial,
    this.contractType = ContractType.salary_only,
    this.salary = 0,
    this.percentage = 0,
  });

  NewContractState copyWith({
    RequestStatus? requestStatus,
    ContractType? contractType,
    double? salary,
    double? percentage,
  }) =>
      NewContractState(
        requestStatus: requestStatus ?? this.requestStatus,
        contractType: contractType ?? this.contractType,
        salary: salary ?? this.salary,
        percentage: percentage ?? this.percentage,
      );

  @override
  List<Object> get props => <Object>[
        requestStatus,
        contractType,
        salary,
        percentage,
      ];
}
