import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/purchase_invoice_list_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/purchase_data_filter.dart';
import 'package:sharik_app_core/data/models/query_list.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'purchases_management_state.dart';

class PurchasesManagementCubit extends Cubit<PurchasesManagementState> {
  final PurchasesRepository _purchasesRepository;
  final UserRepository _userRepository;
  final AppSettingsCache _appSettingsCache;
  final User currentUser;

  final bool isDemoMode;

  PurchasesManagementCubit(
    this._purchasesRepository,
    this._userRepository,
    this._appSettingsCache,
    this.currentUser, {
    required this.isDemoMode,
  }) : super(
          PurchasesManagementState(
            requestStatus: RequestStatus.loading,
            filterData: PurchaseDataFilter(
              statuses: const <ElementStatus>[],
              sortBy: SortBy.newest,
              specialistsIds: currentUser.role.isSpecialist
                  ? <String>[currentUser.id ?? '']
                  : <String>[],
            ),
          ),
        );

  void setFilterData(PurchaseDataFilter filterData) => emit(
        state.copyWith(
          filterData: filterData,
        ),
      );

  Future<Either<String, void>> updatePurchases() async {
    try {
      List<User> specialists = <User>[];
      List<Supplier> suppliers = <Supplier>[];

      if (isDemoMode) {
        // Retrieve base data.
        specialists = DummyData.users;

        // Retrieve purchases from cache.
        final List<Purchase> purchases = _appSettingsCache
            .getPurchasesList()
            .filterBy(filterData: state.filterData);

        if (!isClosed) {
          emit(
            state.copyWith(
              requestStatus: RequestStatus.success,
              purchases: QueryList<Purchase>(data: purchases),
              dailyPurchases: purchases.groupIntoDays(
                state.filterData.sortBy ?? SortBy.newest,
              ),
              specialists: specialists,
              filterData: state.filterData,
            ),
          );
        }
        return const Right<String, void>(null);
      } else {
        QueryList<Purchase> purchases =
            const QueryList<Purchase>(data: <Purchase>[]);
        String? errorMessage;
        await Future.wait(<Future<Object>>[
          _purchasesRepository.getSuppliers().then(
                (Either<ApiException, List<Supplier>> value) => value.fold(
                  (ApiException error) => errorMessage = error.message,
                  (List<Supplier> value) => suppliers = value,
                ),
              ),
          _purchasesRepository.getPurchases(filterData: state.filterData).then(
                (Either<ApiException, QueryList<Purchase>> value) => value.fold(
                  (ApiException error) => errorMessage = error.message,
                  (QueryList<Purchase> value) => purchases = value,
                ),
              ),
          _userRepository.getUsers().then(
                (Either<ApiException, List<User>> value) => value.fold(
                  (ApiException error) => errorMessage = error.message,
                  (List<User> value) => specialists = value,
                ),
              ),
        ]).then(
          (List<void> value) {
            // Attach suppliers to purchases.
            final List<Purchase> purchasesList = <Purchase>[];
            for (Purchase purchase in purchases.data) {
              // Skip if supplier is not found.
              if (purchase.supplier == null) {
                continue;
              }

              final Supplier? supplier = suppliers.firstWhereOrNull(
                (Supplier element) => element.id == purchase.supplier?.id,
              );
              purchasesList.add(
                supplier != null
                    ? purchase.copyWith(supplier: supplier)
                    : purchase,
              );
            }

            purchases = purchases.copyWith(data: purchasesList);

            if (!isClosed) {
              emit(
                state.copyWith(
                  requestStatus: RequestStatus.success,
                  purchases: purchases,
                  dailyPurchases: purchases.data.groupIntoDays(
                    state.filterData.sortBy ?? SortBy.newest,
                  ),
                  specialists: specialists,
                  filterData: state.filterData,
                  suppliers: suppliers,
                ),
              );
            }
          },
        );

        return errorMessage.isBlank
            ? const Right<String, void>(null)
            : Left<String, void>(errorMessage ?? '');
      }
    } catch (e, s) {
      logger.e('Error in updatePurchases', error: e, stackTrace: s);

      if (!isClosed) {
        emit(state.copyWith(requestStatus: RequestStatus.failure));
      }
      return Left<String, void>(e.toString());
    }
  }

  /// Load more purchases.
  Future<bool> loadMorePurchases() async {
    try {
      if (state.purchases.isLastPage) {
        return false;
      }

      return await _purchasesRepository
          .getPurchases(
            filterData: state.filterData,
            oldQueryList: state.purchases,
          )
          .then(
            (Either<ApiException, QueryList<Purchase>> value) => value.fold(
              (ApiException error) {
                logger.e('Load more purchase error: $error');
                return false;
              },
              (QueryList<Purchase> purchases) {
                final List<Purchase> purchasesList = <Purchase>[];
                // Attach suppliers to purchases.
                for (Purchase purchase in purchases.data) {
                  // Skip if supplier is not found.
                  if (purchase.supplier == null) {
                    continue;
                  }

                  final Supplier? supplier = state.suppliers.firstWhereOrNull(
                    (Supplier element) => element.id == purchase.supplier?.id,
                  );

                  purchasesList.add(
                    supplier != null
                        ? purchase.copyWith(supplier: supplier)
                        : purchase,
                  );
                }

                purchases = purchases.copyWith(data: purchasesList);

                if (!isClosed) {
                  emit(
                    state.copyWith(
                      purchases: purchases,
                      dailyPurchases: purchases.data.groupIntoDays(
                        state.filterData.sortBy ?? SortBy.newest,
                      ),
                    ),
                  );
                }

                return purchases.isNotLastPage;
              },
            ),
          );
    } catch (e, s) {
      logger.e('Error on loadMorePurchases $e', error: e, stackTrace: s);
      return false;
    }
  }

  /// Resort the purchases.
  void resortPurchases({SortBy? sortBy}) {
    final List<Purchase> purchases = state.purchases.data.toList();

    emit(
      state.copyWith(
        dailyPurchases: purchases.groupIntoDays(
          sortBy ?? SortBy.newest,
        ),
        purchases: state.purchases.copyWith(data: purchases),
        filterData: state.filterData.copyWith(
          sortBy: sortBy,
          removeSortBy: sortBy == null,
        ),
      ),
    );
  }

  /// Add new purchase.
  void addNewPurchase(Purchase purchase) {
    final List<Purchase> purchases = state.purchases.data.toList();
    purchases.add(purchase);

    // Add supplier to the list if it's not already there.
    final List<Supplier> suppliers = state.suppliers.toList();
    if (!state.suppliers.any(
      (Supplier element) => element.id == purchase.supplier?.id,
    )) {
      suppliers.add(purchase.supplier!);
    }

    emit(
      state.copyWith(
        purchases: state.purchases.copyWith(data: purchases),
        dailyPurchases: purchases.groupIntoDays(
          state.filterData.sortBy ?? SortBy.newest,
        ),
      ),
    );
  }

  /// Update purchase.
  void updatePurchase(Purchase purchase) {
    final List<Purchase> purchases = state.purchases.data.toList();
    final int index =
        purchases.indexWhere((Purchase element) => element.id == purchase.id);
    if (index != -1) {
      purchases[index] = purchase;
    }

    emit(
      state.copyWith(
        purchases: state.purchases.copyWith(data: purchases),
        dailyPurchases: purchases.groupIntoDays(
          state.filterData.sortBy ?? SortBy.newest,
        ),
      ),
    );
  }
}
