import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/extensions/contract_list_x.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/services/callback_manager.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

part 'specialist_details_state.dart';

class SpecialistDetailsCubit extends Cubit<SpecialistDetailsState> {
  final UserRepository _userRepository;

  final CallbackManager _callbackManager = GetIt.I<CallbackManager>();

  SpecialistDetailsCubit(this._userRepository, {required User specialist})
    : super(
        SpecialistDetailsState(
          specialist: specialist,
          moduleStatus: RequestStatus.loading,
        ),
      ) {
    // Register callbacks
    _callbackManager.registerContractAddedCallback(_handleContractAdded);
    _callbackManager.registerIncentiveAddedCallback(_handleIncentiveAdded);
    _callbackManager.registerSpecialistUpdatedCallback(
      _handleSpecialistUpdated,
    );

    initData();
  }

  void _handleContractAdded(Contract? contract) {
    if (contract == null || isClosed) return;
    if (contract.specialistId == state.specialist.id) {
      addContract(contract);
    }
  }

  void _handleIncentiveAdded(Incentive? incentive) {
    if (incentive == null || isClosed) return;
    if (incentive.specialistId == state.specialist.id) {
      addIncentive(incentive);
    }
  }

  void _handleSpecialistUpdated(User? updated) {
    if (updated == null || isClosed) return;
    if (updated.id == state.specialist.id) {
      updateSpecialist(specialist: updated);
    }
  }

  Future<void> initData() async {
    await Future.wait(<Future<void>>[getContracts(), getIncentives()]);
    emit(state.copyWith(moduleStatus: RequestStatus.success));
  }

  Future<Either<ApiException, User>> changeRole({
    required UserRole role,
  }) async {
    final User oldSpecialist = state.specialist;

    // Toggle role: add if not present, remove if present
    final List<UserRole> currentRoles = List<UserRole>.from(
      oldSpecialist.roles,
    );
    final bool hasRole = currentRoles.any((r) => r.value == role.value);

    if (hasRole) {
      // Prevent removing the last role - user must have at least one role
      if (currentRoles.length <= 1) {
        return Left<ApiException, User>(
          ApiException(LocaleKeys.at_least_one_role_required.tr(), null, null),
        );
      }
      currentRoles.removeWhere((r) => r.value == role.value);
    } else {
      currentRoles.add(role);
    }

    final User updatedSpecialist = state.specialist.copyWith(
      roles: currentRoles,
    );

    if (updatedSpecialist.id.isBlank) {
      return Left<ApiException, User>(
        ApiException(LocaleKeys.error_happened.tr(), null, null),
      );
    }

    emit(state.copyWith(specialist: updatedSpecialist));

    return _userRepository
        .setUserRole(userId: updatedSpecialist.id ?? '', roles: currentRoles)
        .then(
          (Either<ApiException, void> value) => value.fold((ApiException l) {
            // Revert on error
            emit(state.copyWith(specialist: oldSpecialist));
            return Left<ApiException, User>(l);
          }, (r) => Right<ApiException, User>(state.specialist)),
        );
  }

