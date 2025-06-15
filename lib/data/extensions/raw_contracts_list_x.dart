import 'package:collection/collection.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/raw_contract.dart';

extension RawContractsListX on List<RawContract> {
  /// This extension method on List<RawContract> converts the list of RawContracts to a list of Contracts.
  /// It iterates over each RawContract in the list and checks if there is an existing Contract with the same creation time and specialistId.
  /// If such a Contract exists, it checks the type of the RawContract and the existing Contract and updates the Contract accordingly.
  /// If no such Contract exists, it creates a new Contract from the RawContract and adds it to the list of Contracts.
  /// The method returns the list of Contracts.
  List<Contract> get toContracts {
    // Initialize an empty list of Contracts
    final List<Contract> contracts = <Contract>[];

    // Iterate over each RawContract in the list
    for (final RawContract rawContract in this) {
      // Check if there is an existing Contract with the same creation time and specialistId
      final Contract? contract = contracts.firstWhereOrNull(
        (Contract contract) =>
            contract.createdTime.isAtSameMomentAs(rawContract.createdTime) &&
            contract.specialistId == rawContract.specialistId,
      );
      // If such a Contract exists
      if (contract != null) {
        // If the RawContract is of type salary and the existing Contract is of type percentage
        if (rawContract.isSalaryOnly && contract.isPercentageOnly) {
          // Remove the existing Contract from the list
          contracts.remove(contract);
          // Add a new Contract with type salary_percentage_of_income to the list
          contracts.add(
            Contract(
              salaryId: rawContract.id,
              percentageId: contract.percentageId,
              specialistId: contract.specialistId,
              createdTime: contract.createdTime,
              type: ContractType.salary_percentage_of_income,
              salary: rawContract.amount,
              percentage: contract.percentage,
              deactivatedTime: rawContract.deactivatedTime,
              isActive: rawContract.isActive,
            ),
          );
        }
        // If the RawContract is of type percentage and the existing Contract is of type salary
        else if (rawContract.isPercentageOnly && contract.isSalaryOnly) {
          // Remove the existing Contract from the list
          contracts.remove(contract);
          // Add a new Contract with type salary_percentage_of_income to the list
          contracts.add(
            Contract(
              salaryId: contract.salaryId,
              percentageId: rawContract.id,
              specialistId: contract.specialistId,
              createdTime: contract.createdTime,
              type: ContractType.salary_percentage_of_income,
              salary: contract.salary,
              percentage: rawContract.amount,
              deactivatedTime: rawContract.deactivatedTime,
              isActive: rawContract.isActive,
            ),
          );
        }
        // If the RawContract and the existing Contract are of different types
        else {
          // Add a new Contract to the list
          contracts.add(
            Contract(
              salaryId: rawContract.type.isSalaryOnly ? rawContract.id : null,
              percentageId:
                  rawContract.type.isPercentageOnly ? rawContract.id : null,
              specialistId: rawContract.specialistId,
              createdTime: rawContract.createdTime,
              type: rawContract.type,
              salary: rawContract.type.isSalaryOnly ? rawContract.amount : 0,
              percentage:
                  rawContract.type.isPercentageOnly ? rawContract.amount : 0,
              deactivatedTime: rawContract.deactivatedTime,
              isActive: rawContract.isActive,
            ),
          );
        }
      }
      // If no such Contract exists
      else {
        // Add a new Contract to the list
        contracts.add(
          Contract(
            salaryId: rawContract.type.isSalaryOnly ? rawContract.id : null,
            percentageId:
                rawContract.type.isPercentageOnly ? rawContract.id : null,
            specialistId: rawContract.specialistId,
            createdTime: rawContract.createdTime,
            type: rawContract.type,
            salary: rawContract.type.isSalaryOnly ? rawContract.amount : 0,
            percentage:
                rawContract.type.isPercentageOnly ? rawContract.amount : 0,
            deactivatedTime: rawContract.deactivatedTime,
            isActive: rawContract.isActive,
          ),
        );
      }
    }

    // Return the list of Contracts
    return contracts;
  }
}
