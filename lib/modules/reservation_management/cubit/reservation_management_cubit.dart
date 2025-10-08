import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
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
             specialistsIds: currentUser.role.isSpecialist
                 ? <String>[currentUser.id ?? '']
                 : <String>[],
           ),
         ),
       );

  void setFilterData(FilterData filterData) =>
      emit(state.copyWith(filterData: filterData));

  /// Initialize the cubit by loading initial data
  Future<void> init() async {
    eventSender?.addEvent(
      AnalyticsEvent(
        shareekEventTags.reservationListLoadAttempt,
        properties: <String, dynamic>{
          'filter': state.filterData.toString(),
          'action': 'refresh',
        },
      ),
    );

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
      eventSender?.addEvent(
        AnalyticsEvent(
          shareekEventTags.reservationListLoadAttempt,
          properties: <String, dynamic>{
            'filter': state.filterData.toString(),
            'action': reloadAllData ? 'reload' : 'update',
          },
        ),
      );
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
                    shareekEventTags.reservationListLoadFailure,
                    properties: <String, dynamic>{
                      'error': error.message,
                      'filter': state.filterData.toString(),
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
                      shareekEventTags.reservationListLoadSuccess,
                      properties: <String, dynamic>{
                        'count': value.data.length,
                        'filter': state.filterData.toString(),
                      },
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
          shareekEventTags.reservationListLoadFailure,
          properties: <String, dynamic>{
            'error': e.toString(),
            'filter': state.filterData.toString(),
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
      eventSender?.addEvent(
        AnalyticsEvent(
          shareekEventTags.reservationListLoadMoreAttempt,
          properties: <String, dynamic>{
            'filter': state.filterData.toString(),
            'action': 'loadMore',
          },
        ),
      );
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
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.reservationListLoadMoreFailure,
                    properties: <String, dynamic>{
                      'error': error.message,
                      'filter': state.filterData.toString(),
                    },
                  ),
                );
                logger.e('Load more reservations error: $error');
                return false;
              },
              (QueryList<Reservation> value) {
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.reservationListLoadMoreSuccess,
                    properties: <String, dynamic>{
                      'count': value.data.length,
                      'filter': state.filterData.toString(),
                    },
                  ),
                );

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
    final List<Reservation> allReservations = state.reservations.data.toList();
    final int index = allReservations.indexWhere(
      (Reservation element) => element.id == reservation.id,
    );
    allReservations[index] = reservation;
    if (!isClosed) {
      emit(
        state.copyWith(
          reservations: state.reservations.copyWith(data: allReservations),
          dailyReservations: allReservations.groupIntoDays(),
        ),
      );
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

    // Update the service in all packages
    final List<ServicesPackage> updatedPackages = state.allServicesPackages.map(
      (ServicesPackage package) {
        final int serviceIndex = package.services.indexWhere(
          (Service service) => service.id == updatedService.id,
        );

        if (serviceIndex != -1) {
          final List<Service> packageServices = List<Service>.from(
            package.services,
          );
          packageServices[serviceIndex] = updatedService;

          return package.copyWith(services: packageServices);
        }
        return package;
      },
    ).toList();

    // Update the service in all reservations
    final List<Reservation> updatedReservationsList = state.reservations.data
        .map((Reservation reservation) {
          // Update services in the reservation
          final List<Service> reservationServices = reservation.services
              .map(
                (Service service) =>
                    service.id == updatedService.id ? updatedService : service,
              )
              .toList();

          // Update services in packages within the reservation
          final List<ServicesPackage> reservationPackages = reservation
              .servicesPackage
              .map((ServicesPackage package) {
                final int serviceIndex = package.services.indexWhere(
                  (Service service) => service.id == updatedService.id,
                );

                if (serviceIndex != -1) {
                  final List<Service> packageServices = List<Service>.from(
                    package.services,
                  );
                  packageServices[serviceIndex] = updatedService;

                  return package.copyWith(services: packageServices);
                }
                return package;
              })
              .toList();

          // Return updated reservation if anything changed
          if (reservationServices != reservation.services ||
              reservationPackages != reservation.servicesPackage) {
            return reservation.copyWith(
              services: reservationServices,
              servicesPackage: reservationPackages,
            );
          }
          return reservation;
        })
        .toList();

    // Regroup the reservations by day
    final Map<String, List<Reservation>> newDailyReservations =
        updatedReservationsList.groupIntoDays();

    if (!isClosed) {
      emit(
        state.copyWith(
          allServices: updatedServices,
          allServicesPackages: updatedPackages,
          reservations: state.reservations.copyWith(
            data: updatedReservationsList,
          ),
          dailyReservations: newDailyReservations,
        ),
      );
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

    // Update the package in all reservations
    final List<Reservation> updatedReservationsList = state.reservations.data
        .map((Reservation reservation) {
          final List<ServicesPackage> reservationPackages = reservation
              .servicesPackage
              .map(
                (ServicesPackage package) =>
                    package.id == updatedPackage.id ? updatedPackage : package,
              )
              .toList();

          // Return updated reservation if package list changed
          if (reservationPackages != reservation.servicesPackage) {
            return reservation.copyWith(servicesPackage: reservationPackages);
          }
          return reservation;
        })
        .toList();

    // Regroup the reservations by day
    final Map<String, List<Reservation>> newDailyReservations =
        updatedReservationsList.groupIntoDays();

    if (!isClosed) {
      emit(
        state.copyWith(
          allServicesPackages: updatedPackages,
          reservations: state.reservations.copyWith(
            data: updatedReservationsList,
          ),
          dailyReservations: newDailyReservations,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    // Unregister the cubit from GetIt.
    if (GetIt.I.isRegistered<ReservationManagementCubit>()) {
      GetIt.I.unregister<ReservationManagementCubit>();
    }

    await super.close();
  }
}
