part of 'reservation_management_cubit.dart';

class ReservationManagementState extends Equatable {
  final List<Reservation> reservations;
  final List<User> specialists;
  final Map<String, List<Reservation>> dailyReservations;
  final RequestStatus requestStatus;
  final FilterData filterData;
  final List<Service> allServices;
  final List<ServicesPackage> allServicesPackages;

  const ReservationManagementState({
    this.reservations = const <Reservation>[],
    this.dailyReservations = const <String, List<Reservation>>{},
    this.allServices = const <Service>[],
    this.allServicesPackages = const <ServicesPackage>[],
    this.requestStatus = RequestStatus.initial,
    this.specialists = const <User>[],
    this.filterData = const FilterData(
      statuses: <ElementStatus>[],
    ),
  });

  ReservationManagementState copyWith({
    List<Reservation>? reservations,
    Map<String, List<Reservation>>? dailyReservations,
    List<Service>? allServices,
    List<ServicesPackage>? allServicesPackages,
    RequestStatus? requestStatus,
    List<User>? specialists,
    FilterData? filterData,
  }) =>
      ReservationManagementState(
        reservations: reservations ?? this.reservations,
        dailyReservations: dailyReservations ?? this.dailyReservations,
        allServices: allServices ?? this.allServices,
        allServicesPackages: allServicesPackages ?? this.allServicesPackages,
        requestStatus: requestStatus ?? this.requestStatus,
        specialists: specialists ?? this.specialists,
        filterData: filterData ?? this.filterData,
      );

  @override
  List<Object> get props => <Object>[
        reservations,
        dailyReservations,
        allServices,
        allServicesPackages,
        requestStatus,
        specialists,
        filterData,
      ];
}
