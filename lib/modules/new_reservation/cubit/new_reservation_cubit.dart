import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/user_list.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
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

part 'new_reservation_state.dart';

class NewReservationCubit extends Cubit<NewReservationState> {
  final ReservationRepository _reservationRepository;
  final ServicesRepository _servicesRepository;
  final UserRepository _userRepository;

  NewReservationCubit(
    this._reservationRepository,
    this._servicesRepository,
    this._userRepository, {
    required List<Service> selectedServices,
    required List<ServicesPackage> selectedServicesPackages,
    Reservation? reservation,
    Client? client,
  }) : super(
          NewReservationState(
            moduleStatus: RequestStatus.loading,
            selectedTime: reservation?.startTime ?? DateTime.now(),
            selectedSpecialistId: reservation?.specialistId,
            selectedServices: selectedServices,
            selectedServicesPackages: selectedServicesPackages,
            client: client,
            isDone: reservation?.startTime.isPast ?? true,
            isClintDataEnabled: reservation?.id != null,
          ),
        );

  // Update services and packages and specialists
  Future<void> insertSalonData() async {
    final List<Service> services = <Service>[
      Service(
        id: '1',
        name: 'خدمة',
        price: 10,
        orderCount: 1,
      ),
      Service(
        id: '2',
        name: 'خدمة1',
        price: 10,
        orderCount: 1,
      ),
      Service(
        id: '3',
        name: 'خدمة2',
        price: 10,
        orderCount: 1,
      ),
      Service(
        id: '4',
        name: 'خدمة3',
        price: 10,
        orderCount: 1,
      ),
      Service(
        id: '5',
        name: 'خدمة4',
        price: 10,
        orderCount: 1,
      ),
      Service(
        id: '6',
        name: 'خدمة5',
        price: 10,
        orderCount: 1,
      ),
      Service(
        id: '7',
        name: 'خدمة6',
        price: 10,
        orderCount: 1,
      ),
    ];
    final List<ServicesPackage> servicesPackages = <ServicesPackage>[
      ServicesPackage(
        id: '1',
        name: 'باقة1',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            id: '1',
            name: 'خدمة1',
            price: 10,
            orderCount: 1,
          ),
          Service(
            id: '2',
            name: 'خدمة2',
            price: 10,
            orderCount: 1,
          ),
          Service(
            id: '3',
            name: 'خدمة3',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: '2',
        name: 'باقة2',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            id: '4',
            name: 'خدمة4',
            price: 10,
            orderCount: 1,
          ),
          Service(
            id: '5',
            name: 'خدمة5',
            price: 10,
            orderCount: 1,
          ),
          Service(
            id: '6',
            name: 'خدمة6',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: '3',
        name: 'باقة3',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            id: '1',
            name: 'خدمة1',
            price: 10,
            orderCount: 1,
          ),
          Service(
            id: '2',
            name: 'خدمة2',
            price: 10,
            orderCount: 1,
          ),
          Service(
            id: '3',
            name: 'خدمة3',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: '4',
        name: 'باقة4',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            id: '4',
            name: 'خدمة4',
            price: 10,
            orderCount: 1,
          ),
          Service(
            id: '5',
            name: 'خدمة5',
            price: 10,
            orderCount: 1,
          ),
          Service(
            id: '6',
            name: 'خدمة6',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
    ];
    final List<User> specialists = <User>[
      // Random users
      const User(
        id: '1',
        name: 'User1',
        phoneNumber: '1234567890',
        nationality: 'SA',
      ),
      const User(
        id: '2',
        name: 'User2',
        phoneNumber: '1234567890',
        nationality: 'EG',
      ),
      const User(
        id: '3',
        name: 'User3',
        phoneNumber: '123456789',
        nationality: 'EG',
      ),
      const User(
        id: '4',
        name: 'User4',
        phoneNumber: '1234567890',
      ),
      const User(
        id: '5',
        name: 'User5',
        phoneNumber: '1234567890',
      ),
      const User(
        id: '6',
        name: 'User6',
        phoneNumber: '1234567890',
      ),
    ];

    // Retrieve all the services, packages and specialists
    await Future.wait(<Future<void>>[
      _servicesRepository.getAllServices().then(
            (Either<ApiException, List<Service>> value) => value.fold(
              (ApiException l) => null,
              (List<Service> r) => services.addAll(r),
            ),
          ),
      _servicesRepository.getAllServicesPackages().then(
            (Either<ApiException, List<ServicesPackage>> value) => value.fold(
              (ApiException l) => null,
              (List<ServicesPackage> r) => servicesPackages.addAll(r),
            ),
          ),

      // Retrieve all the specialists
      _userRepository.getUsers().then(
            (Either<ApiException, List<User>> value) => value.fold(
              (ApiException l) => null,
              (List<User> r) => specialists.addAll(r.getActive()),
            ),
          ),
    ]);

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
  void updateClient(Client client) => validateForm(
        state.copyWith(
          client: client,
        ),
      );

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

  Future<void> confirmReservation(
    BuildContext context,
    Reservation reservation,
  ) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    await _reservationRepository
        .createReservation(
          reservation: reservation,
        )
        .then(
          (Either<ApiException, String> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              context.showErrorSnackBar(message: l.message);
            },
            (String r) {
              emit(state.copyWith(requestStatus: RequestStatus.success));
              context.showSuccessSnackBar(
                message: reservation.status.isActive
                    ? LocaleKeys.reservation_added.tr()
                    : LocaleKeys.reservation_confirmed.tr(),
              );
              context.appRouter.popUntilRoot();
            },
          ),
        );
  }
}
