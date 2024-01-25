part of 'reservation_management_cubit.dart';

class ReservationManagementState extends Equatable {
  final List<Reservation> reservations;
  final List<User> specialists;
  final Map<String, List<Reservation>> dailyReservations;
  final RequestStatus requestStatus;

  const ReservationManagementState({
    this.reservations = const <Reservation>[],
    this.dailyReservations = const <String, List<Reservation>>{},
    this.requestStatus = RequestStatus.initial,
    this.specialists = const <User>[],
  });

  ReservationManagementState copyWith({
    List<Reservation>? reservations,
    Map<String, List<Reservation>>? dailyReservations,
    RequestStatus? requestStatus,
  }) =>
      ReservationManagementState(
        reservations: reservations ?? this.reservations,
        dailyReservations: dailyReservations ?? this.dailyReservations,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object> get props => <Object>[
        reservations,
        dailyReservations,
    requestStatus,
      ];
}
