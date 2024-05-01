import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/products_list.dart';
import 'package:salon_template/data/extensions/user_list.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/dummy_data.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/supplier.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';

part 'new_purchase_state.dart';

class NewPurchaseCubit extends Cubit<NewPurchaseState> {
  final PurchasesRepository _purchasesRepository;
  final UserRepository _userRepository;
  final bool isDemoMode;

  NewPurchaseCubit(
    this._purchasesRepository,
    this._userRepository, {
    required this.isDemoMode,
    required User beneficiary,
  }) : super(
          NewPurchaseState(
            activeIndex: 0,
            moduleStatus: RequestStatus.loading,
            beneficiaries: <User>[beneficiary],
            purchasedTime: DateTime.now(),
            purchasedDate: DateTime.now(),
          ),
        );

  /// Retrieve the list of suppliers & users
  Future<bool> initModule() async {
    if (isDemoMode) {
      emit(
        state.copyWith(
          moduleStatus: RequestStatus.success,
          suppliers: DummyData.suppliers,
          users: DummyData.users,
        ),
      );
      return Future<bool>.value(true);
    } else {
      try {
        return Future.wait(<Future<Either<ApiException, List<Object>>>>[
          _purchasesRepository.getSuppliers(),
          _userRepository.getUsers(),
        ]).then((List<dynamic> value) {
          final List<Supplier>? suppliers =
              (value[0] as Either<ApiException, List<Supplier>>).fold(
            (ApiException error) => null,
            (List<Supplier> value) => value,
          );
          final List<User>? users =
              (value[1] as Either<ApiException, List<User>>).fold(
            (ApiException error) => null,
            (List<User> value) => value,
          );

          emit(
            state.copyWith(
              moduleStatus: RequestStatus.success,
              suppliers: suppliers,
              users: users,
            ),
          );

          return true;
        });
      } catch (e) {
        logger.e(e);
        emit(state.copyWith(moduleStatus: RequestStatus.failure));
        return false;
      }
    }
  }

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
    final List<User> users = state.beneficiaries.toList();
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
    final DateTime purchasedDate = state.purchasedDate ?? DateTime.now();
    final DateTime purchasedTime = state.purchasedTime ?? DateTime.now();
    final Purchase newPurchase = Purchase(
      creatorId: userId,
      boughtAt: DateTime(
        purchasedDate.year,
        purchasedDate.month,
        purchasedDate.day,
        purchasedTime.hour,
        purchasedTime.minute,
        purchasedTime.second,
      ),
      createdAt: DateTime.now(),
      supplier: state.selectedSupplier,
      sourceInvoiceId: state.invoiceNumber,
      products: state.products,
      paymentMethod: state.paymentMethod,
      totalPriceCash: state.cash,
      totalPriceCredit: state.credit,
      discount: state.cost - (state.credit + state.cash),
      totalPrice: state.cash + state.credit,
      actualPrice: state.cost,
      beneficiariesIds: state.beneficiaries.ids,
      category: state.purchaseCategory ?? '',
      status: ElementStatus.completed,
    );

    if (isDemoMode) {
      return GetIt.I<AppServices>()
          .appSettingsCache
          .addPurchase(newPurchase)
          .then(
        (bool value) {
          emit(state.copyWith(requestStatus: RequestStatus.success));
          return Right<ApiException, Purchase>(newPurchase);
        },
      );
    } else {
      return _purchasesRepository.createPurchase(newPurchase).then(
            (Either<ApiException, Purchase> value) => value.fold(
              (ApiException error) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<ApiException, Purchase>(error);
              },
              (Purchase value) {
                emit(state.copyWith(requestStatus: RequestStatus.success));
                return Right<ApiException, Purchase>(
                  value,
                );
              },
            ),
          );
    }
  }
}
