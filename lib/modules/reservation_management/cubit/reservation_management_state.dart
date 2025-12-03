part of 'reservation_management_cubit.dart';

enum ReservationViewMode { list, month, week, threeDays }

class ReservationManagementState extends Equatable {
  final QueryList<Reservation> reservations;
  final List<User> specialists;
  final Map<String, List<Reservation>> dailyReservations;
  final RequestStatus requestStatus;
  final FilterData filterData;
  final List<Service> allServices;
  final List<ServicesPackage> allServicesPackages;
  final List<Client> allClients;
  final ReservationViewMode viewMode;
  final bool isLegendVisible;
  final int monthPageIndex;
  final int weekPageIndex;
  final int threeDaysPageIndex;

  const ReservationManagementState({
    this.reservations = const QueryList<Reservation>(data: <Reservation>[]),
    this.dailyReservations = const <String, List<Reservation>>{},
    this.allServices = const <Service>[],
    this.allServicesPackages = const <ServicesPackage>[],
    this.allClients = const <Client>[],
    this.requestStatus = RequestStatus.initial,
    this.specialists = const <User>[],
    this.filterData = const FilterData(
      statuses: <ElementStatus>[],
      sortBy: SortBy.newest,
    ),
    this.viewMode = ReservationViewMode.list,
    this.isLegendVisible = true,
    this.monthPageIndex = 0,
    this.weekPageIndex = 52,
    this.threeDaysPageIndex = 365,
  });

  ReservationManagementState copyWith({
    QueryList<Reservation>? reservations,
    Map<String, List<Reservation>>? dailyReservations,
    List<Service>? allServices,
    List<ServicesPackage>? allServicesPackages,
    List<Client>? allClients,
    RequestStatus? requestStatus,
    List<User>? specialists,
    FilterData? filterData,
    ReservationViewMode? viewMode,
    bool? isLegendVisible,
    int? monthPageIndex,
    int? weekPageIndex,
    int? threeDaysPageIndex,
  }) => ReservationManagementState(
    reservations: reservations ?? this.reservations,
    dailyReservations: dailyReservations ?? this.dailyReservations,
    allServices: allServices ?? this.allServices,
    allServicesPackages: allServicesPackages ?? this.allServicesPackages,
    allClients: allClients ?? this.allClients,
    requestStatus: requestStatus ?? this.requestStatus,
    specialists: specialists ?? this.specialists,
    filterData: filterData ?? this.filterData,
    viewMode: viewMode ?? this.viewMode,
    isLegendVisible: isLegendVisible ?? this.isLegendVisible,
    monthPageIndex: monthPageIndex ?? this.monthPageIndex,
    weekPageIndex: weekPageIndex ?? this.weekPageIndex,
    threeDaysPageIndex: threeDaysPageIndex ?? this.threeDaysPageIndex,
  );

  @override
  String toString() =>
      'ReservationManagementState{requestStatus: $requestStatus, reservations: $reservations, specialists: $specialists, dailyReservations: $dailyReservations, filterData: $filterData, allServices: $allServices, allServicesPackages: $allServicesPackages, allClients: $allClients, viewMode: $viewMode}';

  @override
  List<Object> get props => <Object>[
    reservations,
    dailyReservations,
    allServices,
    allServicesPackages,
    allClients,
    requestStatus,
    specialists,
    filterData,
    viewMode,
    isLegendVisible,
    monthPageIndex,
    weekPageIndex,
    threeDaysPageIndex,
  ];
}
