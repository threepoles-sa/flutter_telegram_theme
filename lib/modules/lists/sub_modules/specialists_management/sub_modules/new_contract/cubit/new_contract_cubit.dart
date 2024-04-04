import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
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
    List<Contract>? contracts,
  }) : super(
          NewContractState(
            contractType: contracts.isBlank
                ? ContractType.salary_only
                : contracts!.isContainsSalaryOnly
                    ? ContractType.salary_only
                    : contracts.isContainsPercentageOnly
                        ? ContractType.percentage_only
                        : ContractType.salary_percentage_of_income,
            salary: contracts!.salaryContract?.amount ?? 0,
            percentage: contracts.percentageContract?.amount ?? 0,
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
      return await _userRepository.createContract(
        <Contract>[
          // If the new contract contains a salary.
          if (state.contractType.isSalaryOnly ||
              state.contractType.isSalaryPercentageOfIncome)
            Contract(
              specialistId: specialistId,
              type: ContractType.salary_only,
              amount: state.salary,
              createdTime: DateTime.now(),
            ),

          // If the new contract contains a percentage.
          if (state.contractType.isPercentageOnly ||
              state.contractType.isSalaryPercentageOfIncome)
            Contract(
              specialistId: specialistId,
              type: ContractType.percentage_only,
              amount: state.contractType.isSalaryOnly
                  ? state.salary
                  : state.contractType.isPercentageOnly
                      ? state.percentage
                      : state.percentage,
              createdTime: DateTime.now(),
            ),
        ],
      ).then(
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
