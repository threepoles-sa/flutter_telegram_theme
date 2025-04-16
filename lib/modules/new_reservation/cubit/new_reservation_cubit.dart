import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/extensions/user_list.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/client.dart';
import 'package:sharik_app_core/data/models/referenceable_order_item.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/services/app_notification/app_notification.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'new_reservation_state.dart';

class NewReservationCubit extends Cubit<NewReservationState> {
  final ReservationRepository _reservationRepository;
  final ServicesRepository _servicesRepository;
  final UserRepository _userRepository;
  final bool isDemoMode;
  final String? reservationId;

  NewReservationCubit(
    this._reservationRepository,
    this._servicesRepository,
    this._userRepository, {
    required this.isDemoMode,
    this.reservationId,
    Reservation? reservation,
    Client? client,
    List<Service> availableServices = const <Service>[],
    List<ServicesPackage> availableServicesPackages = const <ServicesPackage>[],
    List<User> availableUsers = const <User>[],
  }) : super(
          NewReservationState(
            reservation: reservation,
            moduleStatus:
                isDemoMode ? RequestStatus.ready : RequestStatus.loading,
            selectedTime: reservation?.startTime ?? DateTime.now(),
            selectedSpecialistId: reservation?.specialistId,
            selectedServices: reservation?.services ?? <Service>[],
            selectedServicesPackages:
                reservation?.servicesPackage ?? <ServicesPackage>[],
            client: client,
            isDone: reservation?.startTime.isPast ?? true,
            isClintDataEnabled: client != null,
            availableServices: availableServices,
            availableServicesPackages: availableServicesPackages,
            availableUsers: availableUsers,
          ),
        );

  /// Update services and packages and specialists
  ///
  /// params:
  /// - [currentSpecialistId] the current specialist id. If it's null, then it will get all the specialists,
  /// otherwise, it will set the current specialist id as a selected specialist.
  Future<Either<String, Reservation?>> insertSalonData({
    String? currentSpecialistId,
  }) async {
    if (isDemoMode) {
      return const Right<String, Reservation?>(null);
    }
    final List<Service> services = <Service>[];
    final List<ServicesPackage> servicesPackages = <ServicesPackage>[];
    final List<User> specialists = <User>[];
    Reservation? fetchedReservation;

    // Retrieve all the services, packages and specialists
    await Future.wait(<Future<void>>[
      _servicesRepository.getAllServices(onlyActive: true).then(
            (Either<ApiException, List<Service>> value) => value.fold(
              (ApiException l) => logger.e('Get services error: ${l.message}'),
              (List<Service> r) => services.addAll(r),
            ),
          ),
      _servicesRepository.getAllServicesPackages(onlyActive: true).then(
            (Either<ApiException, List<ServicesPackage>> value) => value.fold(
              (ApiException l) =>
                  logger.e('Get services packages error: ${l.message}'),
              (List<ServicesPackage> r) => servicesPackages.addAll(r),
            ),
          ),

      // Retrieve all the specialists
      if (currentSpecialistId == null)
        _userRepository.getUsers(withoutAdmin: true).then(
              (Either<ApiException, List<User>> value) => value.fold(
                (ApiException l) => logger.e('Get users error: ${l.message}'),
                (List<User> r) => specialists.addAll(r.getActive()),
              ),
            ),
    ]);

    if (reservationId != null) {
      await Future.wait(<Future<void>>[
        _reservationRepository.getReservation(reservationId ?? '').then(
              (Either<ApiException, Reservation> value) => value.fold(
                (ApiException l) =>
                    logger.e('Get reservation error: ${l.message}'),
                (Reservation r) => fetchedReservation = r,
              ),
            ),
      ]);
    }
    logger.i(
      'Reservation: ${reservationId != null && fetchedReservation != null}',
    );

    if (!isClosed) {
      emit(
        reservationId != null && fetchedReservation != null
            ? state.copyWith(
                moduleStatus: RequestStatus.ready,
                availableServices: services,
                availableServicesPackages: servicesPackages,
                availableUsers: specialists,
                reservation: fetchedReservation,
                selectedTime: fetchedReservation?.startTime,
                selectedSpecialistId: fetchedReservation?.specialistId,
                selectedServices: services.getServicesByOrderItems(
                  fetchedReservation?.orderItems ?? <ReferenceableOrderItem>[],
                ),
                selectedServicesPackages:
                    servicesPackages.getServicesPackagesByOrderItems(
                  fetchedReservation?.orderItems ?? <ReferenceableOrderItem>[],
                ),
                client: fetchedReservation?.client,
                isClintDataEnabled: fetchedReservation?.client != null,
                isDone: fetchedReservation?.startTime.isPast,
              )
            : state.copyWith(
                moduleStatus: RequestStatus.ready,
                availableServices: services,
                availableServicesPackages: servicesPackages,
                availableUsers: specialists,
                selectedSpecialistId: currentSpecialistId,
              ),
      );
    }
    return Right<String, Reservation?>(fetchedReservation);
  }

