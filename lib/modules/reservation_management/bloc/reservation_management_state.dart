part of 'reservation_management_bloc.dart';

class ReservationManagementState extends Equatable {
  final RequestStatus buttonStatus;
  final RequestStatus requestStatus;
  final String? values;

  const ReservationManagementState({
    this.buttonStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.values,
  });

  ReservationManagementState copyWith({
    RequestStatus? buttonStatus,
    RequestStatus? requestStatus,
    String? values,
  }) =>
      ReservationManagementState(
        buttonStatus: buttonStatus ?? this.buttonStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        values: values ?? this.values,
      );

  @override
  List<Object?> get props => <Object?>[requestStatus, values];
}
