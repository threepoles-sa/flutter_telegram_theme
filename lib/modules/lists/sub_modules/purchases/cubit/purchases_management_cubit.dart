import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/purchase_invoice_list_x.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/purchase_data_filter.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';

part 'purchases_management_state.dart';

class PurchasesManagementCubit extends Cubit<PurchasesManagementState> {
  final PurchasesRepository _purchasesRepository;
  final UserRepository _userRepository;

  PurchasesManagementCubit(
    this._purchasesRepository,
    this._userRepository,
  ) : super(
          const PurchasesManagementState(
            purchases: <Purchase>[],
            dailyPurchases: <String, List<Purchase>>{},
          ),
        );

  Future<void> updatePurchases({
    required BuildContext context,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    // TODO: implement updatePurchases, and remove these lines
    emit(
      state.copyWith(
        purchases: <Purchase>[],
        dailyPurchases: <Purchase>[].groupIntoDays(),
        requestStatus: RequestStatus.success,
        specialists: <User>[
          const User(
            name: 'Ahmed',
            id: '0',
            phoneNumber: '966123456789',
            nationality: 'Egyptian',
            isSupervisor: true,
          ),
          const User(
            id: '1',
            name: 'Mohammed',
            phoneNumber: '966123456789',
            nationality: 'Saudi',
            isSupervisor: false,
          ),
          const User(
            id: '2',
            name: 'Ali',
            phoneNumber: '966123456789',
            nationality: 'Saudi',
            isSupervisor: false,
          ),
          const User(
            id: '3',
            name: 'Khalid',
            nationality: 'Japanese',
            phoneNumber: '966123456789',
            isSupervisor: false,
          ),
          const User(
            id: '4',
            name: 'Abdullah',
            phoneNumber: '966123456789',
            isSupervisor: false,
          ),
          const User(
            id: '5',
            name: 'Nasser',
            phoneNumber: '966123456789',
            isSupervisor: false,
          ),
        ],
      ),
    );
    //
    // await _purchasesRepository.getPurchases().then(
    //       (Either<ApiException, List<Purchase>> value) => value.fold(
    //         (ApiException error) {
    //           emit(state.copyWith(requestStatus: RequestStatus.failure));
    //           context.showErrorSnackBar(message: error.message);
    //         },
    //         (List<Purchase> value) {
    //           purchases.addAll(value);
    //           emit(
    //             state.copyWith(
    //               purchases: purchases,
    //               dailyPurchases: purchases.groupIntoDays(),
    //               requestStatus: RequestStatus.success,
    //             ),
    //           );
    //         },
    //       ),
    //     );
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
