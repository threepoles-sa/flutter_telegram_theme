import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/dummy_data.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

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
          ),
        ) {
    initData();
  }

  Future<void> initData() async {
    if (isDemoMode) {
      emit(
        state.copyWith(
          contracts: DummyData.contracts,
          incentives: DummyData.incentives,
        ),
      );
    } else {
      await Future.wait(<Future<void>>[
        getContracts(),
        getIncentives(),
      ]);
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

  Future<void> removeIncentive(Incentive incentive) async {
    try {
      await _userRepository.cancelIncentive(incentive.id ?? '').then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => null,
              (r) {
                final List<Incentive> incentives = state.incentives.toList();
                incentives.remove(incentive);
                emit(state.copyWith(incentives: incentives));
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
    }
  }

  /// Update user data
  /// [user] is the user to be updated
  ///
  /// Returns [Either<String, void>]
  ///  - [String] if an error occurred
  ///  - [void] if the user was updated successfully
  Future<Either<String, void>> updateUser(User user) async {
    try {
      return await _userRepository
          .updateUser(
            userId: user.id ?? '',
          )
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => Left<String, void>(l.message),
              (r) => Right<String, void>(r),
            ),
          );
    } catch (e) {
      return Left<String, void>(LocaleKeys.error_happend.tr());
    }
  }

  Future<void> getContracts() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      await _userRepository
          .getUserContracts(userId: state.specialist.id ?? '')
          .then(
            (Either<ApiException, List<Contract>> value) => value.fold(
              (ApiException l) => emit(
                state.copyWith(
                  contracts: <Contract>[],
                ),
              ),
              (List<Contract> r) => emit(
                state.copyWith(
                  contracts: r,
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
            (Either<ApiException, List<Incentive>> value) => value.fold(
              (ApiException l) => emit(
                state.copyWith(
                  incentives: <Incentive>[],
                ),
              ),
              (List<Incentive> r) => emit(
                state.copyWith(
                  incentives: r,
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
    final List<Contract> contracts = state.contracts.toList();
    contracts.insert(0, contract);
    emit(state.copyWith(contracts: contracts));
  }

  /// Add new incentive in the first index of the list
  void addIncentive(Incentive incentive) {
    final List<Incentive> incentives = state.incentives.toList();
    incentives.insert(0, incentive);
    emit(state.copyWith(incentives: incentives));
  }
}
