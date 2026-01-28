import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/extensions/reservation_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

part 'reservation_management_state.dart';

class ReservationManagementCubit extends Cubit<ReservationManagementState> {
  final ReservationRepository _reservationRepository;
  final ServicesRepository _servicesRepository;
  final UserRepository _userRepository;
  final PosRepository _posRepository;
  final AppServices _appServices;
  final User currentUser;

  final EventSender? eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags shareekEventTags = ShareekEventTags.instance;

  // Debounce timer for date range changes to avoid excessive API calls
  Timer? _dateRangeDebounceTimer;
  Timer? _calendarSuccessTimer;

  ReservationManagementCubit(
    this._reservationRepository,
    this._servicesRepository,
    this._userRepository,
    this._posRepository,
    this._appServices, {
    required this.currentUser,
  }) : super(
         ReservationManagementState(
           requestStatus: RequestStatus.loading,
           filterData: FilterData(
             sortBy: SortBy.newest,
             specialistsIds:
                 PermissionHelper.hasPermission(
                   PermissionKey.viewAllAppointments,
                 )
                 ? <String>[]
                 : <String>[currentUser.id ?? ''],
           ),
         ),
       );

  void setFilterData(FilterData filterData) {
    final bool isCalendarView =
        state.viewMode == ReservationViewMode.month ||
        state.viewMode == ReservationViewMode.threeDays ||
        state.viewMode == ReservationViewMode.currentDay;

    // In calendar/3-days views, date range is driven by the currently-visible
    // window (month or centered 3-days). Ignore any explicit date-range filter.
    final FilterData effectiveFilterData = isCalendarView
        ? filterData.copyWith(startDate: null, endDate: null)
        : filterData;

    emit(
      state.copyWith(
        filterData: effectiveFilterData,
        // Force refetch when filters change in calendar/3-days.
        clearLoadedRange: isCalendarView,
        calendarRequestStatus: isCalendarView
            ? RequestStatus.loading
            : state.calendarRequestStatus,
      ),
    );

    // Trigger data fetch for calendar views when filter changes.
    if (isCalendarView) {
      _debounceFetchDataForCurrentView();
    }
  }

  void setViewMode(ReservationViewMode viewMode) {
    // Don't re-emit if view mode hasn't changed
    if (state.viewMode == viewMode) {
      return;
    }

    final ReservationViewMode previousViewMode = state.viewMode;

    // Track view type change event
    eventSender?.addEvent(
      AnalyticsEvent(
        shareekEventTags.appointmentsViewTypeChanged,
        properties: <String, dynamic>{
          'view_type': _viewModeToString(viewMode),
          'from_view_type': _viewModeToString(previousViewMode),
        },
      ),
    );

    emit(state.copyWith(viewMode: viewMode));

    // When returning to list view, only reload if list data is empty.
    // List and calendar data are now stored separately, so switching views
    // doesn't clobber data anymore.
    if (viewMode == ReservationViewMode.list &&
        previousViewMode != ReservationViewMode.list) {
      if (state.reservations.data.isEmpty) {
        if (!isClosed) {
          emit(state.copyWith(requestStatus: RequestStatus.loading));
        }
        // Fire and forget; UI already shows loading state.
        unawaited(updateReservationGroup(reloadAllData: false));
      }
      return;
    }

    // Fetch data for the new view if needed
    _fetchDataForCurrentView();
  }

  /// Helper to convert view mode to string for analytics
  String _viewModeToString(ReservationViewMode mode) {
    switch (mode) {
      case ReservationViewMode.list:
        return 'list';
      case ReservationViewMode.currentDay:
        return 'currentDay';
      case ReservationViewMode.threeDays:
        return '3days';
      case ReservationViewMode.month:
        return 'month';
    }
  }

  QueryList<Reservation> _replaceReservationInQueryList(
    QueryList<Reservation> queryList,
    Reservation reservation,
  ) {
    final List<Reservation> data = queryList.data.toList();
    final int index = data.indexWhere(
      (Reservation element) => element.id == reservation.id,
    );
    if (index == -1) {
      return queryList;
    }
    data[index] = reservation;
    return queryList.copyWith(data: data);
  }

  /// Persist UI state: legend visibility
  void setLegendVisible(bool visible) =>
      emit(state.copyWith(isLegendVisible: visible));

