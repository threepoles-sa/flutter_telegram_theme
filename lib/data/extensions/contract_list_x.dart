import 'package:collection/collection.dart';
import 'package:salon_template/data/models/contract.dart';

extension ContractListX on List<Contract> {
  /// Get previous [Contract] from the list.
  Contract? getPrevious(Contract contract) {
    final int index = indexOf(contract);
    if (index > 0) {
      return this[index - 1];
    }
    return null;
  }

  /// Get next [Contract] from the list.
  /// Get next [Contract] from the list.
  Contract? getNext(Contract contract) {
    final int index = indexOf(contract);
    if (index < length - 1) {
      return this[index + 1];
    }
    return null;
  }

  /// Filter [Contract] by [startDate] and [endDate].
  List<Contract> filterByDate(DateTime? startDate, DateTime? endDate) {
    if (startDate == null || endDate == null) {
      return this;
    }
    return where((Contract contract) {
      final DateTime contractDate = contract.createdTime;
      return contractDate.isAfter(startDate) &&
          contractDate.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  /// Get active [Contract] from the list.
  List<Contract> getActive() =>
      where((Contract contract) => contract.isActive).toList();

  /// Is contains a contract type of salary & percentage of income.
  // bool get isContainsSalaryAndPercentage =>
  //     any((Contract contract) => contract.isSalaryAndPercentage);

  /// Is contains a contract type of salary only.
  bool get isContainsSalaryOnly =>
      any((Contract contract) => contract.isSalaryOnly);

  /// Is contains a contract type of percentage only.
  bool get isContainsPercentageOnly =>
      any((Contract contract) => contract.isPercentageOnly);

  /// Get the first [Contract] with a type of salary & percentage of income.
  Contract? get salaryContract => firstWhereOrNull(
        (Contract contract) => contract.isSalaryOnly,
      );

  /// Get the first [Contract] with a type of percentage only.
  Contract? get percentageContract => firstWhereOrNull(
        (Contract contract) => contract.isPercentageOnly,
      );
}
