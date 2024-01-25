part of 'purchases_management_cubit.dart';

class PurchasesManagementState extends Equatable {
  final List<Purchase> purchases;
  final Map<String, List<Purchase>> dailyPurchases;
  final RequestStatus requestStatus;


  const PurchasesManagementState({
    this.purchases = const <Purchase>[],
    this.dailyPurchases = const <String, List<Purchase>>{},
    this.requestStatus = RequestStatus.initial,
  });


  PurchasesManagementState copyWith({
    List<Purchase>? purchases,
    Map<String, List<Purchase>>? dailyPurchases,
    RequestStatus? requestStatus,
  }) =>
      PurchasesManagementState(
        purchases: purchases ?? this.purchases,
        dailyPurchases: dailyPurchases ?? this.dailyPurchases,
        requestStatus: requestStatus ?? this.requestStatus,
      );



  @override
  List<Object> get props => <Object>[
        purchases,
        dailyPurchases,
      ];
}
