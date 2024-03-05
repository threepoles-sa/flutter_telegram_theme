import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/reservation_list_x.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';

part 'reservation_management_state.dart';

class ReservationManagementCubit extends Cubit<ReservationManagementState> {
  final ReservationRepository _reservationRepository;
  final UserRepository _userRepository;

  ReservationManagementCubit(
    this._reservationRepository,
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
    await Future<void>.delayed(const Duration(seconds: 2));

    // final List<Reservation> list = <Reservation>[
    //   Reservation(
    //     id: '1',
    //     reservationId: '1',
    //     specialistId: '1',
    //     closingCause: 'closingCause',
    //     totalPriceCredit: 10,
    //     totalPriceCash: 10,
    //     totalPrice: 01,
    //     actualPrice: 01,
    //     discount: 1,
    //     totalTax: 1,
    //     tax: 1,
    //     startTime: DateTime(
    //       2020,
    //       10,
    //       10,
    //       10,
    //       10,
    //     ),
    //     finishTime: DateTime.now(),
    //     date: DateTime.now(),
    //     active: true,
    //     isAccepted: false,
    //     isDeleted: false,
    //     servicesIds: <Service>[
    //       Service(
    //         id: '1',
    //         nameAr: 'خدمة',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '2',
    //         nameAr: 'خدمة1',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '3',
    //         nameAr: 'خدمة2',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '4',
    //         nameAr: 'خدمة3',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '5',
    //         nameAr: 'خدمة4',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '6',
    //         nameAr: 'خدمة5',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '7',
    //         nameAr: 'خدمة6',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //     ],
    //     servicesPackageIds: <ServicesPackage>[
    //       ServicesPackage(
    //         id: '1',
    //         nameAr: 'باقة1',
    //         price: 25,
    //         orderCount: 1,
    //         services: <Service>[
    //           Service(
    //             id: '1',
    //             nameAr: 'خدمة1',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //           Service(
    //             id: '2',
    //             nameAr: 'خدمة2',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //           Service(
    //             id: '3',
    //             nameAr: 'خدمة3',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //         ],
    //       ),
    //       ServicesPackage(
    //         id: '2',
    //         nameAr: 'باقة2',
    //         price: 25,
    //         orderCount: 1,
    //         services: <Service>[
    //           Service(
    //             id: '4',
    //             nameAr: 'خدمة4',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //           Service(
    //             id: '5',
    //             nameAr: 'خدمة5',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //           Service(
    //             id: '6',
    //             nameAr: 'خدمة6',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //         ],
    //       ),
    //       ServicesPackage(
    //         id: '3',
    //         nameAr: 'باقة3',
    //         price: 25,
    //         orderCount: 1,
    //         services: <Service>[
    //           Service(
    //             id: '1',
    //             nameAr: 'خدمة1',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //           Service(
    //             id: '2',
    //             nameAr: 'خدمة2',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //           Service(
    //             id: '3',
    //             nameAr: 'خدمة3',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //         ],
    //       ),
    //       ServicesPackage(
    //         id: '4',
    //         nameAr: 'باقة4',
    //         price: 25,
    //         orderCount: 1,
    //         services: <Service>[
    //           Service(
    //             id: '4',
    //             nameAr: 'خدمة4',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //           Service(
    //             id: '5',
    //             nameAr: 'خدمة5',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //           Service(
    //             id: '6',
    //             nameAr: 'خدمة6',
    //             price: 10,
    //             orderCount: 1,
    //           ),
    //         ],
    //       ),
    //     ],
    //     timeCreated: DateTime.now(),
    //     paymentMethod: 'cash_and_credit',
    //     createdBy: '1',
    //   ),
    //   Reservation(
    //     timeCreated: DateTime.now(),
    //     paymentMethod: 'cash',
    //     createdBy: '1',
    //     servicesPackageIds: const <ServicesPackage>[],
    //     id: '2',
    //     reservationId: '2',
    //     specialistId: '2',
    //     closingCause: 'closingCause',
    //     totalPriceCredit: 10,
    //     totalPriceCash: 10,
    //     totalPrice: 01,
    //     actualPrice: 01,
    //     discount: 1,
    //     totalTax: 1,
    //     tax: 1,
    //     startTime: DateTime(
    //       2020,
    //       10,
    //       10,
    //       10,
    //       10,
    //     ),
    //     finishTime: DateTime.now(),
    //     date: DateTime.now(),
    //     active: true,
    //     isAccepted: false,
    //     isDeleted: false,
    //     servicesIds: <Service>[
    //       Service(
    //         id: '1',
    //         nameAr: 'خدمة',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '2',
    //         nameAr: 'خدمة1',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '3',
    //         nameAr: 'خدمة2',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '4',
    //         nameAr: 'خدمة3',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '5',
    //         nameAr: 'خدمة4',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '6',
    //         nameAr: 'خدمة5',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //     ],
    //   ),
    //   Reservation(
    //     timeCreated: DateTime.now(),
    //     paymentMethod: 'credit',
    //     createdBy: '1',
    //     servicesPackageIds: const <ServicesPackage>[],
    //     id: '3',
    //     reservationId: '3',
    //     specialistId: '3',
    //     closingCause: 'closingCause',
    //     totalPriceCredit: 10,
    //     totalPriceCash: 10,
    //     totalPrice: 01,
    //     actualPrice: 01,
    //     discount: 1,
    //     totalTax: 1,
    //     tax: 1,
    //     startTime: DateTime(
    //       2020,
    //       10,
    //       10,
    //       10,
    //       10,
    //     ),
    //     finishTime: DateTime.now(),
    //     date: DateTime.now(),
    //     active: true,
    //     isAccepted: false,
    //     isDeleted: false,
    //     servicesIds: <Service>[
    //       Service(
    //         id: '1',
    //         nameAr: 'خدمة',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '2',
    //         nameAr: 'خدمة1',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '3',
    //         nameAr: 'خدمة2',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '4',
    //         nameAr: 'خدمة3',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '5',
    //         nameAr: 'خدمة4',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //     ],
    //   ),
    //   Reservation(
    //     timeCreated: DateTime.now(),
    //     paymentMethod: 'cash',
    //     createdBy: '1',
    //     servicesPackageIds: const <ServicesPackage>[],
    //     id: '4',
    //     reservationId: '4',
    //     specialistId: '4',
    //     closingCause: 'closingCause',
    //     totalPriceCredit: 10,
    //     totalPriceCash: 10,
    //     totalPrice: 01,
    //     actualPrice: 01,
    //     discount: 0,
    //     totalTax: 1,
    //     tax: 1,
    //     startTime: DateTime(
    //       2020,
    //       10,
    //       10,
    //       10,
    //       10,
    //     ),
    //     finishTime: DateTime.now(),
    //     date: DateTime.now(),
    //     active: true,
    //     isAccepted: false,
    //     isDeleted: false,
    //     servicesIds: <Service>[
    //       Service(
    //         id: '1',
    //         nameAr: 'خدمة',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '2',
    //         nameAr: 'خدمة1',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '3',
    //         nameAr: 'خدمة2',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //     ],
    //   ),
    //   Reservation(
    //     timeCreated: DateTime.now(),
    //     paymentMethod: 'credit',
    //     createdBy: '1',
    //     servicesPackageIds: const <ServicesPackage>[],
    //     id: '5',
    //     reservationId: '5',
    //     specialistId: '5',
    //     closingCause: 'closingCause',
    //     totalPriceCredit: 10,
    //     totalPriceCash: 10,
    //     totalPrice: 01,
    //     actualPrice: 01,
    //     discount: 0,
    //     totalTax: 1,
    //     tax: 1,
    //     startTime: DateTime(
    //       2023,
    //       10,
    //       10,
    //       10,
    //       10,
    //     ),
    //     finishTime: DateTime.now(),
    //     date: DateTime.now(),
    //     active: true,
    //     isAccepted: false,
    //     isDeleted: false,
    //     servicesIds: <Service>[
    //       Service(
    //         id: '1',
    //         nameAr: 'خدمة',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //       Service(
    //         id: '2',
    //         nameAr: 'خدمة1',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //     ],
    //   ),
    //   Reservation(
    //     timeCreated: DateTime.now(),
    //     paymentMethod: 'cash_and_credit',
    //     createdBy: '1',
    //     servicesPackageIds: const <ServicesPackage>[],
    //     id: '6',
    //     reservationId: '6',
    //     specialistId: '6',
    //     closingCause: 'closingCause',
    //     totalPriceCredit: 10,
    //     totalPriceCash: 10,
    //     totalPrice: 01,
    //     actualPrice: 01,
    //     discount: 0,
    //     totalTax: 1,
    //     tax: 1,
    //     startTime: DateTime(
    //       2024,
    //       10,
    //       10,
    //       10,
    //       10,
    //     ),
    //     finishTime: DateTime.now(),
    //     date: DateTime.now(),
    //     active: true,
    //     isAccepted: true,
    //     isDeleted: false,
    //     servicesIds: <Service>[
    //       Service(
    //         id: '1',
    //         nameAr: 'خدمة',
    //         price: 10,
    //         orderCount: 1,
    //       ),
    //     ],
    //   ),
    // ];
    // final List<Reservation> list = <Reservation>[];
    emit(
      state.copyWith(
        reservations: [],
        dailyReservations: <Reservation>[].groupIntoDays(),
        requestStatus: RequestStatus.success,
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
}
