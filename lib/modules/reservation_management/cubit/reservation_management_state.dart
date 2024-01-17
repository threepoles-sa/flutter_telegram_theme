part of 'reservation_management_cubit.dart';

class ReservationManagementState extends Equatable {
  final List<Reservation> reservations;

  final Map<String, List<Reservation>> dailyReservations;

  const ReservationManagementState({
    this.reservations = const <Reservation>[],
    this.dailyReservations = const <String, List<Reservation>>{},
  });

  ReservationManagementState copyWith({
    List<Reservation>? reservations,
    Map<String, List<Reservation>>? dailyReservations,
  }) =>
      ReservationManagementState(
        reservations: reservations ?? this.reservations,
        dailyReservations: dailyReservations ?? this.dailyReservations,
      );

  @override
  List<Object> get props => <Object>[
        reservations,
        dailyReservations,
      ];
}
