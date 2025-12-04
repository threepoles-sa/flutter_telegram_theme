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
  final DateTime? expandedDay;
  final List<DateTime>? expandedDayContext;

  ReservationManagementState({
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
    // Initialize monthPageIndex to point to the current month in the
    // generated months list (previous year months [0..11], current year [12..23], next year [24..35]).
    // Current month index = 12 + (currentMonth - 1)
    int? monthPageIndex,
    this.weekPageIndex = 52,
    this.threeDaysPageIndex = 365,
    this.expandedDay,
    this.expandedDayContext,
  }) : monthPageIndex = monthPageIndex ?? (12 + DateTime.now().month - 1);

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
    DateTime? expandedDay,
    List<DateTime>? expandedDayContext,
    bool clearExpandedDay = false,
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
    expandedDay: clearExpandedDay ? null : (expandedDay ?? this.expandedDay),
    expandedDayContext: clearExpandedDay
        ? null
        : (expandedDayContext ?? this.expandedDayContext),
  );

  @override
  String toString() =>
      'ReservationManagementState{requestStatus: $requestStatus, reservations: $reservations, specialists: $specialists, dailyReservations: $dailyReservations, filterData: $filterData, allServices: $allServices, allServicesPackages: $allServicesPackages, allClients: $allClients, viewMode: $viewMode}';

  @override
  List<Object?> get props => <Object?>[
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
    expandedDay,
    expandedDayContext,
  ];
}
