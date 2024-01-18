part of 'reservation_confirm_cubit.dart';

class ReservationConfirmState extends Equatable {
  final RequestStatus requestStatus;

  const ReservationConfirmState({
    this.requestStatus = RequestStatus.initial,
  });

  ReservationConfirmState copyWith({
    RequestStatus? requestStatus,
  }) =>
      ReservationConfirmState(
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object?> get props => <Object?>[requestStatus];
}
