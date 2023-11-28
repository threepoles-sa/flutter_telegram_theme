part of 'order_management_bloc.dart';

abstract class OrderManagementEvent extends Equatable {
  const OrderManagementEvent();
}

class RequestData extends OrderManagementEvent {
  final RequestType requestType;
  const RequestData(this.requestType);

  @override
  List<Object> get props => <Object>[requestType];
}
