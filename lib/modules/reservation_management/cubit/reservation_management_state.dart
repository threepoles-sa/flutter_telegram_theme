part of 'reservation_management_cubit.dart';

class ReservationManagementState extends Equatable {
  final List<Reservation> reservations;
  final List<User> specialists;
  final Map<String, List<Reservation>> dailyReservations;
  final RequestStatus requestStatus;
  final FilterData filterData;

  const ReservationManagementState({
    this.reservations = const <Reservation>[],
    this.dailyReservations = const <String, List<Reservation>>{},
    this.requestStatus = RequestStatus.initial,
    this.specialists = const <User>[],
    this.filterData = const FilterData(),
  });

  ReservationManagementState copyWith({
    List<Reservation>? reservations,
    Map<String, List<Reservation>>? dailyReservations,
    RequestStatus? requestStatus,
    List<User>? specialists,
    FilterData? filterData,
  }) =>
      ReservationManagementState(
        reservations: reservations ?? this.reservations,
        dailyReservations: dailyReservations ?? this.dailyReservations,
        requestStatus: requestStatus ?? this.requestStatus,
        specialists: specialists ?? this.specialists,
        filterData: filterData ?? this.filterData,
      );

  @override
  List<Object> get props => <Object>[
        reservations,
        dailyReservations,
        requestStatus,
        specialists,
        filterData,
      ];
}
