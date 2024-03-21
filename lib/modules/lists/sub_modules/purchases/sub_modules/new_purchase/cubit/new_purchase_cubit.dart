import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/products_list.dart';
import 'package:salon_template/data/extensions/user_list.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/supplier.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';

part 'new_purchase_state.dart';

class NewPurchaseCubit extends Cubit<NewPurchaseState> {
  final PurchasesRepository _purchasesRepository;

  NewPurchaseCubit(this._purchasesRepository)
      : super(
          const NewPurchaseState(
            activeIndex: 0,
            suppliers: <Supplier>[
              Supplier(
                name: 'ahmed',
                phoneNumber: '966123456789',
              ),
              Supplier(
                name: 'mohamed',
                phoneNumber: '966111111111',
              ),
              Supplier(
                name: 'ali',
                phoneNumber: '966222222222',
              ),
            ],
          ),
        );

  void setActiveIndex(int index) => emit(state.copyWith(activeIndex: index));

  void setSupplierName(String? name) => emit(
        state.copyWith(
          selectedSupplier: Supplier(
            name: name ?? '',
            phoneNumber: state.selectedSupplier?.phoneNumber ?? '',
          ),
        ),
      );

  void setSupplierPhoneNumber(String? phoneNumber) => emit(
        state.copyWith(
          selectedSupplier: Supplier(
            name: state.selectedSupplier?.name ?? '',
            phoneNumber: phoneNumber ?? '',
          ),
        ),
      );

  void setSupplier(Supplier? supplier) => emit(
        state.copyWith(
          selectedSupplier: supplier,
        ),
      );

  void setInvoiceNumber(String? invoiceNumber) => emit(
        state.copyWith(
          invoiceNumber: invoiceNumber,
          clearInvoiceNumber: invoiceNumber == null,
        ),
      );

  void setPurchaseCategory(String? purchaseCategory) => emit(
        state.copyWith(
          purchaseCategory: purchaseCategory,
          clearPurchaseCategory: purchaseCategory == null,
        ),
      );

  void onSelectUser(User user) {
    final List<User> users = state.users.toList();
    if (users.contains(user)) {
      users.remove(user);
    } else {
      users.add(user);
    }
    emit(state.copyWith(users: users));
  }

  void setPurchasedTime(DateTime time) =>
      emit(state.copyWith(purchasedTime: time));

  void setPurchasedDate(DateTime date) =>
      emit(state.copyWith(purchasedDate: date));

  void addProduct(Product product) {
    final List<Product> products = state.products.toList();
    products.add(product);

    emit(state.copyWith(products: products, cost: products.getTotalCost));
  }

  void removeProduct(Product product) {
    final List<Product> products = state.products.toList();
    products.remove(product);

    emit(state.copyWith(products: products, cost: products.getTotalCost));
  }

  void updateProduct({required int index, required Product product}) {
    final List<Product> products = state.products.toList();
    products
      ..removeAt(index)
      ..insert(index, product);

    emit(state.copyWith(products: products));
  }

  /// Change payment method.
  /// will also reset the cash and credit values.
  void selectPaymentMethod(PaymentMethod paymentMethod) =>
      emit(state.copyWith(paymentMethod: paymentMethod, cash: 0, credit: 0));

  void updateCash(double cash) => emit(state.copyWith(cash: cash));

  void updateCredit(double credit) => emit(state.copyWith(credit: credit));

  void setSupplierPhoneNumberValidation(bool isValid) =>
      emit(state.copyWith(isSupplierPhoneNumberValid: isValid));

  Future<Either<ApiException, Purchase>> createPurchase({
    required String userId,
    required String salonId,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    final Purchase newPurchase = Purchase(
      creatorId: userId,
      salonId: salonId,
      boughtAt: state.purchasedDate ?? DateTime.now(),
      createdAt: DateTime.now(),
      supplier: state.selectedSupplier,
      sourceInvoiceId: state.invoiceNumber,
      products: state.products,
      paymentMethod: state.paymentMethod.name,
      totalPriceCash: state.cash,
      totalPriceCredit: state.credit,
      discount: 0,
      totalPrice: state.cash + state.credit,
      actualPrice: state.cost,
      beneficiariesIds: state.users.ids,
      isCanceled: false,
      category: state.purchaseCategory ?? '',
    );

    return _purchasesRepository.createPurchase(newPurchase).then(
          (Either<ApiException, String> value) => value.fold(
            (ApiException error) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<ApiException, Purchase>(error);
            },
            (String value) {
              emit(state.copyWith(requestStatus: RequestStatus.success));
              return Right<ApiException, Purchase>(
                newPurchase.copyWith(id: value),
              );
            },
          ),
        );
  }
}
