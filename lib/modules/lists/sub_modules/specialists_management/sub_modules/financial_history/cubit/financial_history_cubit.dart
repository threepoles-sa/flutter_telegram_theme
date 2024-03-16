import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/incentives_x.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

part 'financial_history_state.dart';

class FinancialHistoryCubit extends Cubit<FinancialHistoryState> {
  final UserRepository _userRepository;

  FinancialHistoryCubit(
    this._userRepository, {
    required List<Contract> initialContracts,
    required List<Incentive> initialIncentives,
  }) : super(
          FinancialHistoryState(
            allContracts: initialContracts,
            filteredContracts: initialContracts,
            allIncentives: initialIncentives,
            filteredIncentives: initialIncentives,
          ),
        );

  void setFilterDate({
    required bool isDateFilterFixed,
    required bool isAllMonthsSelected,
    PickerDateRange? dateRange,
  }) {
    final List<Contract> filteredContracts = state.allContracts
        .filterByDate(dateRange?.startDate, dateRange?.endDate);
    final List<Incentive> filteredIncentives = state.allIncentives
        .filterByDate(dateRange?.startDate, dateRange?.endDate);

    emit(
      state.copyWith(
        dateRange: dateRange,
        isDateFilterFixed: isDateFilterFixed,
        isAllMonthsSelected: isAllMonthsSelected,
        filteredContracts: filteredContracts,
        filteredIncentives: filteredIncentives,
      ),
    );
  }

  void toggleContract(bool isContractShown) =>
      emit(state.copyWith(isContractShown: isContractShown));

  Future<void> refreshData() {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    return Future.wait(<Future<Either<ApiException, List<Object>>>>[
      _userRepository.getContracts(),
      _userRepository.getIncentives(),
    ]).then((List<dynamic> results) {
      final List<Contract> contracts = results[0] as List<Contract>;
      final List<Incentive> incentives = results[1] as List<Incentive>;
      emit(
        state.copyWith(
          requestStatus: RequestStatus.success,
          allContracts: contracts,
          filteredContracts: contracts,
          allIncentives: incentives,
          filteredIncentives: incentives,
        ),
      );
    }).catchError((Object error) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    });
  }
}
