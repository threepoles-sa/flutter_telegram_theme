import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/reservation_list_x.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/filter_data.dart';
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

  ReservationManagementCubit(
    this._reservationRepository,
    this._servicesRepository,
    this._userRepository,
  ) : super(
          const ReservationManagementState(
            requestStatus: RequestStatus.loading,
          ),
        );

  Future<void> updateReservationGroup({
    FilterData? filterData,
  }) async {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
      ),
    );

    try {
      List<User> specialists = <User>[];
      List<Service> services = <Service>[];
      List<ServicesPackage> servicesPackages = <ServicesPackage>[];
      List<ServicesPackage> tempServicesPackages = <ServicesPackage>[];

      // Retrieve base data.
      await Future.wait(<Future<void>>[
        getSpecialists()
            .then((List<User>? value) => specialists = value ?? <User>[]),
        getServices()
            .then((List<Service>? value) => services = value ?? <Service>[]),
        getServicesPackages().then(
          (List<ServicesPackage>? value) =>
              tempServicesPackages = value ?? <ServicesPackage>[],
        ),
      ]);

      // Set each service into packages
      for (ServicesPackage package in tempServicesPackages) {
        package = package.copyWith(
          services: services.getByIds(package.servicesIds),
        );
        servicesPackages.add(package);
      }

      // Retrieve reservations.
      return await _reservationRepository
          .getReservation(reservationFilter: filterData ?? state.filterData)
          .then(
            (Either<ApiException, List<Reservation>> value) => value.fold(
              (ApiException error) => emit(
                state.copyWith(
                  allServicesPackages: servicesPackages,
                  allServices: services,
                  specialists: specialists,
                  requestStatus: RequestStatus.failure,
                ),
              ),
              (List<Reservation> value) => emit(
                state.copyWith(
                  reservations: value,
                  dailyReservations: value.groupIntoDays(),
                  allServicesPackages: servicesPackages,
                  allServices: services,
                  specialists: specialists,
                  requestStatus: RequestStatus.success,
                ),
              ),
            ),
          );
    } catch (e) {
      logger.e('Error on updateReservationGroup $e');
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Retrieve all salon specialists.
  Future<List<User>?> getSpecialists() async => _userRepository.getUsers().then(
        (Either<ApiException, List<User>> value) => value.fold(
          (ApiException error) => null,
          (List<User> value) => value,
        ),
      );

  /// Retrieve all services.
  Future<List<Service>?> getServices() async =>
      _servicesRepository.getAllServices().then(
            (Either<ApiException, List<Service>> value) => value.fold(
              (ApiException error) => null,
              (List<Service> value) => value,
            ),
          );

  /// Retrieve all services packages.
  Future<List<ServicesPackage>?> getServicesPackages() async =>
      _servicesRepository.getAllServicesPackages().then(
            (Either<ApiException, List<ServicesPackage>> value) => value.fold(
              (ApiException error) => null,
              (List<ServicesPackage> value) => value,
            ),
          );

  /// Resort the reservations.
  void resortReservations({SortBy? sortBy}) {
    final List<Reservation> allReservations = state.reservations.toList();
    Map<String, List<Reservation>>? updatedDailyReservations;

    switch (sortBy) {
      case SortBy.newest:
        allReservations.sort(
          (Reservation a, Reservation b) => b.startTime.compareTo(a.startTime),
        );
        updatedDailyReservations = allReservations.groupIntoDays(doSort: false);
        break;

      case SortBy.oldest:
        allReservations.sort(
          (Reservation a, Reservation b) => a.startTime.compareTo(b.startTime),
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
}
