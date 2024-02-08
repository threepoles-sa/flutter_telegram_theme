import 'package:auto_route/auto_route.dart';
import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/contract_type.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/routes/app_router.dart';

part 'new_contract_state.dart';

class NewContractCubit extends Cubit<NewContractState> {
  final UserRepository _userRepository;

  NewContractCubit(
    this._userRepository, {
    Contract? contract,
  }) : super(
          contract != null
              ? NewContractState(
                  contractType: contract.isSalaryOnly
                      ? ContractType.salary_only
                      : contract.isPercentageOnly
                          ? ContractType.percentage_only
                          : ContractType.salary_percentage_of_income,
                  salary: contract.salary ?? 0,
                  percentage: contract.percentage ?? 0,
                )
              : const NewContractState(),
        );

  void setContractType(ContractType contractType) =>
      emit(state.copyWith(contractType: contractType));

  void setSalary(double salary) => emit(state.copyWith(salary: salary));

  void setPercentage(double percentage) =>
      emit(state.copyWith(percentage: percentage));

  Future<void> confirm({
    required BuildContext context,
    required String specialistId,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      await _userRepository
          .createContract(
        Contract(
          specialistId: specialistId,
          type: state.contractType.toString().split('.').last,
          salary: state.salary,
          percentage: state.percentage,
          createdTime: DateTime.now(),
        ),
      )
          .then(
        (Either<ApiException, int> result) {
          result.fold(
            (ApiException e) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              context.showErrorSnackBar(
                message: e.message,
              );
            },
            (int id) {
              emit(state.copyWith(requestStatus: RequestStatus.success));
              context.router.pop();
            },
          );
        },
      );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }
}
