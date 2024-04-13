import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/purchase.dart';

part 'purchase_details_state.dart';

class PurchaseDetailsCubit extends Cubit<PurchaseDetailsState> {
  PurchaseDetailsCubit({required Purchase purchase})
      : super(
          PurchaseDetailsState(
            purchase: purchase,
          ),
        );

  /// Update the current [Purchase] object.
  void updatePurchase(Purchase purchase) =>
      emit(PurchaseDetailsState(purchase: purchase));
}
