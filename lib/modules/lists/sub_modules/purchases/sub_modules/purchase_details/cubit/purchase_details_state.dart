part of 'purchase_details_cubit.dart';

class PurchaseDetailsState extends Equatable {
  final Purchase? purchase;
  final RequestStatus requestStatus;

  const PurchaseDetailsState({
    this.purchase,
    this.requestStatus = RequestStatus.initial,
  });

  PurchaseDetailsState copyWith({
    Purchase? purchase,
    RequestStatus? requestStatus,
  }) =>
      PurchaseDetailsState(
        purchase: purchase ?? this.purchase,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object?> get props => <Object?>[
        purchase,
        requestStatus,
      ];
}
