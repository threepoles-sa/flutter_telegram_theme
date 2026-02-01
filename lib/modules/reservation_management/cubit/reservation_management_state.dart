part of 'reservation_management_cubit.dart';

enum ReservationViewMode { list, currentDay, threeDays, month }

/// Represents a time slot range for timeline rendering
class TimeSlotRange {
  final int start; // Start hour (0-23)
  final int end; // End hour (0-23)
  final bool isEmpty; // True if this is a merged empty range

  const TimeSlotRange({
    required this.start,
    required this.end,
    required this.isEmpty,
  });

  int get hourCount => end - start + 1;
}

class ReservationManagementState extends Equatable {
  final QueryList<Reservation> reservations;

  /// Data used by calendar views (month/3-days). Kept separate from list-view
  /// pagination results so switching views doesn't clobber list data.
  final QueryList<Reservation> calendarReservations;
  final List<User> specialists;
  final Map<String, List<Reservation>> dailyReservations;

  /// Grouped reservations for calendar views.
  final Map<String, List<Reservation>> calendarDailyReservations;
  final RequestStatus requestStatus;
  // Separate request status for calendar view data (month/3-days)
  final RequestStatus calendarRequestStatus;
  final FilterData filterData;
  final List<Service> allServices;
  final List<ServicesPackage> allServicesPackages;
  final List<Client> allClients;
  final ReservationViewMode viewMode;
  final bool isLegendVisible;
  final bool isTimelineExpanded;
  final int monthPageIndex;
  final int threeDaysPageIndex;
  final DateTime currentDayDate;
  final DateTime? expandedDay;
  final List<DateTime>? expandedDayContext;
  // Track loaded date ranges to avoid redundant API calls
  final DateTime? loadedStartDate;
  final DateTime? loadedEndDate;
  final bool showCalendarSuccess;

  ReservationManagementState({
    this.reservations = const QueryList<Reservation>(data: <Reservation>[]),
    this.calendarReservations = const QueryList<Reservation>(
      data: <Reservation>[],
    ),
    this.dailyReservations = const <String, List<Reservation>>{},
    this.calendarDailyReservations = const <String, List<Reservation>>{},
    this.allServices = const <Service>[],
    this.allServicesPackages = const <ServicesPackage>[],
    this.allClients = const <Client>[],
    this.requestStatus = RequestStatus.initial,
    this.calendarRequestStatus = RequestStatus.initial,
    this.specialists = const <User>[],
    this.filterData = const FilterData(
      statuses: <ElementStatus>[],
      sortBy: SortBy.newest,
    ),
    this.viewMode = ReservationViewMode.list,
    this.isLegendVisible = true,
    this.isTimelineExpanded = false,
    // Initialize monthPageIndex to point to the current month in the
    // generated months list (previous year months [0..11], current year [12..23], next year [24..35]).
    // Current month index = 12 + (currentMonth - 1)
    int? monthPageIndex,
    this.threeDaysPageIndex = 365,
    DateTime? currentDayDate,
    this.expandedDay,
    this.expandedDayContext,
    this.loadedStartDate,
    this.loadedEndDate,
    this.showCalendarSuccess = false,
  }) : monthPageIndex =
           monthPageIndex ??
           (12 + DateTimeUtils.getCurrentTimeInSalonTimezone().month - 1),
       currentDayDate =
           currentDayDate ?? DateTimeUtils.getCurrentTimeInSalonTimezone();

  ReservationManagementState copyWith({
    QueryList<Reservation>? reservations,
    QueryList<Reservation>? calendarReservations,
    Map<String, List<Reservation>>? dailyReservations,
    Map<String, List<Reservation>>? calendarDailyReservations,
    List<Service>? allServices,
    List<ServicesPackage>? allServicesPackages,
    List<Client>? allClients,
    RequestStatus? requestStatus,
    RequestStatus? calendarRequestStatus,
    List<User>? specialists,
    FilterData? filterData,
    ReservationViewMode? viewMode,
    bool? isLegendVisible,
    bool? isTimelineExpanded,
    int? monthPageIndex,
    int? threeDaysPageIndex,
    DateTime? currentDayDate,
    DateTime? expandedDay,
    List<DateTime>? expandedDayContext,
    bool clearExpandedDay = false,
    bool clearLoadedRange = false,
    DateTime? loadedStartDate,
    DateTime? loadedEndDate,
    bool? showCalendarSuccess,
  }) => ReservationManagementState(
    reservations: reservations ?? this.reservations,
    calendarReservations: calendarReservations ?? this.calendarReservations,
    dailyReservations: dailyReservations ?? this.dailyReservations,
    calendarDailyReservations:
        calendarDailyReservations ?? this.calendarDailyReservations,
    allServices: allServices ?? this.allServices,
    allServicesPackages: allServicesPackages ?? this.allServicesPackages,
    allClients: allClients ?? this.allClients,
    requestStatus: requestStatus ?? this.requestStatus,
    calendarRequestStatus: calendarRequestStatus ?? this.calendarRequestStatus,
    specialists: specialists ?? this.specialists,
    filterData: filterData ?? this.filterData,
    viewMode: viewMode ?? this.viewMode,
    isLegendVisible: isLegendVisible ?? this.isLegendVisible,
    isTimelineExpanded: isTimelineExpanded ?? this.isTimelineExpanded,
    monthPageIndex: monthPageIndex ?? this.monthPageIndex,
    threeDaysPageIndex: threeDaysPageIndex ?? this.threeDaysPageIndex,
    currentDayDate: currentDayDate ?? this.currentDayDate,
    expandedDay: clearExpandedDay ? null : (expandedDay ?? this.expandedDay),
    expandedDayContext: clearExpandedDay
        ? null
        : (expandedDayContext ?? this.expandedDayContext),
    loadedStartDate: clearLoadedRange
        ? null
        : (loadedStartDate ?? this.loadedStartDate),
    loadedEndDate: clearLoadedRange
        ? null
        : (loadedEndDate ?? this.loadedEndDate),
    showCalendarSuccess: showCalendarSuccess ?? this.showCalendarSuccess,
  );

  @override
  String toString() =>
      'ReservationManagementState{requestStatus: $requestStatus, calendarRequestStatus: $calendarRequestStatus, reservations: $reservations, specialists: $specialists, dailyReservations: $dailyReservations, filterData: $filterData, allServices: $allServices, allServicesPackages: $allServicesPackages, allClients: $allClients, viewMode: $viewMode}';

  @override
  List<Object?> get props => <Object?>[
    reservations,
    calendarReservations,
    dailyReservations,
    calendarDailyReservations,
    allServices,
    allServicesPackages,
    allClients,
    requestStatus,
    calendarRequestStatus,
    specialists,
    filterData,
    viewMode,
    isLegendVisible,
    isTimelineExpanded,
    monthPageIndex,
    threeDaysPageIndex,
    currentDayDate,
    expandedDay,
    expandedDayContext,
    loadedStartDate,
    loadedEndDate,
    showCalendarSuccess,
  ];
}