  void updateReservationStatus(bool isDone) => validateForm(
        state.copyWith(
          isDone: isDone,
        ),
      );

  /// Update [state.selectedTime] with the given [time].
  void updateSelectedTime(DateTime time) {
    final DateTime newTime = state.selectedTime.copyWith(
      hour: time.hour,
      minute: time.minute,
    );
    validateForm(
      state.copyWith(
        selectedTime: newTime,
        isDone: newTime.isBefore(DateTime.now()),
      ),
    );
  }

  /// Update [state.selectedTime] with the given [date].
  void updateSelectedDate(DateTime date) => validateForm(
        state.copyWith(
          selectedTime: state.selectedTime.copyWith(
            year: date.year,
            month: date.month,
            day: date.day,
          ),
          isDone: date.isBefore(DateTime.now()),
        ),
      );

  /// Update [state.selectedServices] with the given [services].
  void updateSelectedServices(List<Service> services) => validateForm(
        state.copyWith(
          selectedServices: services,
        ),
      );

  /// Update [state.selectedServicesPackages] with the given [servicesPackages].
  void updateSelectedServicesPackages(List<ServicesPackage> servicesPackages) =>
      validateForm(
        state.copyWith(
          selectedServicesPackages: servicesPackages,
        ),
      );

  /// Update [state.selectedSpecialist] with the given [specialist].
  void onSelectSpecialist(String specialistId) => validateForm(
        state.copyWith(
          selectedSpecialistId: specialistId,
        ),
      );

  /// Update [state.isClintDataEnabled].
  void updateClintAvailability() => validateForm(
        state.copyWith(
          isClintDataEnabled: !state.isClintDataEnabled,
        ),
      );

  /// Update [state.client] with the given [client].
  void updateClient(Client client) {
    logger.i('Client: $client');
    validateForm(
      state.copyWith(
        client: Client(
          name: client.name,
          phoneNumber: client.phoneNumber,
        ),
      ),
    );
  }

  /// Validate the form.
  void validateForm(NewReservationState? customState) {
    bool isValid = true;
    final NewReservationState state = customState ?? this.state;

    if (state.selectedSpecialistId == null) {
      isValid = false;
    }

    if (state.selectedServices.isEmpty &&
        state.selectedServicesPackages.isEmpty) {
      isValid = false;
    }

    if (state.isClintDataEnabled &&
        (state.client == null ||
            (state.client?.name?.isEmpty ?? true) ||
            (state.client?.phoneNumber?.isEmpty ?? true) ||
            (state.client?.phoneNumber?.length ?? 0) < 9)) {
      isValid = false;
    }

    emit(
      state.copyWith(
        requestStatus: isValid ? RequestStatus.ready : RequestStatus.initial,
      ),
    );
  }

  void onTimeChange() {
    emit(
      state.copyWith(
        requestStatus: RequestStatus.initial,
      ),
    );
  }

