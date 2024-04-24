import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

part 'new_contract_state.dart';

class NewContractCubit extends Cubit<NewContractState> {
  final UserRepository _userRepository;

  NewContractCubit(
    this._userRepository, {
    Contract? currentContract,
  }) : super(
          NewContractState(
            contractType: currentContract?.type ?? ContractType.salary_only,
            salary: currentContract?.salary ?? 0,
            percentage: currentContract?.percentage ?? 0,
          ),
        );

  void setContractType(ContractType contractType) =>
      emit(state.copyWith(contractType: contractType));

  void setSalary(double salary) => emit(state.copyWith(salary: salary));

  void setPercentage(double percentage) =>
      emit(state.copyWith(percentage: percentage));

  Future<Either<String, List<Contract>>> confirm({
    required String specialistId,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      return await _userRepository
          .createContract(
            Contract(
              specialistId: specialistId,
              type: ContractType.salary_only,
              salary: state.contractType.isPercentageOnly ? 0 : state.salary,
              percentage:
                  state.contractType.isSalaryOnly ? 0 : state.percentage,
              createdTime: DateTime.now(),
            ),
          )
          .then(
            (Either<ApiException, List<Contract>> result) => result.fold(
              (ApiException e) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return left(e.message);
              },
              (List<Contract> newContracts) async {
                emit(state.copyWith(requestStatus: RequestStatus.success));
                return right(newContracts);
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return left(LocaleKeys.error_happend.tr());
    }
  }
}
