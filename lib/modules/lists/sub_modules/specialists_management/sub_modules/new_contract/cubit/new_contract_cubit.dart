import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

part 'new_contract_state.dart';

class NewContractCubit extends Cubit<NewContractState> {
  final UserRepository _userRepository;

  NewContractCubit(this._userRepository, {Contract? currentContract})
    : super(
        NewContractState(
          contractType: currentContract?.type ?? ContractType.salary_only,
          salary: currentContract?.salary ?? 0,
          percentage: currentContract?.percentage ?? 0,
          originalContract: currentContract,
        ),
      );

  void setContractType(ContractType contractType) =>
      emit(state.copyWith(contractType: contractType));

  void setSalary(double salary) => emit(state.copyWith(salary: salary));

  void setPercentage(double percentage) =>
      emit(state.copyWith(percentage: percentage));

  Future<Either<String, Contract>> confirm({
    required String specialistId,
  }) async {
    if (!state.isThereAnyChanges) {
      return left(AppStrings.noChanges);
    }

    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      return await _userRepository
          .createContract(
            Contract(
              specialistId: specialistId,
              type: state.contractType,
              salary: state.contractType.isPercentageOnly ? 0 : state.salary,
              percentage: state.contractType.isSalaryOnly
                  ? 0
                  : state.percentage,
              createdTime: DateTime.now(),
            ),
          )
          .then(
            (Either<ApiException, Contract> result) => result.fold(
              (ApiException e) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return left(e.message);
              },
              (Contract newContract) async {
                emit(state.copyWith(requestStatus: RequestStatus.success));
                try {
                  GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                    StaleKey.contracts,
                    StaleKey.home,
                  ]);
                } catch (_) {}
                return right(newContract);
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return left(LocaleKeys.error_happened.tr());
    }
  }
}
