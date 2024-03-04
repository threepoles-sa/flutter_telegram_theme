import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/extensions/products_list.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase_category.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/supplier.dart';
import 'package:salon_template/data/models/user.dart';

part 'new_purchase_state.dart';

class NewPurchaseCubit extends Cubit<NewPurchaseState> {
  NewPurchaseCubit()
      : super(
          const NewPurchaseState(
            activeIndex: 0,
            suppliers: <Supplier>[
              Supplier(
                name: 'ahmed',
                phoneNumber: '966123456789',
                salonId: 'a',
              ),
              Supplier(
                name: 'mohamed',
                phoneNumber: '966111111111',
                salonId: 'a',
              ),
              Supplier(name: 'ali', phoneNumber: '966222222222', salonId: 'a'),
            ],
          ),
        );

  void setActiveIndex(int index) => emit(state.copyWith(activeIndex: index));

  void setSupplierName(String? name) =>
      emit(state.copyWith(supplierName: name, clearSupplierName: name == null));

  void setSupplierPhoneNumber(String? phoneNumber) => emit(
        state.copyWith(
          supplierPhoneNumber: phoneNumber,
          clearSupplierPhoneNumber: phoneNumber == null,
        ),
      );

  void setInvoiceNumber(String? invoiceNumber) => emit(
        state.copyWith(
          invoiceNumber: invoiceNumber,
          clearInvoiceNumber: invoiceNumber == null,
        ),
      );

  void setPurchaseCategory(PurchaseCategory? purchaseCategory) => emit(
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
}
