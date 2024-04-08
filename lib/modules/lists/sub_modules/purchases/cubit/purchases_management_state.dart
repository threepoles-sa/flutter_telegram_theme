part of 'purchases_management_cubit.dart';

class PurchasesManagementState extends Equatable {
  final List<User> specialists;
  final PurchaseDataFilter filterData;
  final QueryList<Purchase> purchases;
  final Map<String, List<Purchase>> dailyPurchases;
  final RequestStatus requestStatus;

  const PurchasesManagementState({
    this.requestStatus = RequestStatus.initial,
    this.purchases = const QueryList<Purchase>(data: <Purchase>[]),
    this.dailyPurchases = const <String, List<Purchase>>{},
    this.filterData = const PurchaseDataFilter(sortBy: SortBy.newest),
    this.specialists = const <User>[],
  });

  PurchasesManagementState copyWith({
    QueryList<Purchase>? purchases,
    Map<String, List<Purchase>>? dailyPurchases,
    RequestStatus? requestStatus,
    PurchaseDataFilter? filterData,
    List<User>? specialists,
  }) =>
      PurchasesManagementState(
        purchases: purchases ?? this.purchases,
        dailyPurchases: dailyPurchases ?? this.dailyPurchases,
        requestStatus: requestStatus ?? this.requestStatus,
        filterData: filterData ?? this.filterData,
        specialists: specialists ?? this.specialists,
      );

  @override
  List<Object> get props => <Object>[
        purchases,
        dailyPurchases,
        requestStatus,
        filterData,
        specialists,
      ];
}
