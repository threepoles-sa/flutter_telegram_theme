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
}
