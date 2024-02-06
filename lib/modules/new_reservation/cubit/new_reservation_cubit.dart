import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

part 'new_reservation_state.dart';

class NewReservationCubit extends Cubit<NewReservationState> {
  final ReservationRepository _reservationRepository;
  final ServicesRepository _servicesRepository;

  NewReservationCubit(this._reservationRepository,
      this._servicesRepository, {
        Reservation? reservation,
      }) : super(
    NewReservationState(
      moduleStatus: RequestStatus.loading,
      selectedTime: reservation?.startTime ?? DateTime.now(),
      selectedSpecialistId: reservation?.specialistId,
      selectedServices: reservation?.services ?? <Service>[],
      selectedServicesPackages:
      reservation?.servicesPackage ?? <ServicesPackage>[],
      client: reservation?.clientName != null &&
          reservation?.clientPhoneNumber != null
          ? Client(
        name: reservation?.clientName,
        phoneNumber: reservation?.clientPhoneNumber,
      )
          : null,
      isDone: reservation?.startTime.isPast ?? true,
      isClintDataEnabled: reservation?.clientName != null &&
          reservation?.clientPhoneNumber != null,
    ),
  );

  // Update services and packages and specialists
  Future<void> insertSalonData() async {
    final List<Service> services = <Service>[
      Service(
        serviceTypeId: 'serviceTypeId',
        id: '1',
        nameEn: 'service',
        nameAr: 'خدمة',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId1',
        id: '2',
        nameEn: 'service1',
        nameAr: 'خدمة1',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId2',
        id: '3',
        nameEn: 'service2',
        nameAr: 'خدمة2',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId3',
        id: '4',
        nameEn: 'service3',
        nameAr: 'خدمة3',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId4',
        id: '5',
        nameEn: 'service4',
        nameAr: 'خدمة4',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId5',
        id: '6',
        nameEn: 'service5',
        nameAr: 'خدمة5',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId6',
        id: '7',
        nameEn: 'service6',
        nameAr: 'خدمة6',
        price: 10,
        orderCount: 1,
      ),
    ];
    final List<ServicesPackage> servicesPackages = <ServicesPackage>[
      ServicesPackage(
        id: '1',
        nameEn: 'Package1',
        nameAr: 'باقة1',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId1',
            id: '1',
            nameEn: 'service1',
            nameAr: 'خدمة1',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId2',
            id
            : '2',
            nameEn: 'service2',
            nameAr: 'خدمة2',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId3',
            id: '3',
            nameEn: 'service3',
            nameAr: 'خدمة3',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: '2',
        nameEn: 'Package2',
        nameAr: 'باقة2',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId4',
            id: '4',
            nameEn: 'service4',
            nameAr: 'خدمة4',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId5',
            id: '5',
            nameEn: 'service5',
            nameAr: 'خدمة5',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId6',
            id: '6',
            nameEn: 'service6',
            nameAr: 'خدمة6',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: '3',
        nameEn: 'Package3',
        nameAr: 'باقة3',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId1',
            id: '1',
            nameEn: 'service1',
            nameAr: 'خدمة1',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId2',
            id: '2',
            nameEn: 'service2',
            nameAr: 'خدمة2',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId3',
            id: '3',
            nameEn: 'service3',
            nameAr: 'خدمة3',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: '4',
        nameEn: 'Package4',
        nameAr: 'باقة4',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId4',
            id: '4',
            nameEn: 'service4',
            nameAr: 'خدمة4',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId5',
            id: '5',
            nameEn: 'service5',
            nameAr: 'خدمة5',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId6',
            id: '6',
            nameEn: 'service6',
            nameAr: 'خدمة6',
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

    emit(
      state.copyWith(
        moduleStatus: RequestStatus.ready,
        availableServices: services,
        availableServicesPackages: servicesPackages,
        availableUsers: specialists,
      ),
    );
  }

  void updateReservationStatus(bool isDone) =>
      validateForm(
        state.copyWith(
          isDone: isDone,
        ),
      );

  /// Update [state.selectedTime] with the given [time].
  void updateSelectedTime(DateTime time) =>
      validateForm(
        state.copyWith(
          selectedTime: time,
          isDone: time.isBefore(DateTime.now()),
        ),
      );

  /// Update [state.selectedServices] with the given [services].
  void updateSelectedServices(List<Service> services) =>
      validateForm(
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
  void onSelectSpecialist(String specialistId) =>
      validateForm(
        state.copyWith(
          selectedSpecialistId: specialistId,
        ),
      );

  /// Update [state.isClintDataEnabled].
  void updateClintAvailability() =>
      validateForm(
        state.copyWith(
          isClintDataEnabled: !state.isClintDataEnabled,
        ),
      );

  /// Update [state.client] with the given [client].
  void updateClient(Client client) =>
      validateForm(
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
    await _reservationRepository.bookReservation(reservation).then(
          (Either<ApiException, int> value) => value.fold(
            (ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              context.showErrorSnackBar(message: l.message);
            },
            (int r) {
              emit(state.copyWith(requestStatus: RequestStatus.success));
              context.showSuccessSnackBar(
                message: reservation.active
                    ? LocaleKeys.reservation_added.tr()
                    : LocaleKeys.reservation_confirmed.tr(),
              );
              context.appRouter.popUntilRoot();
            },
          ),
        );
  }
}
