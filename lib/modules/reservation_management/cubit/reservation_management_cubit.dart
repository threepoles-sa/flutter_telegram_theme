import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/extensions/appointment_list_x.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';

part 'reservation_management_state.dart';

class ReservationManagementCubit extends Cubit<ReservationManagementState> {
  final ReservationRepository _reservationRepository;

  ReservationManagementCubit(this._reservationRepository)
      : super(
          ReservationManagementState(
            reservations: <Reservation>[
              Reservation(
                id: BigInt.from(1),
                salonId: BigInt.from(1),
                reservationId: BigInt.from(1),
                specialistId: BigInt.from(1),
                salonImage: 'salonImage',
                salonName: 'salonName',
                salonPos: PlaceGeometry(
                  longitude: 24.0,
                  latitude: 24.0,
                  geohash: 's',
                ),
                closingCause: 'closingCause',
                totalPriceCredit: 10,
                totalPriceCash: 10,
                totalPrice: 01,
                actualPrice: 01,
                discount: 1,
                totalTax: 1,
                tax: 1,
                startTime: DateTime(
                  2020,
                  10,
                  10,
                  10,
                  10,
                ),
                finishTime: DateTime.now(),
                date: DateTime.now(),
                active: true,
                isAccepted: false,
                isDeleted: false,
                services: <Service>[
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
                ],
                servicesPackage: <ServicesPackage>[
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
                ],
                timeCreated: DateTime.now(),
                paymentMethod: 'cash',
                createdBy: BigInt.from(1),
              ),
            ],
          ),
        );

  void updateReservationGroup() => emit(
        state.copyWith(
          dailyReservations: state.reservations.groupIntoDays(),
        ),
      );
}
