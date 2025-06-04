import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'purchase_details_state.dart';

class PurchaseDetailsCubit extends Cubit<PurchaseDetailsState> {
  final PurchasesRepository _purchasesRepository;
  final UserRepository _userRepository;

  PurchaseDetailsCubit({
    required PurchasesRepository purchasesRepository,
    required UserRepository userRepository,
  })  : _purchasesRepository = purchasesRepository,
        _userRepository = userRepository,
        super(const PurchaseDetailsState());

  /// Initialize the cubit by loading purchase data by ID
  Future<void> init(String purchaseId) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      // Load all data in parallel
      final List<Future<dynamic>> futures = [
        // Load the purchase
        _purchasesRepository
            .getPurchase(purchaseId)
            .then((Either<ApiException, Purchase> value) => value.fold(
                  (ApiException l) => l,
                  (Purchase purchase) => purchase,
                )),

        // Load all suppliers
        _purchasesRepository
            .getSuppliers()
            .then((Either<ApiException, List<Supplier>> value) => value.fold(
                  (ApiException l) => <Supplier>[],
                  (List<Supplier> suppliers) => suppliers,
                )),

        // Load all users
        _userRepository
            .getUsers()
            .then((Either<ApiException, List<User>> value) => value.fold(
                  (ApiException l) => <User>[],
                  (List<User> users) => users,
                )),
      ];

      final List<dynamic> results = await Future.wait(futures);
      
      
      // Check if purchase loading failed
      if (results[0] is ApiException) {
        emit(state.copyWith(requestStatus: RequestStatus.failure));
        return;
      }
      
      final Purchase rawPurchase = results[0] as Purchase;
      final List<Supplier> allSuppliers = results[1] as List<Supplier>;
      final List<User> allUsers = results[2] as List<User>;

      // Populate the purchase with full supplier and user data
      Purchase populatedPurchase = rawPurchase;

      // Find and attach supplier if purchase has one
      if (rawPurchase.supplier?.id != null) {
        final Supplier? supplier = allSuppliers
            .where((Supplier s) => s.id == rawPurchase.supplier?.id)
            .firstOrNull;
        if (supplier != null) {
          populatedPurchase = populatedPurchase.copyWith(supplier: supplier);
        }
      }

      // Find and attach beneficiary
      if (rawPurchase.beneficiaryId != null) {
        final User? beneficiary = allUsers
            .where((User u) => u.id == rawPurchase.beneficiaryId)
            .firstOrNull;
        if (beneficiary != null) {
          populatedPurchase = populatedPurchase.copyWith(beneficiary: beneficiary);
        }
      }

      // Find and attach creator
      if (rawPurchase.creatorId != null) {
        final User? creator = allUsers
            .where((User u) => u.id == rawPurchase.creatorId)
            .firstOrNull;
        if (creator != null) {
          populatedPurchase = populatedPurchase.copyWith(createdBy: creator);
        }
      }

      emit(
        state.copyWith(
          purchase: populatedPurchase,
          requestStatus: RequestStatus.success,
        ),
      );
    } catch (error, stackTrace) {
      logger.e(
        'Error in purchase details init',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Update the current [Purchase] object.
  void updatePurchase(Purchase purchase) =>
      emit(state.copyWith(purchase: purchase));
}
