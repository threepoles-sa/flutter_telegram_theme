import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/extensions/user_list.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/services/app_notification/app_notification.dart';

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

  // Update services and packages and specialists
  Future<void> insertSalonData() async {
    if (isDemoMode) {
      return;
    }
    final List<Service> services = <Service>[];
    final List<ServicesPackage> servicesPackages = <ServicesPackage>[];
    final List<User> specialists = <User>[];

    // Retrieve all the services, packages and specialists
    await Future.wait(<Future<void>>[
      _servicesRepository.getAllServices().then(
            (Either<ApiException, List<Service>> value) => value.fold(
              (ApiException l) => logger.e('Get services error: ${l.message}'),
              (List<Service> r) => services.addAll(r),
            ),
          ),
      _servicesRepository.getAllServicesPackages().then(
            (Either<ApiException, List<ServicesPackage>> value) => value.fold(
              (ApiException l) =>
                  logger.e('Get services packages error: ${l.message}'),
              (List<ServicesPackage> r) => servicesPackages.addAll(r),
            ),
          ),

      // Retrieve all the specialists
      _userRepository.getUsers(withoutAdmin: true).then(
            (Either<ApiException, List<User>> value) => value.fold(
              (ApiException l) => logger.e('Get users error: ${l.message}'),
              (List<User> r) => specialists.addAll(r.getActive()),
            ),
          ),
    ]);

    if (reservationId != null) {
      await _reservationRepository.getReservation(reservationId ?? '').then(
            (Either<ApiException, Reservation> value) => value.fold(
              (ApiException l) =>
                  logger.e('Get reservation error: ${l.message}'),
              (Reservation r) {
                logger.i('Reservation: $r');
                emit(
                  state.copyWith(
                    reservation: r,
                    selectedTime: r.startTime,
                    selectedSpecialistId: r.specialistId,
                    selectedServices:
                        services.getServicesByOrderItems(r.orderItems),
                    selectedServicesPackages: servicesPackages
                        .getServicesPackagesByOrderItems(r.orderItems),
                    client: r.client,
                    isClintDataEnabled: r.client != null,
                    isDone: r.startTime.isPast,
                  ),
                );
              },
            ),
          );
    }

    emit(
      state.copyWith(
        moduleStatus: RequestStatus.ready,
        availableServices: services,
        availableServicesPackages: servicesPackages,
        availableUsers: specialists,
      ),
    );
  }

  void updateReservationStatus(bool isDone) => validateForm(
        state.copyWith(
          isDone: isDone,
        ),
      );

  /// Update [state.selectedTime] with the given [time].
  void updateSelectedTime(DateTime time) => validateForm(
        state.copyWith(
          selectedTime: time,
          isDone: time.isBefore(DateTime.now()),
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

  Future<Reservation?> createReservation(
    BuildContext context,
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
        context.showSuccessSnackBar(
          message: newReservation.status.isActive
              ? LocaleKeys.reservation_added.tr()
              : LocaleKeys.reservation_confirmed.tr(),
        );
        emit(state.copyWith(requestStatus: RequestStatus.success));
        return newReservation;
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
                context.showErrorSnackBar(message: l.message);
                return null;
              },
              (Reservation r) async {
                // Create local notification for the reservation.
                // If the reservation is not active, then create a notification to remind the user to confirm the reservation.
                if (!r.status.isActive && r.isLate()) {
                  await AppNotificationsServices.showNotification(
                    id: r.notificationId,
                    channelKey: NotificationChannels.reservationChannelKey,
                    groupKey: NotificationChannels.reservationGroupKey,
                    notificationLayout: NotificationLayout.Default,
                    schedule: NotificationCalendar(
                      timeZone: await AwesomeNotifications()
                          .getLocalTimeZoneIdentifier(),
                      repeats: false,
                      day: reservation.startTime.day,
                      month: reservation.startTime.month,
                      year: reservation.startTime.year,
                      hour: reservation.startTime.hour,
                      minute: reservation.startTime.minute + 10,
                      second: reservation.startTime.second,
                      weekday: reservation.startTime.weekday,
                    ),
                    localizations:
                        ReadyNotificationLocalization.confirmReservation,
                    payload: <String, String>{
                      AppStrings.reservationIdKey: r.id,
                      AppStrings.routeKey:
                          '${DeepLinks.newReservation}/${r.id}',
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

                emit(state.copyWith(requestStatus: RequestStatus.success));
                context.showSuccessSnackBar(
                  message: LocaleKeys.reservation_added.tr(),
                );
                return r;
              },
            ),
          );
      //     .then((Reservation? value) async {
      //   // If the reservation is created successfully & the status is completed, then send confirm request to the server.
      //   if (newReservation.status.isCompleted) {
      //     await _reservationRepository.confirmReservation(value!.id).then(
      //           (Either<ApiException, void> value) => value.fold(
      //             (ApiException l) {
      //               context.showErrorSnackBar(message: l.message);
      //             },
      //             (void r) {
      //               context.showSuccessSnackBar(
      //                 message: LocaleKeys.reservation_confirmed.tr(),
      //               );
      //             },
      //           ),
      //         );
      //   }
      //   return value;
      // });
    }
  }

  Future<Reservation?> updateReservation(
    BuildContext context,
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
          (Either<ApiException, void> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              context.showErrorSnackBar(message: l.message);
              return null;
            },
            (void r) async {
              // Check if the reservation is completed & there is a notification close it.
              if (reservation.status.isCompleted ||
                  reservation.status.isCanceled) {
                await AppNotificationsServices.cancelNotification(
                  reservation.notificationId,
                );
              }

              emit(state.copyWith(requestStatus: RequestStatus.success));
              if (reservation.status.isCompleted) {
                if (!context.mounted) {
                  return null;
                }
                context.showSuccessSnackBar(
                  message: LocaleKeys.reservation_confirmed.tr(),
                );
              } else {
                context.showSuccessSnackBar(
                  message: LocaleKeys.updated.tr(),
                );
              }
              return reservation;
            },
          ),
        );
  }
}
