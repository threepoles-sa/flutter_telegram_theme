import 'package:dio/dio.dart';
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
  ) : super(const NewReservationState(moduleStatus: RequestStatus.loading));

  // Update services and packages and specialists
  Future<void> insertSalonData() async {
    final List<Service> services = [
      Service(
        serviceTypeId: 'serviceTypeId',
        id: 'id',
        nameEn: 'Hair cut',
        nameAr: 'قص شعر',
        price: 20,
        orderCount: 600,
      ),
      Service(
        serviceTypeId: 'serviceTypeId',
        id: 'id',
        nameEn: 'Hair cut',
        nameAr: 'قص شعر',
        price: 20,
        orderCount: 600,
      ),
      Service(
        serviceTypeId: 'serviceTypeId',
        id: 'id',
        nameEn: 'Hair cut',
        nameAr: 'قص شعر',
        price: 20,
        orderCount: 600,
      ),
    ];
    final List<ServicesPackage> servicesPackages = [
      ServicesPackage(
        id: 'id',
        nameEn: 'Pack',
        nameAr: 'باقة',
        price: 20,
        orderCount: 30,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId',
            id: 'id',
            nameEn: 'Hair cut',
            nameAr: 'قص شعر',
            price: 20,
            orderCount: 600,
          ),
        ],
      ),
      ServicesPackage(
        id: 'id',
        nameEn: 'Pack',
        nameAr: 'باقة',
        price: 20,
        orderCount: 30,
        services: <Service>[
          Service(
            serviceTypeId: 'serviceTypeId',
            id: 'id',
            nameEn: 'Hair cut',
            nameAr: 'قص شعر',
            price: 20,
            orderCount: 600,
          ),
        ],
      ),
    ];
    final List<Specialist> specialists = [
      Specialist(
          name: 'name',
          id: 'id',
          nationality: 'nationality',
          avgWaitTime: 22,
          phoneNumber: 'phoneNumber',
          active: true,
          salonId: 'salonId',),
      Specialist(
          name: 'name',
          id: 'id',
          nationality: 'nationality',
          avgWaitTime: 22,
          phoneNumber: 'phoneNumber',
          active: true,
          salonId: 'salonId',),
      Specialist(
          name: 'name',
          id: 'id',
          nationality: 'nationality',
          avgWaitTime: 22,
          phoneNumber: 'phoneNumber',
          active: false,
          salonId: 'salonId',),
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


  void changeReservationStatus(bool isDone) {
  emit(
    state.copyWith(
      isDone: isDone,
    ),
  );
}
}