  /// Create a new reservation.
  /// Return the created reservation if the request is successful.
  /// Return String if the request is failed.
  Future<Either<String, Reservation>> createReservation(
    Reservation reservation,
  ) async {
    Reservation newReservation = reservation.copyWith(
      client: state.isClintDataEnabled ? state.client : null,
      clearClient: !state.isClintDataEnabled,
    );
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    if (isDemoMode) {
      return GetIt.I<AppServices>()
          .appSettingsCache
          .addReservation(newReservation)
          .then((bool value) {
        emit(state.copyWith(requestStatus: RequestStatus.success));
        return Right<String, Reservation>(newReservation);
      });
    } else {
      return _reservationRepository
          .createReservation(
            reservation: newReservation,
            // If clint id is null, then create a new client.
            client: state.isClintDataEnabled && state.client?.id == null
                ? state.client
                : null,
          )
          .then(
            (Either<ApiException, Reservation> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<String, Reservation>(l.message);
              },
              (Reservation r) async {
                await _createLocalNotification(r);
                emit(state.copyWith(requestStatus: RequestStatus.success));

                return Right<String, Reservation>(
                  r.copyWith(
                    services: state.selectedServices,
                    servicesPackage: state.selectedServicesPackages,
                  ),
                );
              },
            ),
          );
    }
  }

  /// Update the reservation.
  /// Return the updated reservation if the request is successful.
  /// Return String if the request is failed.
  Future<Either<String, Reservation>> updateReservation(
    Reservation reservation,
  ) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    return _reservationRepository
        .updateReservation(
          reservation: reservation,
          // If clint id is null, then create a new client.
          newClient: state.isClintDataEnabled && state.client?.id == null
              ? state.client
              : null,
          removedServices:
              state.selectedServices.getDifference(reservation.services),
          removedServicesPackages: state.selectedServicesPackages
              .getDifference(reservation.servicesPackage),
          newServices:
              state.selectedServices.getDifference(reservation.services),
          newServicesPackages: state.selectedServicesPackages
              .getDifference(reservation.servicesPackage),
        )
        .then(
          (Either<ApiException, Reservation> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<String, Reservation>(l.message);
            },
            (Reservation r) async {
              // Check if the reservation is completed & there is a notification close it.
              if (r.status.isCompleted || r.status.isCanceled) {
                await AppNotificationsServices.cancelNotification(
                  r.notificationId,
                );
              } else {
                // It will update or create a new notification for the reservation.
                await _createLocalNotification(r);
              }

              emit(state.copyWith(requestStatus: RequestStatus.success));
              return Right<String, Reservation>(
                r.copyWith(
                  services: state.selectedServices,
                  servicesPackage: state.selectedServicesPackages,
                ),
              );
            },
          ),
        );
  }

  // Create local notification for the reservation.
  // If the reservation is not active and the reservation is not late
  // then create a notification to remind the user to confirm the reservation.
  Future<void> _createLocalNotification(Reservation reservation) async {
    try {
      if (reservation.status.isActive && !reservation.isLate()) {
        await AppNotificationsServices.showNotification(
          id: reservation.notificationId,
          channelKey: NotificationChannels.reservationChannelKey,
          groupKey: NotificationChannels.reservationGroupKey,
          notificationLayout: NotificationLayout.Default,
          schedule: NotificationCalendar(
            timeZone: await AwesomeNotifications().getLocalTimeZoneIdentifier(),
            repeats: false,
            day: reservation.startTime.day,
            month: reservation.startTime.month,
            year: reservation.startTime.year,
            hour: reservation.startTime.hour,
            minute: reservation.startTime.minute,
            second: reservation.startTime.second,
            weekday: reservation.startTime.weekday,
            allowWhileIdle: true,
          ),
          localizations: ReadyNotificationLocalization.confirmReservation,
          payload: <String, String>{
            AppStrings.reservationIdKey: reservation.id,
            AppStrings.routeKey:
                '${DeepLinks.newReservation}/${reservation.id}',
          },
          actionButtons: <NotificationActionButton>[
            NotificationActionButton(
              key: 'later',
              label: LocaleKeys.later.tr(),
              actionType: ActionType.DismissAction,
            ),
            NotificationActionButton(
              key: 'confirm',
              label: LocaleKeys.confirm.tr(),
              actionType: ActionType.Default,
            ),
          ],
        );
      }
    } catch (e, s) {
      logger.e(
        'Error while creating local notification',
        error: e,
        stackTrace: s,
      );
    }
  }
}
