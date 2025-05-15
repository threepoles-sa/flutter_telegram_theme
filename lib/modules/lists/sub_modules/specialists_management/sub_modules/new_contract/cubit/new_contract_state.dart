part of 'new_contract_cubit.dart';

class NewContractState extends Equatable {
  final RequestStatus requestStatus;
  final ContractType contractType;
  final double salary;
  final double percentage;
  final Contract? originalContract;

  const NewContractState({
    this.requestStatus = RequestStatus.initial,
    this.contractType = ContractType.salary_only,
    this.salary = 0,
    this.percentage = 0,
    this.originalContract,
  });

  NewContractState copyWith({
    RequestStatus? requestStatus,
    ContractType? contractType,
    double? salary,
    double? percentage,
    Contract? originalContract,
  }) =>
      NewContractState(
        requestStatus: requestStatus ?? this.requestStatus,
        contractType: contractType ?? this.contractType,
        salary: salary ?? this.salary,
        percentage: percentage ?? this.percentage,
        originalContract: originalContract ?? this.originalContract,
      );

  bool get isThereAnyChanges {
    if (originalContract == null) {
      if (contractType.isSalaryOnly) {
        return salary > 0;
      } else if (contractType.isPercentageOnly) {
        return percentage > 0;
      } else {
        return salary > 0 && percentage > 0;
      }
    }

    if (contractType != originalContract!.type) {
      return true;
    }

    if (contractType.isSalaryOnly) {
      return salary != originalContract!.salary;
    }

    if (contractType.isPercentageOnly) {
      return percentage != originalContract!.percentage;
    }

    return salary != originalContract!.salary ||
        percentage != originalContract!.percentage;
  }

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        contractType,
        salary,
        percentage,
        originalContract,
      ];
}