  /// Toggle timeline expanded/collapsed state
  void toggleTimelineExpanded() =>
      emit(state.copyWith(isTimelineExpanded: !state.isTimelineExpanded));

  /// Compute merged time slots for collapsed timeline view
  /// Returns list of hour ranges to render in collapsed mode
  /// Merges consecutive empty hours to save vertical space
  List<TimeSlotRange> computeMergedTimeSlots(
    List<Reservation> reservations,
    int startHour,
    int endHour,
  ) {
    // Create set of hours that have reservations
    final Set<int> occupiedHours = <int>{};
    for (final Reservation reservation in reservations) {
      final int startHourOfDay = reservation.startTime.hour;
      final int endHourOfDay = reservation.finishTime.hour;
      for (int h = startHourOfDay; h <= endHourOfDay; h++) {
        occupiedHours.add(h);
      }
    }

    // Build list of time slot ranges
    final List<TimeSlotRange> slots = <TimeSlotRange>[];
    int currentStart = startHour;
    bool inEmptyRange = !occupiedHours.contains(startHour);

    for (int hour = startHour; hour <= endHour; hour++) {
      final bool hasReservation = occupiedHours.contains(hour);

      if (inEmptyRange && hasReservation) {
        // Transitioning from empty to occupied
        if (hour > currentStart) {
          // Add merged empty range
          slots.add(
            TimeSlotRange(start: currentStart, end: hour - 1, isEmpty: true),
          );
        }
        currentStart = hour;
        inEmptyRange = false;
      } else if (!inEmptyRange && !hasReservation) {
        // Transitioning from occupied to empty
        if (hour > currentStart) {
          // Add occupied range (each hour separately for reservation rendering)
          for (int h = currentStart; h < hour; h++) {
            slots.add(TimeSlotRange(start: h, end: h, isEmpty: false));
          }
        }
        currentStart = hour;
        inEmptyRange = true;
      } else if (!inEmptyRange && hasReservation && hour == currentStart) {
        // Single occupied hour, add it individually
        continue;
      }
    }

    // Handle final range
    if (inEmptyRange && endHour >= currentStart) {
      slots.add(
        TimeSlotRange(start: currentStart, end: endHour, isEmpty: true),
      );
    } else if (!inEmptyRange) {
      for (int h = currentStart; h <= endHour; h++) {
        if (occupiedHours.contains(h)) {
          slots.add(TimeSlotRange(start: h, end: h, isEmpty: false));
        }
      }
    }

    return slots;
  }

  /// Persist month page index (calendar)
  void setMonthPageIndex(int index, {bool refreshImmediately = false}) {
    emit(
      state.copyWith(
        monthPageIndex: index,
        calendarRequestStatus: RequestStatus.loading,
      ),
    );
    if (refreshImmediately) {
      // Track refresh event
      eventSender?.addEvent(
        AnalyticsEvent(shareekEventTags.refreshAppointmentsMonth),
      );
      // Cancel any pending debounce and fetch immediately, forcing reload
      _dateRangeDebounceTimer?.cancel();
      unawaited(_fetchDataForCurrentView(forceReload: true));
    } else {
      _debounceFetchDataForCurrentView();
    }
  }

  /// Persist three-days page index
  void setThreeDaysPageIndex(int index, {bool refreshImmediately = false}) {
    emit(
      state.copyWith(
        threeDaysPageIndex: index,
        calendarRequestStatus: RequestStatus.loading,
      ),
    );
    if (refreshImmediately) {
      // Track refresh event
      eventSender?.addEvent(
        AnalyticsEvent(shareekEventTags.refreshAppointments3days),
      );
      _dateRangeDebounceTimer?.cancel();
      unawaited(_fetchDataForCurrentView(forceReload: true));
    } else {
      _debounceFetchDataForCurrentView();
    }
  }

  /// Persist current-day selected date
  void setCurrentDayDate(DateTime day, {bool refreshImmediately = false}) {
    final DateTime normalizedDay = DateTime(day.year, day.month, day.day);
    emit(
      state.copyWith(
        currentDayDate: normalizedDay,
        calendarRequestStatus: RequestStatus.loading,
      ),
    );
    if (refreshImmediately) {
      _dateRangeDebounceTimer?.cancel();
      unawaited(_fetchDataForCurrentView(forceReload: true));
    } else {
      _debounceFetchDataForCurrentView();
    }
  }

