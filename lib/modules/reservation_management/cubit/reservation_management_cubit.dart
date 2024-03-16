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

  Future<void> updateReservationGroup() async {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
      ),
    );

    // Retrieve base data.
    await Future.wait(<Future<void>>[
      getSpecialists(),
      getServices(),
      getServicesPackages(),
    ]);

    // Set each service into packages
    final List<ServicesPackage> updatedPackages = <ServicesPackage>[];
    for (ServicesPackage package in state.allServicesPackages) {
      updatedPackages.add(
        package.copyWith(
          services: state.allServices.getByIds(package.servicesIds),
        ),
      );
    }

    emit(
      state.copyWith(
        allServicesPackages: updatedPackages,
        requestStatus: RequestStatus.success,
      ),
    );

    // Retrieve reservations.
    await _reservationRepository
        .getReservation(reservationFilter: state.filterData)
        .then(
          (Either<ApiException, List<Reservation>> value) => value.fold(
            (ApiException error) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
            },
            (List<Reservation> value) {
              emit(
                state.copyWith(
                  reservations: value,
                  dailyReservations: value.groupIntoDays(),
                  requestStatus: RequestStatus.success,
                ),
              );
            },
          ),
        );
  }

  /// Retrieve all salon specialists.
  Future<void> getSpecialists() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    await _userRepository.getUsers().then(
          (Either<ApiException, List<User>> value) => value.fold(
            (ApiException error) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
            },
            (List<User> value) {
              emit(
                state.copyWith(
                  specialists: value,
                  requestStatus: RequestStatus.success,
                ),
              );
            },
          ),
        );
  }

  /// Retrieve all services.
  Future<void> getServices() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    await _servicesRepository.getAllServices().then(
          (Either<ApiException, List<Service>> value) => value.fold(
            (ApiException error) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
            },
            (List<Service> value) {
              emit(
                state.copyWith(
                  allServices: value,
                  requestStatus: RequestStatus.success,
                ),
              );
            },
          ),
        );
  }

  /// Retrieve all services packages.
  Future<void> getServicesPackages() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    await _servicesRepository.getAllServicesPackages().then(
          (Either<ApiException, List<ServicesPackage>> value) => value.fold(
            (ApiException error) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
            },
            (List<ServicesPackage> value) {
              emit(
                state.copyWith(
                  allServicesPackages: value,
                  requestStatus: RequestStatus.success,
                ),
              );
            },
          ),
        );
  }
}
