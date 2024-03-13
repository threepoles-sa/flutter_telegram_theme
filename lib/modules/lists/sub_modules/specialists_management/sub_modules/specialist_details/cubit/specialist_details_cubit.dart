import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

part 'specialist_details_state.dart';

class SpecialistDetailsCubit extends Cubit<SpecialistDetailsState> {
  final UserRepository _userRepository;

  SpecialistDetailsCubit(
    this._userRepository, {
    required User specialist,
  }) : super(
          SpecialistDetailsState(
            specialist: specialist,
            incentives: <Incentive>[
              Incentive(
                specialistId: 'specialistId',
                amount: 100,
                createdTime: DateTime.now(),
                exchangeDate: DateTime.now(),
              ),
              Incentive(
                specialistId: 'specialistId',
                amount: 100,
                createdTime: DateTime.now(),
                exchangeDate: DateTime.now(),
              ),
              Incentive(
                specialistId: 'specialistId',
                amount: -100,
                createdTime: DateTime.now(),
                exchangeDate: DateTime.now(),
              ),
            ],
          ),
        ) {
    getContracts();
  }

  void changeSupervisorStatus({
    required BuildContext context,
    required bool isSupervisor,
  }) {
    final User specialist = state.specialist.copyWith(
      role: isSupervisor ? UserRole.supervisor : UserRole.specialist,
    );
    emit(
      state.copyWith(
        specialist: specialist,
      ),
    );

    isSupervisor
        ? _userRepository.upgradeToSupervisor(userId: specialist.id ?? '').then(
              (Either<ApiException, void> value) => value.fold(
                (ApiException l) {
                  context.showErrorSnackBar(message: l.message);
                  // emit(
                  //   state.copyWith(
                  //     specialist: state.specialist.copyWith(
                  //       role: UserRole.specialist,
                  //     ),
                  //   ),
                  // );
                },
                (r) => null,
              ),
            )
        : _userRepository
            .downgradeToSpecialist(userId: specialist.id ?? '')
            .then(
              (Either<ApiException, void> value) => value.fold(
                (ApiException l) {
                  context.showErrorSnackBar(message: l.message);
                  emit(
                    state.copyWith(
                      specialist: state.specialist.copyWith(
                        role: UserRole.supervisor,
                      ),
                    ),
                  );
                },
                (r) => null,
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
              (ApiException l) => left(l.message),
              (r) => right(r),
            ),
          );
    } catch (e) {
      return left(LocaleKeys.error_happend.tr());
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

  void updateSpecialist({
    required User specialist,
  }) {
    emit(
      state.copyWith(
        specialist: specialist,
      ),
    );
  }
}
