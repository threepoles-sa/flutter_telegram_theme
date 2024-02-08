import 'package:bloc/bloc.dart';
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
                salonId: 'salonId',
                specialistId: 'specialistId',
                amount: 100,
                createdTime: DateTime.now(),
                exchangeDate: DateTime.now(),
              ),
              Incentive(
                salonId: 'salonId',
                specialistId: 'specialistId',
                amount: 100,
                createdTime: DateTime.now(),
                exchangeDate: DateTime.now(),
              ),
              Incentive(
                salonId: 'salonId',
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
    final User specialist =
        state.specialist.copyWith(isSupervisor: isSupervisor);
    emit(
      state.copyWith(
        specialist: specialist,
      ),
    );

    updateUser(specialist).then((value) => value.fold((String l) {
          context.showErrorSnackBar(message: l);
          emit(
            state.copyWith(
              specialist:
                  state.specialist.copyWith(isSupervisor: !isSupervisor),
            ),
          );
        }, (r) => null));
  }

  void removeIncentive(Incentive incentive) {
    final List<Incentive> incentives = state.incentives.toList();
    incentives.remove(incentive);
    emit(state.copyWith(incentives: incentives));
  }

  /// Update user data
  /// [user] is the user to be updated
  ///
  /// Returns [Either<String, void>]
  ///  - [String] if an error occurred
  ///  - [void] if the user was updated successfully
  Future<Either<String, void>> updateUser(User user) async {
    try {
      return await _userRepository.updateUser(user).then(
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
      await _userRepository.getUserContracts(userId: state.specialist.id).then(
            (Either<ApiException, List<Contract>> value) => value.fold(
              (ApiException l) => emit(
                state.copyWith(
                  contracts: <Contract>[
                    Contract(
                      salonId: 'salon_id',
                      id: 'id',
                      createdTime: DateTime.now(),
                      specialistId: 'specialist_id',
                      type: 'percentage_only',
                      percentage: 0.40,
                      salary: 4000,
                    ),
                    Contract(
                      salonId: 'salon_id',
                      id: 'id',
                      createdTime: DateTime.now(),
                      specialistId: 'specialist_id',
                      type: 'salary_only',
                      percentage: 0.40,
                      salary: 5000,
                    ),
                    Contract(
                      salonId: 'salon_id',
                      id: 'id',
                      createdTime: DateTime.now(),
                      specialistId: 'specialist_id',
                      type: 'salary_percentage_of_income',
                      percentage: 0.40,
                      salary: 6000,
                    ),
                  ],
                ),
              ),
              (List<Contract> r) => emit(
                state.copyWith(
                  contracts: <Contract>[
                    Contract(
                      salonId: 'salon_id',
                      id: 'id',
                      createdTime: DateTime.now(),
                      specialistId: 'specialist_id',
                      type: 'percentage_only',
                      percentage: 0.40,
                      salary: 4000,
                    ),
                    Contract(
                      salonId: 'salon_id',
                      id: 'id',
                      createdTime: DateTime.now(),
                      specialistId: 'specialist_id',
                      type: 'salary_only',
                      percentage: 0.40,
                      salary: 5000,
                    ),
                    Contract(
                      salonId: 'salon_id',
                      id: 'id',
                      createdTime: DateTime.now(),
                      specialistId: 'specialist_id',
                      type: 'salary_percentage_of_income',
                      percentage: 0.40,
                      salary: 6000,
                    ),
                  ],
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
  })  {
    emit(state.copyWith(specialist: specialist,));
  }
}
