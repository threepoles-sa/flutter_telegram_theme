import 'package:injectable/injectable.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/user.dart';

/// Global callback manager for handling data editing/creating events
/// Provides a centralized way to manage callbacks across the application
@lazySingleton
class CallbackManager {
  // Specialist callbacks
  final List<void Function(User? specialist)> _onSpecialistAdded = [];
  final List<void Function(User? specialist)> _onSpecialistUpdated = [];

  // Contract callbacks
  final List<void Function(Contract? contract)> _onContractAdded = [];
  final List<void Function(Contract? contract)> _onContractUpdated = [];

  // Incentive callbacks
  final List<void Function(Incentive? incentive)> _onIncentiveAdded = [];
  final List<void Function(Incentive? incentive)> _onIncentiveUpdated = [];

  // Register callbacks
  void registerSpecialistAddedCallback(
    void Function(User? specialist) callback,
  ) {
    _onSpecialistAdded.add(callback);
  }

  void registerSpecialistUpdatedCallback(
    void Function(User? specialist) callback,
  ) {
    _onSpecialistUpdated.add(callback);
  }

  void registerContractAddedCallback(
    void Function(Contract? contract) callback,
  ) {
    _onContractAdded.add(callback);
  }

  void registerContractUpdatedCallback(
    void Function(Contract? contract) callback,
  ) {
    _onContractUpdated.add(callback);
  }

  void registerIncentiveAddedCallback(
    void Function(Incentive? incentive) callback,
  ) {
    _onIncentiveAdded.add(callback);
  }

  void registerIncentiveUpdatedCallback(
    void Function(Incentive? incentive) callback,
  ) {
    _onIncentiveUpdated.add(callback);
  }

  // Unregister callbacks
  void unregisterSpecialistAddedCallback(
    void Function(User? specialist) callback,
  ) {
    _onSpecialistAdded.remove(callback);
  }

  void unregisterSpecialistUpdatedCallback(
    void Function(User? specialist) callback,
  ) {
    _onSpecialistUpdated.remove(callback);
  }

  void unregisterContractAddedCallback(
    void Function(Contract? contract) callback,
  ) {
    _onContractAdded.remove(callback);
  }

  void unregisterContractUpdatedCallback(
    void Function(Contract? contract) callback,
  ) {
    _onContractUpdated.remove(callback);
  }

  void unregisterIncentiveAddedCallback(
    void Function(Incentive? incentive) callback,
  ) {
    _onIncentiveAdded.remove(callback);
  }

  void unregisterIncentiveUpdatedCallback(
    void Function(Incentive? incentive) callback,
  ) {
    _onIncentiveUpdated.remove(callback);
  }

  // Trigger callbacks
  void notifySpecialistAdded(User? specialist) {
    for (final callback in _onSpecialistAdded) {
      callback(specialist);
    }
  }

  void notifySpecialistUpdated(User? specialist) {
    for (final callback in _onSpecialistUpdated) {
      callback(specialist);
    }
  }

  void notifyContractAdded(Contract? contract) {
    for (final callback in _onContractAdded) {
      callback(contract);
    }
  }

  void notifyContractUpdated(Contract? contract) {
    for (final callback in _onContractUpdated) {
      callback(contract);
    }
  }

  void notifyIncentiveAdded(Incentive? incentive) {
    for (final callback in _onIncentiveAdded) {
      callback(incentive);
    }
  }

  void notifyIncentiveUpdated(Incentive? incentive) {
    for (final callback in _onIncentiveUpdated) {
      callback(incentive);
    }
  }

  // Clear all callbacks (useful for cleanup/testing)
  void clear() {
    _onSpecialistAdded.clear();
    _onSpecialistUpdated.clear();
    _onContractAdded.clear();
    _onContractUpdated.clear();
    _onIncentiveAdded.clear();
    _onIncentiveUpdated.clear();
  }
}
