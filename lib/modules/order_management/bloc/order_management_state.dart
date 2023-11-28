part of 'order_management_bloc.dart';

class OrderManagementState extends Equatable {
  final RequestStatus buttonStatus;
  final RequestStatus requestStatus;
  final String? values;

  const OrderManagementState({
    this.buttonStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.values,
  });

  OrderManagementState copyWith({
    RequestStatus? buttonStatus,
    RequestStatus? requestStatus,
    String? values,
  }) =>
      OrderManagementState(
        buttonStatus: buttonStatus ?? this.buttonStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        values: values ?? this.values,
      );

  @override
  List<Object?> get props => <Object?>[requestStatus, values];
}