  Future<Either<String, Incentive>> cancelIncentive(Incentive incentive) async {
    try {
      return await _userRepository
          .cancelIncentive(incentive.id ?? '')
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => Left<String, Incentive>(l.message),
              (r) {
                final Incentive updatedIncentive = incentive.copyWith(
                  deletedAt: DateTime.now(),
                );

                removeIncentive(updatedIncentive);
                return Right<String, Incentive>(updatedIncentive);
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
      return Left<String, Incentive>(LocaleKeys.error_happened.tr());
    }
  }

  void updateIncentive(Incentive incentive) {
    final List<Incentive> incentives =
        state.queryIncentives?.data.toList() ?? <Incentive>[];
    final int index = incentives.indexWhere(
      (Incentive e) => e.id == incentive.id,
    );
    incentives[index] = incentive;
    emit(
      state.copyWith(
        queryIncentives: state.queryIncentives?.copyWith(data: incentives),
      ),
    );
  }

  /// Remove incentive from the list
  void removeIncentive(Incentive incentive) {
    final List<Incentive> incentives =
        state.queryIncentives?.data.toList() ?? <Incentive>[];
    incentives.removeWhere((Incentive e) => e.id == incentive.id);
    emit(
      state.copyWith(
        queryIncentives: state.queryIncentives?.copyWith(data: incentives),
      ),
    );
  }

  Future<void> getContracts() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      await _userRepository
          .getUserContracts(userId: state.specialist.id ?? '')
          .then(
            (Either<ApiException, QueryList<Contract>> value) => value.fold(
              (ApiException l) => emit(state.copyWith()),
              (QueryList<Contract> r) =>
                  emit(state.copyWith(queryContracts: r)),
            ),
          );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
    }
  }

  Future<void> getIncentives() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      await _userRepository
          .getIncentives(userId: state.specialist.id ?? '')
          .then(
            (Either<ApiException, QueryList<Incentive>> value) => value.fold(
              (ApiException l) => null,
              (QueryList<Incentive> r) =>
                  emit(state.copyWith(queryIncentives: r)),
            ),
          );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
    }
  }

  void updateSpecialist({required User specialist}) {
    emit(state.copyWith(specialist: specialist));
  }

  /// Add new contract in the first index of the list
  void addContract(Contract contract) {
    final List<Contract> contracts =
        state.queryContracts?.data.toList() ?? <Contract>[];
    contracts.insert(0, contract);
    emit(
      state.copyWith(
        queryContracts:
            state.queryContracts?.copyWith(data: contracts) ??
            QueryList<Contract>(data: contracts),
      ),
    );
  }

  /// Add new incentive in the first index of the list
  void addIncentive(Incentive incentive) {
    final List<Incentive> incentives =
        state.queryIncentives?.data.toList() ?? <Incentive>[];
    incentives.insert(0, incentive);
    emit(
      state.copyWith(
        queryIncentives:
            state.queryIncentives?.copyWith(data: incentives) ??
            QueryList<Incentive>(data: incentives),
      ),
    );
  }

  @override
  Future<void> close() async {
    // Unregister callbacks
    _callbackManager.unregisterContractAddedCallback(_handleContractAdded);
    _callbackManager.unregisterIncentiveAddedCallback(_handleIncentiveAdded);
    _callbackManager.unregisterSpecialistUpdatedCallback(
      _handleSpecialistUpdated,
    );
    return super.close();
  }

  /// Update contract in the list and repository
  void updateContracts() {
    final List<Contract> contracts =
        state.queryContracts?.data.toList() ?? <Contract>[];

    // Set all contracts to inactive
    final List<Contract> updatedContracts = contracts
        .map((Contract e) => e.copyWith(isActive: false))
        .toList();

    emit(
      state.copyWith(
        queryContracts: state.queryContracts?.copyWith(data: updatedContracts),
      ),
    );
  }

  /// Delete a contract from the list and repository
  Future<String?> deleteCurrentContract() async {
    final Contract? activeContract = state.queryContracts?.data.getActive;

    if (activeContract == null) {
      return null; // No active contract to delete
    }
    String? errorMessage;

    List<String> contractIds = <String>[];
    if (activeContract.isSalaryOnly && activeContract.salaryId != null) {
      contractIds.add(activeContract.salaryId!);
    } else if (activeContract.isPercentageOnly &&
        activeContract.percentageId != null) {
      contractIds.add(activeContract.percentageId!);
    } else {
      if (activeContract.salaryId != null &&
          activeContract.percentageId != null) {
        contractIds.add(activeContract.salaryId!);
        contractIds.add(activeContract.percentageId!);
      }
    }
    if (contractIds.isNotEmpty) {
      // Call repository to delete contract using salaryId
      await _userRepository
          .cancelContract(contractIds)
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => errorMessage = l.message,
              (_) => null,
            ),
          );
    } else {
      errorMessage = LocaleKeys.error_happened.tr();
    }

    if (errorMessage != null) {
      return errorMessage;
    } else {
      // Update current contracts status
      updateContracts();

      // Notify listeners about updated (deactivated) contract
      try {
        _callbackManager.notifyContractUpdated(
          activeContract.copyWith(isActive: false),
        );
      } catch (_) {}

      return null; // Successfully deleted
    }
  }
}
