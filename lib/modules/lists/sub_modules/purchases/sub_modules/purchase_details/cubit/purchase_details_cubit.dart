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

  Future<void> init(String purchaseId, {Purchase? initialPurchase}) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      if (initialPurchase != null) {
        emit(
          state.copyWith(
            purchase: initialPurchase,
            requestStatus: RequestStatus.success,
          ),
        );
        return;
      }

      final List<Future<dynamic>> futures = <Future>[
        _purchasesRepository.getPurchase(purchaseId).then(
              (Either<ApiException, Purchase> value) => value.fold(
                (ApiException l) => l,
                (Purchase purchase) => purchase,
              ),
            ),
        _purchasesRepository.getSuppliers().then(
              (Either<ApiException, List<Supplier>> value) => value.fold(
                (ApiException l) => <Supplier>[],
                (List<Supplier> suppliers) => suppliers,
              ),
            ),
        _userRepository.getFilteredUsers(
          statuses: <String>[],
          roles: <String>[],
        ).then(
          (Either<ApiException, List<User>> value) => value.fold(
            (ApiException l) => <User>[],
            (List<User> users) => users,
          ),
        ),
      ];

      final List<dynamic> results = await Future.wait(futures);

      if (results[0] is ApiException) {
        emit(state.copyWith(requestStatus: RequestStatus.failure));
        return;
      }

      final Purchase rawPurchase = results[0] as Purchase;
      final List<Supplier> allSuppliers = results[1] as List<Supplier>;
      final List<User> allUsers = results[2] as List<User>;

      final Purchase populatedPurchase = _populatePurchaseWithRelatedData(
        rawPurchase,
        allSuppliers,
        allUsers,
      );

      emit(
        state.copyWith(
          purchase: populatedPurchase,
          requestStatus: RequestStatus.success,
        ),
      );
    } catch (error) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  Purchase _populatePurchaseWithRelatedData(
    Purchase purchase,
    List<Supplier> allSuppliers,
    List<User> allUsers,
  ) {
    Purchase populatedPurchase = purchase;

    if (purchase.supplier?.id != null) {
      final Supplier? supplier = allSuppliers
          .where((Supplier s) => s.id == purchase.supplier?.id)
          .firstOrNull;
      if (supplier != null) {
        populatedPurchase = populatedPurchase.copyWith(supplier: supplier);
      }
    }

    if (purchase.beneficiaryId != null) {
      final User? beneficiary = allUsers
          .where((User u) => u.id == purchase.beneficiaryId)
          .firstOrNull;
      if (beneficiary != null) {
        populatedPurchase =
            populatedPurchase.copyWith(beneficiary: beneficiary);
      }
    }

    if (purchase.creatorId != null) {
      final User? creator =
          allUsers.where((User u) => u.id == purchase.creatorId).firstOrNull;
      if (creator != null) {
        populatedPurchase = populatedPurchase.copyWith(createdBy: creator);
      }
    }

    return populatedPurchase;
  }

  /// Update the current [Purchase] object.
  void updatePurchase(Purchase purchase) =>
      emit(state.copyWith(purchase: purchase));
}
