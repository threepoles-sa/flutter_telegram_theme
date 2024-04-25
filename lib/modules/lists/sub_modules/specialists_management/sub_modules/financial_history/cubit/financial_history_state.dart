part of 'financial_history_cubit.dart';

class FinancialHistoryState extends Equatable {
  final RequestStatus requestStatus;
  final bool isContractShown;
  final PickerDateRange? dateRange;
  // final List<Contract> allContracts;
  // final List<Incentive> allIncentives;
  final QueryList<Contract> queryContracts;
  final QueryList<Incentive> queryIncentives;
  final bool isDateFilterFixed;
  final bool isAllMonthsSelected;

  const FinancialHistoryState({
    this.requestStatus = RequestStatus.initial,
    this.isContractShown = true,
    this.dateRange,
    // this.allContracts = const <Contract>[],
    // this.allIncentives = const <Incentive>[],
    this.queryContracts = const QueryList<Contract>(data: <Contract>[]),
    this.queryIncentives = const QueryList<Incentive>(data: <Incentive>[]),
    this.isDateFilterFixed = false,
    this.isAllMonthsSelected = false,
  });

  FinancialHistoryState copyWith({
    RequestStatus? requestStatus,
    bool? isContractShown,
    PickerDateRange? dateRange,
    // List<Contract>? allContracts,
    // List<Incentive>? allIncentives,
    QueryList<Contract>? queryContracts,
    QueryList<Incentive>? queryIncentives,
    bool? isDateFilterFixed,
    bool? isAllMonthsSelected,
  }) =>
      FinancialHistoryState(
        requestStatus: requestStatus ?? this.requestStatus,
        isContractShown: isContractShown ?? this.isContractShown,
        dateRange: dateRange ?? this.dateRange,
        // allContracts: allContracts ?? this.allContracts,
        // allIncentives: allIncentives ?? this.allIncentives,
        queryContracts: queryContracts ?? this.queryContracts,
        queryIncentives: queryIncentives ?? this.queryIncentives,
        isDateFilterFixed: isDateFilterFixed ?? this.isDateFilterFixed,
        isAllMonthsSelected: isAllMonthsSelected ?? this.isAllMonthsSelected,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        isContractShown,
        dateRange,
        // allContracts,
        // allIncentives,
        queryContracts,
        queryIncentives,
        isDateFilterFixed,
        isAllMonthsSelected,
      ];
}
