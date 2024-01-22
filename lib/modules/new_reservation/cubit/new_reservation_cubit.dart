import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/client.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';

part 'new_reservation_state.dart';

class NewReservationCubit extends Cubit<NewReservationState> {
  final ReservationRepository _reservationRepository;
  final ServicesRepository _servicesRepository;

  NewReservationCubit(
    this._reservationRepository,
    this._servicesRepository,
  ) : super(
          NewReservationState(
            moduleStatus: RequestStatus.loading,
            selectedTime: DateTime.now(),
          ),
        );

  // Update services and packages and specialists
  Future<void> insertSalonData() async {
    final List<Service> services = <Service>[
      Service(
        serviceTypeId: 'serviceTypeId',
        id: BigInt.from(1),
        nameEn: 'service',
        nameAr: 'خدمة',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId1',
        id: BigInt.from(2),
        nameEn: 'service1',
        nameAr: 'خدمة1',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId2',
        id: BigInt.from(3),
        nameEn: 'service2',
        nameAr: 'خدمة2',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId3',
        id: BigInt.from(4),
        nameEn: 'service3',
        nameAr: 'خدمة3',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId4',
        id: BigInt.from(5),
        nameEn: 'service4',
        nameAr: 'خدمة4',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId5',
        id: BigInt.from(6),
        nameEn: 'service5',
        nameAr: 'خدمة5',
        price: 10,
        orderCount: 1,
      ),
      Service(
        serviceTypeId: 'serviceTypeId6',
        id: BigInt.from(7),
        nameEn: 'service6',
        nameAr: 'خدمة6',
        price: 10,
        orderCount: 1,
      ),
    ];
    final List<ServicesPackage> servicesPackages = <ServicesPackage>[
      ServicesPackage(
        id: BigInt.from(1),
        nameEn: 'Package1',
        nameAr: 'باقة1',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId1',
            id: BigInt.from(1),
            nameEn: 'service1',
            nameAr: 'خدمة1',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId2',
            id: BigInt.from(2),
            nameEn: 'service2',
            nameAr: 'خدمة2',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId3',
            id: BigInt.from(3),
            nameEn: 'service3',
            nameAr: 'خدمة3',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: BigInt.from(2),
        nameEn: 'Package2',
        nameAr: 'باقة2',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId4',
            id: BigInt.from(4),
            nameEn: 'service4',
            nameAr: 'خدمة4',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId5',
            id: BigInt.from(5),
            nameEn: 'service5',
            nameAr: 'خدمة5',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId6',
            id: BigInt.from(6),
            nameEn: 'service6',
            nameAr: 'خدمة6',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: BigInt.from(3),
        nameEn: 'Package3',
        nameAr: 'باقة3',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId1',
            id: BigInt.from(1),
            nameEn: 'service1',
            nameAr: 'خدمة1',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId2',
            id: BigInt.from(2),
            nameEn: 'service2',
            nameAr: 'خدمة2',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId3',
            id: BigInt.from(3),
            nameEn: 'service3',
            nameAr: 'خدمة3',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
      ServicesPackage(
        id: BigInt.from(4),
        nameEn: 'Package4',
        nameAr: 'باقة4',
        price: 25,
        orderCount: 1,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId4',
            id: BigInt.from(4),
            nameEn: 'service4',
            nameAr: 'خدمة4',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId5',
            id: BigInt.from(5),
            nameEn: 'service5',
            nameAr: 'خدمة5',
            price: 10,
            orderCount: 1,
          ),
          Service(
            serviceTypeId: 'serviceTypeId6',
            id: BigInt.from(6),
            nameEn: 'service6',
            nameAr: 'خدمة6',
            price: 10,
            orderCount: 1,
          ),
        ],
      ),
    ];
    final List<Specialist> specialists = <Specialist>[
      Specialist(
        name: 'name1',
        id: 'id',
        nationality: 'SA',
        avgWaitTime: 22,
        phoneNumber: 'phoneNumber',
        active: true,
        salonId: 'salonId',
      ),
      Specialist(
        name: 'name2',
        id: 'id',
        nationality: 'SA',
        avgWaitTime: 22,
        phoneNumber: 'phoneNumber',
        active: true,
        salonId: 'salonId',
      ),
      Specialist(
        name: 'name3',
        id: 'id',
        nationality: 'EG',
        avgWaitTime: 22,
        phoneNumber: 'SA',
        active: false,
        salonId: 'salonId',
      ),
      Specialist(
        name: 'name7',
        id: 'id',
        nationality: 'EG',
        avgWaitTime: 22,
        phoneNumber: 'SA',
        active: false,
        salonId: 'salonId',
      ),
      Specialist(
        name: 'name4',
        id: 'id',
        nationality: 'EG',
        avgWaitTime: 22,
        phoneNumber: 'SA',
        active: true,
        salonId: 'salonId',
      ),
      Specialist(
        name: 'name5',
        id: 'id',
        nationality: 'EG',
        avgWaitTime: 22,
        phoneNumber: 'SA',
        active: false,
        salonId: 'salonId',
      ),
      Specialist(
        name: 'name6',
        id: 'id',
        nationality: 'EG',
        avgWaitTime: 22,
        phoneNumber: 'SA',
        active: true,
        salonId: 'salonId',
      ),
    ];

    emit(
      state.copyWith(
        moduleStatus: RequestStatus.ready,
        availableServices: services,
        availableServicesPackages: servicesPackages,
        availableSpecialists: specialists,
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
  void onSelectSpecialist(Specialist specialist) => validateForm(
        state.copyWith(
          selectedSpecialist: specialist,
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

    if (state.selectedSpecialist == null) {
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
}
