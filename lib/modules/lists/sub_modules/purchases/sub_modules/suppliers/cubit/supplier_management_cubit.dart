import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

part 'supplier_management_state.dart';

class SupplierManagementCubit extends Cubit<SupplierManagementState> {
  final PurchasesRepository _purchasesRepository;

  SupplierManagementCubit(this._purchasesRepository)
    : super(const SupplierManagementState());

  /// Initialize the cubit by loading initial data
  Future<void> init() async {
    if (state.suppliers.data.isEmpty) {
      await loadSuppliers(refresh: true);
    }
  }

  /// Load suppliers with pagination support
  Future<Either<String, void>> loadSuppliers({bool refresh = false}) async {
    // If refreshing, reset the state
    if (refresh) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.loading,
          suppliers: const QueryList<Supplier>(data: <Supplier>[]),
          clearError: true,
        ),
      );
    } else {
      // Loading more
      if (state.isLoadingMore || state.suppliers.isLastPage) {
        return const Right<String, void>(null);
      }
      emit(state.copyWith(isLoadingMore: true, clearError: true));
    }

    try {
      final int page = refresh ? 1 : (state.suppliers.currentPage + 1);

      final Either<ApiException, QueryList<Supplier>> result =
          await _purchasesRepository.getSuppliersQueryList(page: page);

      return result.fold(
        (ApiException error) {
          emit(
            state.copyWith(
              requestStatus: RequestStatus.failure,
              isLoadingMore: false,
              errorMessage: error.message,
            ),
          );
          return Left<String, void>(error.message);
        },
        (QueryList<Supplier> newSuppliers) {
          final QueryList<Supplier> updatedSuppliers = refresh
              ? newSuppliers
              : state.suppliers.copyWith(
                  data: <Supplier>[
                    ...state.suppliers.data,
                    ...newSuppliers.data,
                  ],
                  currentPage: newSuppliers.currentPage,
                  lastPage: newSuppliers.lastPage,
                );

          emit(
            state.copyWith(
              suppliers: updatedSuppliers,
              requestStatus: RequestStatus.success,
              isLoadingMore: false,
              clearError: true,
            ),
          );
          return const Right<String, void>(null);
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          isLoadingMore: false,
          errorMessage: e.toString(),
        ),
      );
      return Left<String, void>(e.toString());
    }
  }

  /// Refresh suppliers (reload from first page)
  Future<Either<String, void>> refreshSuppliers() async {
    return loadSuppliers(refresh: true);
  }
}
