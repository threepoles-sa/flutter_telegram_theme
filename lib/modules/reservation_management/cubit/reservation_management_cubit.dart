import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/reservation_list_x.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/dummy_data.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/query_list.dart';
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
  final User currentUser;
  final bool isDemoMode;

  ReservationManagementCubit(
    this._reservationRepository,
    this._servicesRepository,
    this._userRepository,
    this._appSettingsCache, {
    required this.isDemoMode,
    required this.currentUser,
  }) : super(
          ReservationManagementState(
            requestStatus: RequestStatus.loading,
            filterData: FilterData(
              statuses: const <ElementStatus>[],
              sortBy: SortBy.oldest,
              specialistsIds: currentUser.role.isSpecialist
                  ? <String>[currentUser.id ?? '']
                  : <String>[],
            ),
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
            reservations: QueryList<Reservation>(data: reservations),
            dailyReservations: reservations.groupIntoDays(
              state.filterData.sortBy ?? SortBy.oldest,
            ),
            allServicesPackages: servicesPackages,
            allServices: services,
            specialists: specialists,
            requestStatus: RequestStatus.success,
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
        final bool result = await _reservationRepository
            .getReservation(filterData: filterData ?? state.filterData)
            .then(
              (Either<ApiException, QueryList<Reservation>> value) =>
                  value.fold(
                (ApiException error) {
                  emit(
                    state.copyWith(
                      allServicesPackages: servicesPackages,
                      allServices: services,
                      specialists: specialists,
                      requestStatus: RequestStatus.failure,
                    ),
                  );
                  return false;
                },
                (QueryList<Reservation> value) {
                  final List<Reservation> newReservationList = <Reservation>[];
                  // Assign services & packages to the reservations.
                  for (final Reservation element in value.data) {
                    newReservationList.add(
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

                  final QueryList<Reservation> newQueryList =
                      value.copyWith(data: newReservationList);
                  final Map<String, List<Reservation>> newDailyReservations =
                      newReservationList.toList().groupIntoDays(
                            state.filterData.sortBy ?? SortBy.oldest,
                          );

                  emit(
                    state.copyWith(
                      reservations: newQueryList,
                      dailyReservations: newDailyReservations,
                      allServicesPackages: servicesPackages,
                      allServices: services,
                      specialists: specialists,
                      requestStatus: RequestStatus.success,
                      filterData: filterData ?? state.filterData,
                    ),
                  );
                  return true;
                },
              ),
            );

        return result;
      }
    } catch (e, s) {
      logger.e('Error on updateReservationGroup $e', error: e, stackTrace: s);
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return false;
    }
  }

  Future<bool> loadMoreReservations() async {
    try {
      if (state.reservations.isLastPage) {
        return false;
      }

      return await _reservationRepository
          .getReservation(
            filterData: state.filterData,
            oldQueryList: state.reservations,
          )
          .then(
            (Either<ApiException, QueryList<Reservation>> value) => value.fold(
              (ApiException error) {
                logger.e('Load more reservations error: $error');
                return false;
              },
              (QueryList<Reservation> value) {
                final List<Reservation> reservations = <Reservation>[];
                // Assign services & packages to the reservations.
                for (final Reservation element in value.data) {
                  reservations.add(
                    element.copyWith(
                      services: state.allServices
                          .where(
                            (Service service) => element.orderItems.any(
                              (ReferenceableOrderItem orderItem) =>
                                  orderItem.serviceId == service.id &&
                                  orderItem.type.isService,
                            ),
                          )
                          .toList(),
                      servicesPackage: state.allServicesPackages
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
                    reservations: value.copyWith(data: reservations),
                    dailyReservations: reservations.groupIntoDays(
                      state.filterData.sortBy ?? SortBy.oldest,
                    ),
                  ),
                );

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
  Future<List<User>?> getSpecialists() async => _userRepository.getUsers(
    withoutAdmin: true,
  ).then(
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
  void resortReservations({SortBy? sortBy}) {
    final List<Reservation> allReservations = state.reservations.data.toList();
    Map<String, List<Reservation>>? updatedDailyReservations;

    updatedDailyReservations = allReservations.groupIntoDays(
      sortBy ?? SortBy.oldest,
    );

    emit(
      state.copyWith(
        dailyReservations: updatedDailyReservations,
        reservations: state.reservations.copyWith(data: allReservations),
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
    final List<Reservation> allReservations = state.reservations.data.toList();
    allReservations.add(reservation);

    emit(
      state.copyWith(
        reservations: state.reservations.copyWith(data: allReservations),
        dailyReservations: allReservations.groupIntoDays(
          state.filterData.sortBy ?? SortBy.oldest,
        ),
      ),
    );
  }

  /// Update reservation object.
  /// [reservation] is the reservation to be updated.
  ///
  void updateReservation(Reservation reservation) {
    final List<Reservation> allReservations = state.reservations.data.toList();
    final int index = allReservations
        .indexWhere((Reservation element) => element.id == reservation.id);
    allReservations[index] = reservation;

    emit(
      state.copyWith(
        reservations: state.reservations.copyWith(data: allReservations),
        dailyReservations: allReservations.groupIntoDays(
          state.filterData.sortBy ?? SortBy.oldest,
        ),
      ),
    );
  }

  /// Update filter data.
  /// [filterData] is the filter data to be updated.
  void updateFilterData(FilterData filterData) =>
      emit(state.copyWith(filterData: filterData));
}
