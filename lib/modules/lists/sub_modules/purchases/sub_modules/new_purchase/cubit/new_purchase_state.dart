part of 'new_purchase_cubit.dart';

class NewPurchaseState extends Equatable {
  final int activeIndex;
  final RequestStatus requestStatus;

  const NewPurchaseState({
    this.activeIndex = 0,
    this.requestStatus = RequestStatus.initial,
  });

  NewPurchaseState copyWith({
    int? activeIndex,
    RequestStatus? requestStatus,
  }) =>
      NewPurchaseState(
        activeIndex: activeIndex ?? this.activeIndex,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object> get props => <Object>[
        activeIndex,
        requestStatus,
      ];
}
