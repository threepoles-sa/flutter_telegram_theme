import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/purchase_invoice_list_x.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/purchase_data_filter.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';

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
    InvoiceDataFilter? filterData,
  }) async {
    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      List<Purchase> purchases = <Purchase>[];
      List<User> specialists = <User>[];

      await Future.wait(<Future<void>>[
        _purchasesRepository.getPurchases(filterData: filterData).then(
              (Either<ApiException, List<Purchase>> value) => value.fold(
                (ApiException error) => null,
                (List<Purchase> value) => purchases = value,
              ),
            ),
        getSpecialists().then(
          (List<User>? value) => specialists = value ?? <User>[],
        ),
      ]).then(
        (List<void> value) => emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            purchases: purchases,
            dailyPurchases: purchases.groupIntoDays(),
            specialists: specialists,
          ),
        ),
      );
    } catch (e) {
      logger.e('Error in updatePurchases: $e');
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Retrieve all salon specialists.
  Future<List<User>?> getSpecialists() async => _userRepository.getUsers().then(
        (Either<ApiException, List<User>> value) => value.fold(
          (ApiException error) => null,
          (List<User> value) => value,
        ),
      );

  /// Resort the purchases.
  void resortPurchases({SortBy? sortBy}) {
    final List<Purchase> allPurchases = state.purchases.toList();
    Map<String, List<Purchase>>? updatedDailyPurchases;

    switch (sortBy) {
      case SortBy.newest:
        allPurchases.sort(
          (Purchase a, Purchase b) => b.boughtAt.compareTo(a.boughtAt),
        );
        updatedDailyPurchases = allPurchases.groupIntoDays(doSort: false);
        break;

      case SortBy.oldest:
        allPurchases.sort(
          (Purchase a, Purchase b) => a.boughtAt.compareTo(b.boughtAt),
        );
        updatedDailyPurchases = allPurchases.groupIntoDays(doSort: false);
        break;

      case SortBy.highest:
        allPurchases.sort(
          (Purchase a, Purchase b) => b.totalPrice.compareTo(a.totalPrice),
        );
        updatedDailyPurchases = allPurchases.groupIntoDays(doSort: false);
        break;

      case SortBy.lowest:
        allPurchases.sort(
          (Purchase a, Purchase b) => a.totalPrice.compareTo(b.totalPrice),
        );
        updatedDailyPurchases = allPurchases.groupIntoDays(doSort: false);
        break;

      default:
        updatedDailyPurchases = allPurchases.groupIntoDays(doSort: true);
        break;
    }

    emit(
      state.copyWith(
        purchases: allPurchases,
        dailyPurchases: updatedDailyPurchases,
        filterData: state.filterData
            .copyWith(sortBy: sortBy, removeSortBy: sortBy == null),
      ),
    );
  }

  /// Add new purchase.
  void addNewPurchase(Purchase purchase) {
    final List<Purchase> purchases = state.purchases.toList();
    purchases.add(purchase);

    emit(
      state.copyWith(
        purchases: purchases,
        dailyPurchases: purchases.groupIntoDays(),
      ),
    );
  }
}
