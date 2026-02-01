part of 'financial_history_cubit.dart';

class FinancialHistoryState extends Equatable {
  final RequestStatus requestStatus;
  final PickerDateRange? dateRange;
  final String? selectedUserId;
  final List<User> specialists;
  final QueryList<Contract>? queryContracts;
  final QueryList<Incentive>? queryIncentives;
  final bool isDateFilterFixed;
  final bool isAllMonthsSelected;

  const FinancialHistoryState({
    this.requestStatus = RequestStatus.initial,
    this.dateRange,
    this.selectedUserId,
    this.specialists = const <User>[],
    this.queryContracts = const QueryList<Contract>(data: <Contract>[]),
    this.queryIncentives = const QueryList<Incentive>(data: <Incentive>[]),
    this.isDateFilterFixed = false,
    this.isAllMonthsSelected = false,
  });

  FinancialHistoryState copyWith({
    RequestStatus? requestStatus,
    PickerDateRange? dateRange,
    bool clearDateRange = false,
    String? selectedUserId,
    bool clearSelectedUserId = false,
    List<User>? specialists,
    QueryList<Contract>? queryContracts,
    QueryList<Incentive>? queryIncentives,
    bool? isDateFilterFixed,
    bool? isAllMonthsSelected,
  }) => FinancialHistoryState(
    requestStatus: requestStatus ?? this.requestStatus,
    dateRange: clearDateRange ? null : dateRange ?? this.dateRange,
    selectedUserId: clearSelectedUserId ? null : selectedUserId ?? this.selectedUserId,
    specialists: specialists ?? this.specialists,
    queryContracts: queryContracts ?? this.queryContracts,
    queryIncentives: queryIncentives ?? this.queryIncentives,
    isDateFilterFixed: isDateFilterFixed ?? this.isDateFilterFixed,
    isAllMonthsSelected: isAllMonthsSelected ?? this.isAllMonthsSelected,
  );

  @override
  List<Object?> get props => <Object?>[
    requestStatus,
    dateRange,
    selectedUserId,
    specialists,
    queryContracts,
    queryIncentives,
    isDateFilterFixed,
    isAllMonthsSelected,
  ];
}
