part of 'reservation_management_cubit.dart';

class ReservationManagementState extends Equatable {
  final List<Appointment> reservations;

  final Map<String, List<Appointment>> dailyReservations;

  const ReservationManagementState({
    this.reservations = const <Appointment>[],
    this.dailyReservations = const <String, List<Appointment>>{},
  });

  ReservationManagementState copyWith({
    List<Appointment>? reservations,
    Map<String, List<Appointment>>? dailyReservations,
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
