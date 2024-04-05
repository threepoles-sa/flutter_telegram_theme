import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/purchase_invoice_list_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/dummy_data.dart';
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
  final AppSettingsCache _appSettingsCache;

  final bool isDemoMode;

  PurchasesManagementCubit(
    this._purchasesRepository,
    this._userRepository,
    this._appSettingsCache, {
    required this.isDemoMode,
  }) : super(
          const PurchasesManagementState(
            purchases: <Purchase>[],
            dailyPurchases: <String, List<Purchase>>{},
            requestStatus: RequestStatus.loading,
          ),
        );

  Future<Either<String, void>> updatePurchases({
    PurchaseDataFilter? filterData,
  }) async {
    try {
      List<Purchase> purchases = <Purchase>[];
      List<User> specialists = <User>[];

      if (isDemoMode) {
        // Retrieve base data.
        specialists = DummyData.users;

        // Retrieve purchases from cache.
        final List<Purchase> purchases = _appSettingsCache
            .getPurchasesList()
            .filterBy(filterData: filterData ?? state.filterData);

        emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            purchases: purchases,
            dailyPurchases: purchases.groupIntoDays(),
            specialists: specialists,
            filterData: filterData ?? state.filterData,
          ),
        );
        return const Right<String, void>(null);
      } else {
        String? errorMessage;
        await Future.wait(<Future<Object>>[
          _purchasesRepository
              .getPurchases(filterData: filterData ?? state.filterData)
              .then(
                (Either<ApiException, List<Purchase>> value) => value.fold(
                  (ApiException error) => errorMessage = error.message,
                  (List<Purchase> value) => purchases = value,
                ),
              ),
          _userRepository.getUsers().then(
                (Either<ApiException, List<User>> value) => value.fold(
                  (ApiException error) => errorMessage = error.message,
                  (List<User> value) => specialists = value,
                ),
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

        return errorMessage.isBlank
            ? const Right<String, void>(null)
            : Left<String, void>(errorMessage ?? '');
      }
    } catch (e) {
      logger.e('Error in updatePurchases: $e');
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Left<String, void>(e.toString());
    }
  }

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
        dailyPurchases: purchases.groupIntoDays(
          doSort: state.filterData.sortBy == null,
        ),
      ),
    );
  }
}
