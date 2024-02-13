import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/purchase_invoice_list_x.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase.dart';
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
    final List<Purchase> purchases = <Purchase>[
      Purchase(
        salonId: '0',
        creatorId: '0',
        isCreatorSpecialist: false,
        isForSpecialist: true,
        forWhoId: '0',
        products: <Product>[
          const Product(
            arName: 'منتج',
            enName: 'product',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
        ],
        totalPriceCredit: 50,
        totalPriceCash: 50,
        totalPrice: 100,
        actualPrice: 100,
        discount: 0,
        totalTax: 1,
        tax: 15,
        paymentMethod: 'cash',
        localInvoiceId: '0',
        createdAt: DateTime.now(),
        boughtAt: DateTime.now(),
        isCanceled: false,
      ),
      Purchase(
        salonId: '1',
        creatorId: '1',
        isCreatorSpecialist: false,
        isForSpecialist: true,
        forWhoId: '1',
        products: <Product>[
          const Product(
            arName: 'منتج',
            enName: 'product',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
        ],
        totalPriceCredit: 50,
        totalPriceCash: 50,
        totalPrice: 100,
        actualPrice: 100,
        discount: 0,
        totalTax: 1,
        tax: 15,
        paymentMethod: 'cash',
        localInvoiceId: '0',
        createdAt: DateTime.now(),
        boughtAt: DateTime.now(),
        isCanceled: true,
      ),
      Purchase(
        salonId: '2',
        creatorId: '2',
        isCreatorSpecialist: false,
        isForSpecialist: true,
        forWhoId: '2',
        products: <Product>[
          const Product(
            arName: 'كريم',
            enName: 'cream',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
          const Product(
            arName: '1منتج',
            enName: 'product2',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
        ],
        totalPriceCredit: 50,
        totalPriceCash: 50,
        totalPrice: 100,
        actualPrice: 100,
        discount: 0,
        totalTax: 1,
        tax: 15,
        paymentMethod: 'cash',
        localInvoiceId: '0',
        createdAt: DateTime.parse('2022-01-01'),
        boughtAt: DateTime.parse('2022-01-01'),
        isCanceled: false,
      ),
      Purchase(
        salonId: '2',
        creatorId: '2',
        isCreatorSpecialist: false,
        isForSpecialist: true,
        forWhoId: '2',
        products: <Product>[
          const Product(
            arName: 'كريم',
            enName: 'cream',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
          const Product(
            arName: '1منتج',
            enName: 'product2',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
        ],
        totalPriceCredit: 50,
        totalPriceCash: 50,
        totalPrice: 100,
        actualPrice: 100,
        discount: 0,
        totalTax: 1,
        tax: 15,
        paymentMethod: 'cash',
        localInvoiceId: '0',
        createdAt: DateTime.parse('2022-01-01'),
        boughtAt: DateTime.parse('2022-01-01'),
        isCanceled: false,
      ),
      Purchase(
        salonId: '2',
        creatorId: '2',
        isCreatorSpecialist: false,
        isForSpecialist: true,
        forWhoId: '2',
        products: <Product>[
          const Product(
            arName: 'كريم',
            enName: 'cream',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
          const Product(
            arName: '1منتج',
            enName: 'product2',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
        ],
        totalPriceCredit: 50,
        totalPriceCash: 50,
        totalPrice: 100,
        actualPrice: 100,
        discount: 0,
        totalTax: 1,
        tax: 15,
        paymentMethod: 'cash',
        localInvoiceId: '0',
        createdAt: DateTime.parse('2022-01-01'),
        boughtAt: DateTime.parse('2022-01-01'),
        isCanceled: false,
      ),
      Purchase(
        salonId: '2',
        creatorId: '2',
        isCreatorSpecialist: false,
        isForSpecialist: true,
        forWhoId: '2',
        products: <Product>[
          const Product(
            arName: 'كريم',
            enName: 'cream',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
          const Product(
            arName: '1منتج',
            enName: 'product2',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
        ],
        totalPriceCredit: 50,
        totalPriceCash: 50,
        totalPrice: 100,
        actualPrice: 100,
        discount: 0,
        totalTax: 1,
        tax: 15,
        paymentMethod: 'cash',
        localInvoiceId: '0',
        createdAt: DateTime.parse('2022-01-01'),
        boughtAt: DateTime.parse('2022-01-01'),
        isCanceled: false,
      ),
      Purchase(
        salonId: '2',
        creatorId: '2',
        isCreatorSpecialist: false,
        isForSpecialist: true,
        forWhoId: '2',
        products: <Product>[
          const Product(
            arName: 'كريم',
            enName: 'cream',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
          const Product(
            arName: '1منتج',
            enName: 'product2',
            description: 'description',
            cost: 100,
            totalCost: 100,
            quantity: 2,
          ),
        ],
        totalPriceCredit: 50,
        totalPriceCash: 50,
        totalPrice: 100,
        actualPrice: 100,
        discount: 0,
        totalTax: 1,
        tax: 15,
        paymentMethod: 'cash',
        localInvoiceId: '0',
        createdAt: DateTime.parse('2022-01-01'),
        boughtAt: DateTime.parse('2022-01-01'),
        isCanceled: false,
      ),
    ];
    emit(
      state.copyWith(
        purchases: purchases,
        dailyPurchases: purchases.groupIntoDays(),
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