  /// Expand a specific day with context dates for navigation
  void expandDay(DateTime day, List<DateTime> contextDates) =>
      emit(state.copyWith(expandedDay: day, expandedDayContext: contextDates));

  /// Collapse the expanded day detail view
  void collapseDayDetail() => emit(state.copyWith(clearExpandedDay: true));

  /// Navigate to a different day in the expanded view
  void navigateToExpandedDay(DateTime day) {
    if (state.expandedDayContext != null) {
      emit(state.copyWith(expandedDay: day));
    }
  }

  /// Initialize the cubit by loading initial data
  Future<void> init() async {
    registerDevice();

    // Only initialize if we don't have data yet
    if (state.requestStatus == RequestStatus.loading &&
        state.reservations.data.isEmpty) {
      final UserPreferences userPreferences =
          GetIt.I<UserSettingsCubit>().state.userPreferences;
      await updateReservationGroup(
        userPreferences: userPreferences,
        reloadAllData: true,
      );
    }
  }

  /// Update the reservation group.
  ///
  /// Returns a [Future] of [bool] indicating the success of the operation.
  Future<bool> updateReservationGroup({
    UserPreferences? userPreferences,
    bool reloadAllData = false,
  }) async {
    try {
      if (reloadAllData) {
        String? eventName;
        switch (state.viewMode) {
          case ReservationViewMode.list:
            eventName = shareekEventTags.refreshAppointmentsList;
            break;
          case ReservationViewMode.currentDay:
            eventName = shareekEventTags.refreshAppointmentsCurrentDay;
            break;
          case ReservationViewMode.threeDays:
            eventName = shareekEventTags.refreshAppointments3days;
            break;
          case ReservationViewMode.month:
            eventName = shareekEventTags.refreshAppointmentsMonth;
            break;
        }
        eventSender?.addEvent(AnalyticsEvent(eventName));
      }
      List<User> specialists = List<User>.from(state.specialists);
      List<Service> services = List<Service>.from(state.allServices);
      List<ServicesPackage> servicesPackages = List<ServicesPackage>.from(
        state.allServicesPackages,
      );

      // Retrieve base data.
      if (reloadAllData) {
        await Future.wait(<Future<void>>[
          getUsers().then(
            (List<User>? value) => specialists = value ?? <User>[],
          ),
          if (userPreferences != null) ...<Future<void>>[
            getServices(
              userPreferences,
            ).then((List<Service>? value) => services = value ?? <Service>[]),
            getServicesPackages(userPreferences).then(
              (List<ServicesPackage>? value) =>
                  servicesPackages = value ?? <ServicesPackage>[],
            ),
          ],
        ]);
      }
      // Retrieve reservations.
      final bool result = await _reservationRepository
          .getReservations(
            filterData: state.filterData,
            services: services,
            servicesPackages: servicesPackages,
          )
          .then(
            (Either<ApiException, QueryList<Reservation>> value) => value.fold(
              (ApiException error) {
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.appointmentsLoadFailure,
                    properties: <String, dynamic>{
                      'failure_reason': error.message,
                      'response_code': error.statusCode ?? '',
                    },
                  ),
                );
                if (!isClosed) {
                  emit(
                    state.copyWith(
                      allServicesPackages: servicesPackages,
                      allServices: services,
                      specialists: specialists,
                      requestStatus: RequestStatus.failure,
                    ),
                  );
                }
                return false;
              },
              (QueryList<Reservation> value) {
                final Map<String, List<Reservation>> newDailyReservations =
                    value.data.toList().groupIntoDays();

                if (!isClosed) {
                  eventSender?.addEvent(
                    AnalyticsEvent(
                      shareekEventTags.appointmentsLoadSuccessfull,
                    ),
                  );
                  emit(
                    state.copyWith(
                      reservations: value,
                      dailyReservations: newDailyReservations,
                      allServicesPackages: servicesPackages,
                      allServices: services,
                      specialists: specialists,
                      requestStatus: RequestStatus.success,
                      filterData: state.filterData,
                    ),
                  );
                }
                return true;
              },
            ),
          );

