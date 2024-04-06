import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/reservation_list_x.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/dummy_data.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/referenceable_order_item.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';

part 'reservation_management_state.dart';

class ReservationManagementCubit extends Cubit<ReservationManagementState> {
  final ReservationRepository _reservationRepository;
  final ServicesRepository _servicesRepository;
  final UserRepository _userRepository;
  final AppSettingsCache _appSettingsCache;
  final bool isDemoMode;

  ReservationManagementCubit(
    this._reservationRepository,
    this._servicesRepository,
    this._userRepository,
    this._appSettingsCache, {
    required this.isDemoMode,
  }) : super(
          const ReservationManagementState(
            requestStatus: RequestStatus.loading,
            showSetupSnackBar: true,
          ),
        );

  /// Update the reservation group.
  /// [filterData] is the filter data to be used to retrieve the reservations.
  ///
  /// Returns a [Future] of [bool] indicating the success of the operation.
  Future<bool> updateReservationGroup({
    FilterData? filterData,
  }) async {
    try {
      List<User> specialists = <User>[];
      List<Service> services = <Service>[];
      List<ServicesPackage> servicesPackages = <ServicesPackage>[];

      if (isDemoMode) {
        // Retrieve base data.
        specialists = DummyData.usersWithoutAdmin;
        services = DummyData.services;
        servicesPackages = DummyData.servicesPackages;

        // Retrieve reservations from cache.
        final List<Reservation> reservations = _appSettingsCache
            .getReservationList()
            .filterReservation(filterData ?? state.filterData);
        emit(
          state.copyWith(
            reservations: reservations,
            dailyReservations: reservations.groupIntoDays(),
            allServicesPackages: servicesPackages,
            allServices: services,
            specialists: specialists,
            requestStatus: RequestStatus.success,
            showSetupSnackBar: false,
            filterData: filterData ?? state.filterData,
          ),
        );

        return true;
      } else {
        // Retrieve base data.
        await Future.wait(<Future<void>>[
          getSpecialists()
              .then((List<User>? value) => specialists = value ?? <User>[]),
          getServices()
              .then((List<Service>? value) => services = value ?? <Service>[]),
          getServicesPackages().then(
            (List<ServicesPackage>? value) =>
                servicesPackages = value ?? <ServicesPackage>[],
          ),
        ]);

        // Retrieve reservations.
        return await _reservationRepository
            .getReservation(reservationFilter: filterData ?? state.filterData)
            .then(
              (Either<ApiException, List<Reservation>> value) => value.fold(
                (ApiException error) {
                  emit(
                    state.copyWith(
                      allServicesPackages: servicesPackages,
                      allServices: services,
                      specialists: specialists,
                      requestStatus: RequestStatus.failure,
                      showSetupSnackBar: true,
                    ),
                  );
                  return false;
                },
                (List<Reservation> value) {
                  final List<Reservation> reservations = <Reservation>[];
                  // Assign services & packages to the reservations.
                  for (final Reservation element in value) {
                    reservations.add(
                      element.copyWith(
                        services: services
                            .where(
                              (Service service) => element.orderItems.any(
                                (ReferenceableOrderItem orderItem) =>
                                    orderItem.serviceId == service.id &&
                                    orderItem.type.isService,
                              ),
                            )
                            .toList(),
                        servicesPackage: servicesPackages
                            .where(
                              (ServicesPackage servicesPackage) =>
                                  element.orderItems.any(
                                (ReferenceableOrderItem orderItem) =>
                                    orderItem.serviceId == servicesPackage.id &&
                                    orderItem.type.isServicePackage,
                              ),
                            )
                            .toList(),
                      ),
                    );
                  }

                  emit(
                    state.copyWith(
                      reservations: reservations,
                      dailyReservations: reservations.groupIntoDays(),
                      allServicesPackages: servicesPackages,
                      allServices: services,
                      specialists: specialists,
                      requestStatus: RequestStatus.success,
                      showSetupSnackBar: true,
                    ),
                  );

                  // If there an active sort by, resort the reservations.
                  if (state.filterData.sortBy != null) {
                    resortReservations(sortBy: state.filterData.sortBy);
                  }

                  return true;
                },
              ),
            );
      }
    } catch (e) {
      logger.e('Error on updateReservationGroup $e');
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return false;
    }
  }

