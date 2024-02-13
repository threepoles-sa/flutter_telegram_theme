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
}