      return result;
    } catch (e, s) {
      eventSender?.addEvent(
        AnalyticsEvent(
          shareekEventTags.appointmentsLoadFailure,
          properties: <String, dynamic>{
            'failure_reason': e.toString(),
            'response_code': '',
          },
        ),
      );
      logger.e('Error on updateReservationGroup $e', error: e, stackTrace: s);
      if (!isClosed) emit(state.copyWith(requestStatus: RequestStatus.failure));
      return false;
    }
  }

  Future<bool> loadMoreReservations() async {
    try {
      if (state.reservations.isLastPage) {
        return false;
      }

      return await _reservationRepository
          .getReservations(
            filterData: state.filterData,
            oldQueryList: state.reservations,
            services: state.allServices,
            servicesPackages: state.allServicesPackages,
          )
          .then(
            (Either<ApiException, QueryList<Reservation>> value) => value.fold(
              (ApiException error) {
                logger.e('Load more reservations error: $error');
                return false;
              },
              (QueryList<Reservation> value) {
                final Map<String, List<Reservation>> newDailyReservations =
                    value.data.toList().groupIntoDays();

                if (!isClosed) {
                  emit(
                    state.copyWith(
                      reservations: value,
                      dailyReservations: newDailyReservations,
                      requestStatus: RequestStatus.success,
                    ),
                  );
                }

                return value.isNotLastPage;
              },
            ),
          );
    } catch (e, s) {
      logger.e('Error on loadMoreReservations $e', error: e, stackTrace: s);
      return false;
    }
  }

  /// Retrieve all salon specialists.
  Future<List<User>?> getUsers() async => _userRepository
      .getFilteredUsers(statuses: <String>[], roles: <String>[])
      .then(
        (Either<ApiException, List<User>> value) =>
            value.fold((ApiException error) {
              logger.e('Get specialists error: $error');
              return null;
            }, (List<User> value) => value),
      );

  /// Retrieve all services.
  Future<List<Service>?> getServices(UserPreferences userPreferences) async =>
      _servicesRepository
          .getAllServices(userPreferences: userPreferences)
          .then(
            (Either<ApiException, List<Service>> value) =>
                value.fold((ApiException error) {
                  logger.e('Get services error: $error');
                  return null;
                }, (List<Service> value) => value),
          );

  /// Retrieve all services packages.
  Future<List<ServicesPackage>?> getServicesPackages(
    UserPreferences userPreferences,
  ) async => _servicesRepository
      .getAllServicesPackages(userPreferences: userPreferences)
      .then(
        (Either<ApiException, List<ServicesPackage>> value) =>
            value.fold((ApiException error) {
              logger.e('Get services packages error: $error');
              return null;
            }, (List<ServicesPackage> value) => value),
      );

  // /// Resort the reservations.
  // void resortReservations({SortBy? sortBy}) {
  //   final List<Reservation> allReservations = state.reservations.data.toList();

  //   emit(
  //     state.copyWith(
  //       dailyReservations: allReservations.groupIntoDays(
  //         sortBy ?? SortBy.newest,
  //       ),
  //       reservations: state.reservations.copyWith(data: allReservations),
  //       filterData: state.filterData.copyWith(
  //         sortBy: sortBy,
  //         removeSortBy: sortBy == null,
  //       ),
  //     ),
  //   );
  // }

  /// Update reservation object.
  /// [reservation] is the reservation to be updated.
  ///
  void updateReservation(Reservation reservation) {
    final QueryList<Reservation> updatedListReservations =
        _replaceReservationInQueryList(state.reservations, reservation);
    final QueryList<Reservation> updatedCalendarReservations =
        _replaceReservationInQueryList(state.calendarReservations, reservation);

    // Update services in allServices list with prices from the reservation
    List<Service> updatedAllServices = state.allServices.toList();
    for (final Service reservationService in reservation.services) {
      final int serviceIndex = updatedAllServices.indexWhere(
        (Service s) => s.id == reservationService.id,
      );
      if (serviceIndex != -1) {
        updatedAllServices[serviceIndex] = reservationService;
      }
    }

    // Update packages in allServicesPackages list with prices from the reservation
    List<ServicesPackage> updatedAllPackages = state.allServicesPackages
        .toList();
    for (final ServicesPackage reservationPackage
        in reservation.servicesPackage) {
      final int packageIndex = updatedAllPackages.indexWhere(
        (ServicesPackage p) => p.id == reservationPackage.id,
      );
      if (packageIndex != -1) {
        updatedAllPackages[packageIndex] = reservationPackage;
      }
    }

    if (isClosed) return;

    emit(
      state.copyWith(
        reservations: updatedListReservations,
        dailyReservations: updatedListReservations.data
            .toList()
            .groupIntoDays(),
        calendarReservations: updatedCalendarReservations,
        calendarDailyReservations: _groupReservationsByDay(
          updatedCalendarReservations.data,
        ),
        allServices: updatedAllServices,
        allServicesPackages: updatedAllPackages,
      ),
    );
  }

  /// Insert or update a reservation in both list and calendar datasets and
  /// update derived groupings. Optionally refresh from server afterwards.
  void upsertReservation(Reservation reservation, {bool refreshAfter = true}) {
    // Helper to insert or replace reservation in a QueryList
    QueryList<Reservation> upsertInQueryList(
      QueryList<Reservation> queryList,
      Reservation r,
    ) {
      final List<Reservation> data = queryList.data.toList();
      final int idx = data.indexWhere(
        (Reservation element) => element.id == r.id,
      );
      if (idx == -1) {
        data.insert(0, r);
      } else {
        data[idx] = r;
      }
      return queryList.copyWith(data: data);
    }

    final QueryList<Reservation> updatedListReservations = upsertInQueryList(
      state.reservations,
      reservation,
    );
    final QueryList<Reservation> updatedCalendarReservations =
        upsertInQueryList(state.calendarReservations, reservation);

    // Update services and packages like updateReservation
    List<Service> updatedAllServices = state.allServices.toList();
    for (final Service reservationService in reservation.services) {
      final int serviceIndex = updatedAllServices.indexWhere(
        (Service s) => s.id == reservationService.id,
      );
      if (serviceIndex != -1) {
        updatedAllServices[serviceIndex] = reservationService;
      }
    }

    List<ServicesPackage> updatedAllPackages = state.allServicesPackages
        .toList();
    for (final ServicesPackage reservationPackage
        in reservation.servicesPackage) {
      final int packageIndex = updatedAllPackages.indexWhere(
        (ServicesPackage p) => p.id == reservationPackage.id,
      );
      if (packageIndex != -1) {
        updatedAllPackages[packageIndex] = reservationPackage;
      }
    }

    if (isClosed) return;

    emit(
      state.copyWith(
        reservations: updatedListReservations,
        dailyReservations: updatedListReservations.data
            .toList()
            .groupIntoDays(),
        calendarReservations: updatedCalendarReservations,
        calendarDailyReservations: _groupReservationsByDay(
          updatedCalendarReservations.data,
        ),
        allServices: updatedAllServices,
        allServicesPackages: updatedAllPackages,
      ),
    );

    if (refreshAfter) {
      // Refresh in background to ensure server authoritative state
      unawaited(updateReservationGroup(reloadAllData: false));
    }
  }

  void setServicesPackages(List<ServicesPackage> servicesPackages) {
    emit(state.copyWith(allServicesPackages: servicesPackages));
  }

  void setServices(List<Service> services) {
    emit(state.copyWith(allServices: services));
  }

  void setSpecialists(List<User> specialists) {
    emit(state.copyWith(specialists: specialists));
  }

  /// Register a device with the backend via [PosRepository].
  ///
  /// Returns `true` when registration succeeds, otherwise `false`.
  Future<bool> registerDevice() async {
    try {
      // Check if already registered
      final String? salonId = _appServices.salon?.id;
      if (salonId == null) {
        return false;
      }

      final AuthSettings? authSettings = _appServices.authSettings;
      final bool isRegistered =
          authSettings?.registeredPosDevices.containsKey(salonId) ?? false;
      if (isRegistered) {
        return true;
      }

      // Check Requirements
      // Web doesn't support POS functionality
      if (kIsWeb) {
        return false;
      }

      // Ensure the platform is Android
      if (!Platform.isAndroid) {
        return false;
      }

      // Check NFC availability
      final bool hasNfc =
          await (GetIt.I.getSafe<NearpayHelperImpl>() ?? NearpayHelperImpl())
              .isNfcEnabled();

      if (!hasNfc) {
        return false;
      }

      final String? deviceId = _appServices.deviceId;

      if (deviceId == null) {
        return false;
      }

      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      final AndroidDeviceInfo info = await deviceInfo.androidInfo;
      final DeviceModel device = DeviceModel(
        id: '',
        name: info.name,
        model: '${info.manufacturer} ${info.model}',
        deviceId: deviceId,
      );

      final Either<ApiException, void> result = await _posRepository
          .registerDevice(device: device);
      logger.i('Register device result: $result');
      return result.fold(
        (ApiException error) {
          logger.e('Register device failed: $error');
          return false;
        },
        (_) async {
          await _appServices.updateAuthSettings(
            authSettings!.copyWith(
              registeredPosDevices: <String, String>{
                ...authSettings.registeredPosDevices,
                salonId: deviceId,
              },
            ),
          );

          return true;
        },
      );
    } catch (e, s) {
      logger.e('Error registering device', error: e, stackTrace: s);
      return false;
    }
  }

  /// Update filter data.
  /// [filterData] is the filter data to be updated.
  void updateFilterData(FilterData filterData) =>
      emit(state.copyWith(filterData: filterData));

  /// Update service in all reservations and packages
  void updateServiceInReservations(Service updatedService) {
    // Update the service in the allServices list
    final List<Service> updatedServices = state.allServices
        .map(
          (Service service) =>
              service.id == updatedService.id ? updatedService : service,
        )
        .toList();

    if (!isClosed) {
      emit(state.copyWith(allServices: updatedServices));
    }
  }

  /// Update service package in all reservations
  void updateServicePackageInReservations(ServicesPackage updatedPackage) {
    // Update the package in the allServicesPackages list
    final List<ServicesPackage> updatedPackages = state.allServicesPackages
        .map(
          (ServicesPackage package) =>
              package.id == updatedPackage.id ? updatedPackage : package,
        )
        .toList();
    if (!isClosed) {
      emit(state.copyWith(allServicesPackages: updatedPackages));
    }
  }

  /// Debounce fetch to avoid excessive API calls during rapid page changes
  void _debounceFetchDataForCurrentView() {
    _dateRangeDebounceTimer?.cancel();
    _dateRangeDebounceTimer = Timer(
      const Duration(milliseconds: 500),
      () => _fetchDataForCurrentView(),
    );
  }

  /// Fetch data for the currently visible date range based on view mode
  Future<void> _fetchDataForCurrentView({bool forceReload = false}) async {
    if (state.viewMode == ReservationViewMode.list) {
      return;
    }

    final (DateTime startDate, DateTime endDate) = _getVisibleDateRange();

    final bool isCalendarView =
        state.viewMode == ReservationViewMode.month ||
        state.viewMode == ReservationViewMode.threeDays ||
        state.viewMode == ReservationViewMode.currentDay;

    // If not forcing reload, check if we already have data for the currently-visible range.
    if (!forceReload) {
      if (state.loadedStartDate != null && state.loadedEndDate != null) {
        if (startDate.isAfter(state.loadedStartDate!) ||
            startDate.isAtSameMomentAs(state.loadedStartDate!)) {
          if (endDate.isBefore(state.loadedEndDate!) ||
              endDate.isAtSameMomentAs(state.loadedEndDate!)) {
            // Data already loaded, no need to fetch.
            // Reset overlay if it was set to loading.
            if (isCalendarView && state.calendarRequestStatus.isLoading) {
              emit(
                state.copyWith(calendarRequestStatus: RequestStatus.success),
              );
              _setCalendarSuccessTemporarily();
            }
            return;
          }
        }
      }
    }

    // Only set loading state if we're actually going to fetch new data
    if (isCalendarView && !state.calendarRequestStatus.isLoading) {
      // Use a short delay to avoid flashing loading state for cached data
      await Future.delayed(const Duration(milliseconds: 50));
      if (!isClosed && !state.calendarRequestStatus.isLoading) {
        emit(state.copyWith(calendarRequestStatus: RequestStatus.loading));
      }
    }

    // Fetch data for the visible range only.
    final bool shouldMergeForView =
        !forceReload || state.viewMode == ReservationViewMode.currentDay;

    await _fetchReservationsForDateRange(
      startDate,
      endDate,
      mergeWithExisting: shouldMergeForView,
    );
  }

  /// Get visible date range based on current view mode and page index
  (DateTime, DateTime) _getVisibleDateRange() {
    final DateTime today = DateTimeUtils.getCurrentTimeInSalonTimezone();

    switch (state.viewMode) {
      case ReservationViewMode.list:
        // For list view, load data for the current filter or default range
        if (state.filterData.startDate != null &&
            state.filterData.endDate != null) {
          return (state.filterData.startDate!, state.filterData.endDate!);
        }
        // Default: current month ± 1 month
        return (
          DateTime(today.year, today.month - 1, 1),
          DateTime(today.year, today.month + 2, 0),
        );

      case ReservationViewMode.threeDays:
        // Calculate visible 3-day window centered on the current day
        const int centerPageIndex = 365;
        final int daysDiff = state.threeDaysPageIndex - centerPageIndex;
        final DateTime centerDate = DateTime(
          today.year,
          today.month,
          today.day,
        ).add(Duration(days: daysDiff));
        // Show the center day plus one day on each side (3 days total)
        return (
          centerDate.subtract(const Duration(days: 1)),
          centerDate.add(const Duration(days: 3)),
        );

      case ReservationViewMode.currentDay:
        final DateTime currentDay = DateTime(
          state.currentDayDate.year,
          state.currentDayDate.month,
          state.currentDayDate.day,
        );
        return (currentDay.add(const Duration(days: 1)), currentDay.add(const Duration(days: 2)));

      case ReservationViewMode.month:
        // Calculate visible month
        final List<DateTime> allMonths = _generateMonthsList();
        if (state.monthPageIndex >= 0 &&
            state.monthPageIndex < allMonths.length) {
          final DateTime month = allMonths[state.monthPageIndex];
          return (
            DateTime(month.year, month.month, 1),
            DateTime(month.year, month.month + 1, 0),
          );
        }
        // Fallback to current month
        return (
          DateTime(today.year, today.month, 1),
          DateTime(today.year, today.month + 1, 0),
        );
    }
  }

  /// Generate months list matching calendar view logic
  List<DateTime> _generateMonthsList() {
    final DateTime today = DateTimeUtils.getCurrentTimeInSalonTimezone();
    final List<DateTime> months = <DateTime>[];
    final int currentYear = today.year;

    // Previous year
    for (int month = 1; month <= 12; month++) {
      months.add(DateTime(currentYear - 1, month));
    }
    // Current year
    for (int month = 1; month <= 12; month++) {
      months.add(DateTime(currentYear, month));
    }
    // Next year
    for (int month = 1; month <= 12; month++) {
      months.add(DateTime(currentYear + 1, month));
    }
    return months;
  }

  /// Fetch reservations for specific date range
  Future<void> _fetchReservationsForDateRange(
    DateTime startDate,
    DateTime endDate, {
    bool mergeWithExisting = true,
  }) async {
    try {
      // Set loading state for calendar views
      if (state.viewMode == ReservationViewMode.month ||
          state.viewMode == ReservationViewMode.threeDays ||
          state.viewMode == ReservationViewMode.currentDay) {
        emit(state.copyWith(calendarRequestStatus: RequestStatus.loading));
      }

      // Create filter data with date range
      final FilterData dateFilter = state.filterData.copyWith(
        startDate: startDate,
        endDate: endDate,
      );

      // For calendar views (month and threeDays), load all pages at once
      final bool shouldLoadAll =
          state.viewMode == ReservationViewMode.month ||
          state.viewMode == ReservationViewMode.threeDays;

      // Fetch reservations with date filter
      final Either<ApiException, QueryList<Reservation>> result =
          await _reservationRepository.getReservations(
            services: state.allServices,
            servicesPackages: state.allServicesPackages,
            filterData: dateFilter,
            loadAll: shouldLoadAll,
          );

      result.fold(
        (ApiException error) {
          logger.e('Error fetching reservations for date range: $error');
          if (!isClosed) {
            emit(state.copyWith(calendarRequestStatus: RequestStatus.failure));
          }
        },
        (QueryList<Reservation> reservations) {
          final bool hasLoadedRange =
              state.loadedStartDate != null && state.loadedEndDate != null;
          final bool shouldMerge =
              mergeWithExisting &&
              hasLoadedRange &&
              state.calendarReservations.data.isNotEmpty;

          final List<Reservation> mergedReservations = shouldMerge
              ? _mergeReservationLists(
                  state.calendarReservations.data,
                  reservations.data,
                )
              : reservations.data.toList();

          mergedReservations.sort(
            (Reservation a, Reservation b) =>
                a.startTime.compareTo(b.startTime),
          );

          final Map<String, List<Reservation>> mergedDailyReservations =
              shouldMerge
              ? _mergeReservationsByDay(
                  state.calendarDailyReservations,
                  _groupReservationsByDay(reservations.data),
                )
              : _groupReservationsByDay(reservations.data);

          final DateTime newLoadedStart = shouldMerge
              ? (state.loadedStartDate!.isBefore(startDate)
                    ? state.loadedStartDate!
                    : startDate)
              : startDate;
          final DateTime newLoadedEnd = shouldMerge
              ? (state.loadedEndDate!.isAfter(endDate)
                    ? state.loadedEndDate!
                    : endDate)
              : endDate;

          if (!isClosed) {
            // Update state with new reservations and loaded date range
            emit(
              state.copyWith(
                calendarReservations: reservations.copyWith(
                  data: mergedReservations,
                ),
                calendarDailyReservations: mergedDailyReservations,
                loadedStartDate: newLoadedStart,
                loadedEndDate: newLoadedEnd,
                calendarRequestStatus: RequestStatus.success,
              ),
            );
            _setCalendarSuccessTemporarily();
          }
        },
      );
    } catch (e, s) {
      logger.e(
        'Error in _fetchReservationsForDateRange: $e',
        error: e,
        stackTrace: s,
      );
    }
  }

  void _setCalendarSuccessTemporarily() {
    // Cancel any existing timer
    _calendarSuccessTimer?.cancel();
    if (!isClosed) {
      emit(state.copyWith(showCalendarSuccess: true));
    }
    _calendarSuccessTimer = Timer(const Duration(seconds: 0), () {
      if (!isClosed) emit(state.copyWith(showCalendarSuccess: false));
    });
  }

  /// Group reservations by day for efficient lookup
  Map<String, List<Reservation>> _groupReservationsByDay(
    List<Reservation> reservations,
  ) {
    final Map<String, List<Reservation>> grouped =
        <String, List<Reservation>>{};
    for (final Reservation reservation in reservations) {
      final DateTime date = reservation.startTime;
      final String key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => <Reservation>[]).add(reservation);
    }
    return grouped;
  }

  String _reservationKey(Reservation reservation) {
    final String? id = reservation.id;
    if (id != null && id.isNotEmpty) {
      return id;
    }
    return '${reservation.startTime.millisecondsSinceEpoch}'
        '-${reservation.specialistId ?? ''}'
        '-${reservation.createdBy}';
  }

  List<Reservation> _mergeReservationLists(
    List<Reservation> existing,
    List<Reservation> incoming,
  ) {
    final Map<String, Reservation> merged = <String, Reservation>{
      for (final Reservation reservation in existing)
        _reservationKey(reservation): reservation,
    };
    for (final Reservation reservation in incoming) {
      merged[_reservationKey(reservation)] = reservation;
    }
    return merged.values.toList();
  }

  Map<String, List<Reservation>> _mergeReservationsByDay(
    Map<String, List<Reservation>> existing,
    Map<String, List<Reservation>> incoming,
  ) {
    final Map<String, List<Reservation>> merged =
        Map<String, List<Reservation>>.from(existing);

    for (final MapEntry<String, List<Reservation>> entry in incoming.entries) {
      final List<Reservation> existingList =
          merged[entry.key] ?? <Reservation>[];
      final List<Reservation> mergedList =
          _mergeReservationLists(existingList, entry.value)..sort(
            (Reservation a, Reservation b) =>
                a.startTime.compareTo(b.startTime),
          );
      merged[entry.key] = mergedList;
    }

    return merged;
  }

  @override
  Future<void> close() async {
    _dateRangeDebounceTimer?.cancel();
    // Unregister the cubit from GetIt.
    if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
      GetIt.I.unregister<ReservationManagementCubit>();
    }

    await super.close();
  }
}
