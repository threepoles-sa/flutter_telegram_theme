import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/extensions/contract_list_x.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

part 'specialist_details_state.dart';

class SpecialistDetailsCubit extends Cubit<SpecialistDetailsState> {
  final UserRepository _userRepository;
  final bool isDemoMode;

  SpecialistDetailsCubit(
    this._userRepository, {
    required User specialist,
    required this.isDemoMode,
  }) : super(
          SpecialistDetailsState(
            specialist: specialist,
            moduleStatus: RequestStatus.loading,
          ),
        ) {
    initData();
  }

  Future<void> initData() async {
    if (isDemoMode) {
      emit(
        state.copyWith(
          queryContracts: QueryList<Contract>(data: DummyData.contracts),
          queryIncentives: QueryList<Incentive>(data: DummyData.incentives),
          requestStatus: RequestStatus.success,
          moduleStatus: RequestStatus.success,
        ),
      );
    } else {
      await Future.wait(<Future<void>>[
        getContracts(),
        getIncentives(),
      ]);
      emit(
        state.copyWith(
          moduleStatus: RequestStatus.success,
        ),
      );
    }
  }

  Future<Either<ApiException, User>> changeSupervisorStatus({
    required bool isSupervisor,
  }) async {
    final User specialist = state.specialist.copyWith(
      role: isSupervisor ? UserRole.supervisor : UserRole.specialist,
    );
    emit(
      state.copyWith(
        specialist: specialist,
      ),
    );

    return _userRepository
        .changeRole(
          userId: specialist.id ?? '',
          isUpgrade: isSupervisor,
        )
        .then(
          (Either<ApiException, void> value) => value.fold(
            (ApiException l) {
              emit(
                state.copyWith(
                  specialist: state.specialist.copyWith(
                    role: UserRole.specialist,
                  ),
                ),
              );
              return Left<ApiException, User>(l);
            },
            (r) => Right<ApiException, User>(state.specialist),
          ),
        );
  }

  Future<Either<String, Incentive>> cancelIncentive(Incentive incentive) async {
    try {
      return await _userRepository.cancelIncentive(incentive.id ?? '').then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => Left<String, Incentive>(l.message),
              (r) {
                final Incentive updatedIncentive =
                    incentive.copyWith(deletedAt: DateTime.now());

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
    final int index =
        incentives.indexWhere((Incentive e) => e.id == incentive.id);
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
              (ApiException l) => emit(
                state.copyWith(),
              ),
              (QueryList<Contract> r) => emit(
                state.copyWith(
                  queryContracts: r,
                ),
              ),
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
              (QueryList<Incentive> r) => emit(
                state.copyWith(
                  queryIncentives: r,
                ),
              ),
            ),
          );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
    }
  }

  void updateSpecialist({
    required User specialist,
  }) {
    emit(
      state.copyWith(
        specialist: specialist,
      ),
    );
  }

  /// Add new contract in the first index of the list
  void addContract(Contract contract) {
    final List<Contract> contracts =
        state.queryContracts?.data.toList() ?? <Contract>[];
    contracts.insert(0, contract);
    emit(
      state.copyWith(
        queryContracts: state.queryContracts?.copyWith(data: contracts) ??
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
        queryIncentives: state.queryIncentives?.copyWith(data: incentives) ??
            QueryList<Incentive>(data: incentives),
      ),
    );
  }

  /// Update contract in the list and repository
  void updateContracts() {
    final List<Contract> contracts =
        state.queryContracts?.data.toList() ?? <Contract>[];
    
    // Set all contracts to inactive
    final List<Contract> updatedContracts = contracts.map((Contract e) => 
        e.copyWith(isActive: false)
    ).toList();
    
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
          .cancelContract(
            contractIds,
          )
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => errorMessage = l.message,
              (_) => null,
            ),
          );
    }else{
      errorMessage = LocaleKeys.error_happened.tr();
    }

    if (errorMessage != null) {
      return errorMessage;
    } else {
      // Update current contracts status
      updateContracts();
      return null; // Successfully deleted
    }
  }
}
