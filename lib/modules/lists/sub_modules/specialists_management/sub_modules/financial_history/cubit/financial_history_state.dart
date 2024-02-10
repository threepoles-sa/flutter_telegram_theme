part of 'financial_history_cubit.dart';

class FinancialHistoryState extends Equatable {
  final RequestStatus requestStatus;
  final bool isContractShown;
  final PickerDateRange? dateRange;

  final List<Contract> allContracts;
  final List<Contract> filteredContracts;
  final List<Incentive> allIncentives;
  final List<Incentive> filteredIncentives;
  final bool isDateFilterFixed;
  final bool isAllMonthsSelected;

  const FinancialHistoryState({
    this.requestStatus = RequestStatus.initial,
    this.isContractShown = true,
    this.dateRange,
    this.allContracts = const <Contract>[],
    this.filteredContracts = const <Contract>[],
    this.allIncentives = const <Incentive>[],
    this.filteredIncentives = const <Incentive>[],
    this.isDateFilterFixed = false,
    this.isAllMonthsSelected = false,
  });

  FinancialHistoryState copyWith({
    RequestStatus? requestStatus,
    bool? isContractShown,
    PickerDateRange? dateRange,
    List<Contract>? allContracts,
    List<Contract>? filteredContracts,
    List<Incentive>? allIncentives,
    List<Incentive>? filteredIncentives,
    bool? isDateFilterFixed,
    bool? isAllMonthsSelected,
  }) =>
      FinancialHistoryState(
        requestStatus: requestStatus ?? this.requestStatus,
        isContractShown: isContractShown ?? this.isContractShown,
        dateRange: dateRange ?? this.dateRange,
        allContracts: allContracts ?? this.allContracts,
        filteredContracts: filteredContracts ?? this.filteredContracts,
        allIncentives: allIncentives ?? this.allIncentives,
        filteredIncentives: filteredIncentives ?? this.filteredIncentives,
        isDateFilterFixed: isDateFilterFixed ?? this.isDateFilterFixed,
        isAllMonthsSelected: isAllMonthsSelected ?? this.isAllMonthsSelected,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        isContractShown,
        dateRange,
        allContracts,
        filteredContracts,
        allIncentives,
        filteredIncentives,
        isDateFilterFixed,
        isAllMonthsSelected,
      ];
}