  /// Retrieve all salon specialists.
  Future<List<User>?> getSpecialists() async => _userRepository.getUsers().then(
        (Either<ApiException, List<User>> value) => value.fold(
          (ApiException error) {
            logger.e('Get specialists error: $error');
            return null;
          },
          (List<User> value) => value,
        ),
      );

  /// Retrieve all services.
  Future<List<Service>?> getServices() async =>
      _servicesRepository.getAllServices().then(
            (Either<ApiException, List<Service>> value) => value.fold(
              (ApiException error) {
                logger.e('Get services error: $error');
                return null;
              },
              (List<Service> value) => value,
            ),
          );

  /// Retrieve all services packages.
  Future<List<ServicesPackage>?> getServicesPackages() async =>
      _servicesRepository.getAllServicesPackages().then(
            (Either<ApiException, List<ServicesPackage>> value) => value.fold(
              (ApiException error) {
                logger.e('Get services packages error: $error');
                return null;
              },
              (List<ServicesPackage> value) => value,
            ),
          );

  /// Resort the reservations.
  void resortReservations({
    SortBy? sortBy,
  }) {
    final List<Reservation> allReservations = state.reservations.toList();
    Map<String, List<Reservation>>? updatedDailyReservations;

    switch (sortBy) {
      case SortBy.newest:
        allReservations.sort(
          (Reservation a, Reservation b) => a.startTime.compareTo(b.startTime),
        );
        updatedDailyReservations = allReservations.groupIntoDays(doSort: false);
        break;

      case SortBy.oldest:
        allReservations.sort(
          (Reservation a, Reservation b) => b.startTime.compareTo(a.startTime),
        );
        updatedDailyReservations = allReservations.groupIntoDays(doSort: false);
        break;

      case SortBy.highest:
        allReservations.sort(
          (Reservation a, Reservation b) =>
              b.actualPrice.compareTo(a.actualPrice),
        );
        updatedDailyReservations = allReservations.groupIntoDays(doSort: false);
        break;

      case SortBy.lowest:
        allReservations.sort(
          (Reservation a, Reservation b) =>
              a.actualPrice.compareTo(b.actualPrice),
        );
        updatedDailyReservations = allReservations.groupIntoDays(doSort: false);
        break;

      default:
        updatedDailyReservations = allReservations.groupIntoDays(doSort: true);
        break;
    }

    emit(
      state.copyWith(
        reservations: allReservations,
        dailyReservations: updatedDailyReservations,
        filterData: state.filterData.copyWith(
          sortBy: sortBy,
          removeSortBy: sortBy == null,
        ),
      ),
    );
  }

  /// Add a new reservation to the list.
  /// [reservation] is the reservation to be added.
  ///
  void addReservation(Reservation reservation) {
    final List<Reservation> allReservations = state.reservations.toList();
    allReservations.add(reservation);

    emit(
      state.copyWith(
        reservations: allReservations,
        dailyReservations: allReservations.groupIntoDays(
          doSort: state.filterData.sortBy == null,
        ),
      ),
    );
  }

  /// Update reservation object.
  /// [reservation] is the reservation to be updated.
  ///
  void updateReservation(Reservation reservation) {
    final List<Reservation> allReservations = state.reservations.toList();
    final int index = allReservations
        .indexWhere((Reservation element) => element.id == reservation.id);
    allReservations[index] = reservation;

    emit(
      state.copyWith(
        reservations: allReservations,
        dailyReservations: allReservations.groupIntoDays(
          doSort: state.filterData.sortBy == null,
        ),
      ),
    );
  }

  void updateFilterData(FilterData filterData) =>
      emit(state.copyWith(filterData: filterData));
}
