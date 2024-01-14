part of 'reservation_management_bloc.dart';

abstract class ReservationManagementEvent extends Equatable {
  const ReservationManagementEvent();
}

class RequestData extends ReservationManagementEvent {
  final RequestType requestType;
  const RequestData(this.requestType);

  @override
  List<Object> get props => <Object>[requestType];
}
