import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/products_list.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/product.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';

part 'new_purchase_state.dart';

class NewPurchaseCubit extends Cubit<NewPurchaseState> {
  final AppServices _appServices = GetIt.I<AppServices>();
  final PurchasesRepository _purchasesRepository;
  final UserRepository _userRepository;

  NewPurchaseCubit(
    this._purchasesRepository,
    this._userRepository, {
    User? selectedBeneficiary,
  }) : super(
         NewPurchaseState(
           activeIndex: 0,
           moduleStatus: RequestStatus.loading,
           selectedBeneficiary: selectedBeneficiary,
           purchasedTime: DateTime.now(),
           purchasedDate: DateTime.now(),
           selectedCountry: CountryHelper.getInitialPhoneCountry(),
         ),
       );

  /// Retrieve the list of suppliers & users
  Future<bool> initModule() async {
    try {
      List<Supplier> suppliers = <Supplier>[];
      List<User> users = <User>[];

      await Future.wait(<Future<Either<ApiException, List<Object>>>>[
        _purchasesRepository.getSuppliers().then(
          (Either<ApiException, List<Supplier>> value) => value.fold(
            (ApiException error) {
              emit(state.copyWith(moduleStatus: RequestStatus.failure));
              return Left<ApiException, List<Object>>(error);
            },
            (List<Supplier> value) {
              suppliers = value;
              return Right<ApiException, List<Object>>(value);
            },
          ),
        ),
        _userRepository
            .getFilteredUsers(statuses: <String>[ElementStatus.active.name])
            .then(
              (Either<ApiException, List<User>> value) => value.fold(
                (ApiException error) {
                  emit(state.copyWith(moduleStatus: RequestStatus.failure));
                  return Left<ApiException, List<Object>>(error);
                },
                (List<User> value) {
                  users = value;
                  return Right<ApiException, List<Object>>(value);
                },
              ),
            ),
      ]);

      emit(
        state.copyWith(
          moduleStatus: RequestStatus.success,
          suppliers: suppliers,
          users: users,
        ),
      );
      return true;
    } catch (e) {
      logger.e(e);
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
      return false;
    }
  }

  /// Initialize the cubit with data from an existing purchase (for duplication)
  Future<bool> initWithPurchase(Purchase purchase) async {
    // First, load suppliers and users
    final bool initialized = await initModule();
    if (!initialized) {
      return false;
    }

    // Determine the country from supplier's dial code if available
    Country selectedCountry = state.selectedCountry;
    if (purchase.supplier?.dialCode != null) {
      try {
        final Country? parsedCountry = CountryParser.tryParsePhoneCode(
          purchase.supplier!.dialCode,
        );
        if (parsedCountry != null) {
          selectedCountry = parsedCountry;
        }
      } catch (e) {
        // Keep default country if unable to parse
        logger.w(
          'Unable to parse country from dial code: ${purchase.supplier!.dialCode}',
        );
      }
    }

    User? beneficiaryId;
    if (PermissionHelper.hasPermission(
          PermissionKey.createPurchaseForAllUsers,
        ) &&
        _appServices.user?.id != purchase.beneficiaryId) {
      beneficiaryId = purchase.beneficiary;
    }

    // Initialize state with purchase data
    emit(
      state.copyWith(
        selectedBeneficiary: beneficiaryId,
        selectedSupplier: purchase.supplier,
        invoiceNumber: purchase.sourceInvoiceId,
        purchaseCategory: purchase.category,
        products: purchase.products.toList(),
        cost: purchase.products.getTotalCost,
        paymentMethod: purchase.paymentMethod,
        cash: purchase.totalPriceCash,
        credit: purchase.totalPriceCredit,
        selectedCountry: selectedCountry,
      ),
    );

    return true;
  }

  void setActiveIndex(int index) => emit(state.copyWith(activeIndex: index));

  void setSupplierName(String? name) => emit(
    state.copyWith(
      selectedSupplier: Supplier(
        name: (name ?? '').trim(),
        dialCode: state.selectedCountry.phoneCode,
        phoneNumber: state.selectedSupplier?.phoneNumber ?? '',
      ),
    ),
  );

  void setSupplierPhoneNumber(String? phoneNumber) => emit(
    state.copyWith(
      selectedSupplier: Supplier(
        name: state.selectedSupplier?.name ?? '',
        dialCode: state.selectedCountry.phoneCode,
        phoneNumber: PhoneFieldHelper.digitsOnly(
          phoneNumber ?? '',
          state.selectedCountry.countryCode,
        ),
      ),
    ),
  );

  void setSupplierDialCode(Country country) => emit(
    state.copyWith(
      selectedCountry: country,
      selectedSupplier: Supplier(
        name: state.selectedSupplier?.name ?? '',
        dialCode: country.phoneCode,
        phoneNumber: state.selectedSupplier?.phoneNumber ?? '',
      ),
    ),
  );

  void setSupplier(Supplier? supplier) =>
      emit(state.copyWith(selectedSupplier: supplier));

  void setInvoiceNumber(String? invoiceNumber) => emit(
    state.copyWith(
      invoiceNumber: invoiceNumber?.trim(),
      clearInvoiceNumber: invoiceNumber == null,
    ),
  );

  void setPurchaseCategory(String? purchaseCategory) => emit(
    state.copyWith(
      purchaseCategory: purchaseCategory,
      clearPurchaseCategory: purchaseCategory == null,
    ),
  );

  void setSelectedBeneficiary(User? user) =>
      emit(state.copyWith(selectedBeneficiary: user));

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

    emit(state.copyWith(products: products, cost: products.getTotalCost));
  }

  /// Change payment method.
  /// will also reset the cash and credit values.
  void selectPaymentMethod(PaymentMethod paymentMethod) =>
      emit(state.copyWith(paymentMethod: paymentMethod, cash: 0, credit: 0));

  /// Change payment method with specific cash and credit values.
  /// This is useful when switching payment methods and preserving values.
  void selectPaymentMethodWithValues({
    required PaymentMethod paymentMethod,
    required double cash,
    required double credit,
  }) => emit(
    state.copyWith(paymentMethod: paymentMethod, cash: cash, credit: credit),
  );

  void updateCash(double cash) => emit(state.copyWith(cash: cash));

  void updateCredit(double credit) => emit(state.copyWith(credit: credit));

  Future<Either<ApiException, Purchase>> createPurchase({
    required String userId,
    required String salonId,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    final DateTime purchasedDate = state.purchasedDate ?? DateTime.now();
    final DateTime purchasedTime = state.purchasedTime ?? DateTime.now();

    Supplier? selectedSupplier = state.selectedSupplier;

    // Supplier does not have ID, check if there is a supplier with the same name and phone number
    if (selectedSupplier != null &&
        selectedSupplier.id == null &&
        state.suppliers.isNotEmpty) {
      final List<Supplier> suppliers = state.suppliers
          .where(
            (Supplier element) =>
                element.name == selectedSupplier?.name &&
                element.fullPhoneNumber == selectedSupplier?.fullPhoneNumber,
          )
          .toList();
      if (suppliers.isNotEmpty) {
        selectedSupplier = suppliers.first;
      }
    }

    final Purchase newPurchase = Purchase(
      creatorId: userId,
      beneficiary: state.selectedBeneficiary,
      boughtAt: DateTime(
        purchasedDate.year,
        purchasedDate.month,
        purchasedDate.day,
        purchasedTime.hour,
        purchasedTime.minute,
        purchasedTime.second,
      ),
      createdAt: DateTime.now(),
      supplier: selectedSupplier,
      sourceInvoiceId: state.invoiceNumber,
      products: state.products,
      paymentMethod: state.paymentMethod,
      totalPriceCash: state.cash,
      totalPriceCredit: state.credit,
      discount: state.cost - (state.credit + state.cash),
      totalPrice: state.cash + state.credit,
      actualPrice: state.cost,
      beneficiaryId: state.selectedBeneficiary?.id,
      category: state.purchaseCategory ?? '',
      status: ElementStatus.completed,
    );
    return _purchasesRepository
        .createPurchase(newPurchase)
        .then(
          (Either<ApiException, Purchase> value) => value.fold(
            (ApiException error) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              return Left<ApiException, Purchase>(error);
            },
            (Purchase value) {
              emit(state.copyWith(requestStatus: RequestStatus.success));
              if (GetIt.I.isRegistered<RefreshManager>()) {
                GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                  StaleKey.home,
                  StaleKey.purchasesManagement,
                ]);
              }
              return Right<ApiException, Purchase>(value);
            },
          ),
        );
  }

  void addUser(User user) {
    final List<User> availableUsers = state.users != null
        ? List<User>.from(state.users!)
        : <User>[];

    // Check if the specialist already exists in the available users
    if (availableUsers.any((User u) => u.id == user.id)) {
      // If it exists, do not add it again
      return;
    }

    // If it does not exist, add the specialist to the available users
    availableUsers.add(user);

    emit(state.copyWith(users: availableUsers));
  }

  @override
  Future<void> close() {
    if (GetIt.I.isRegistered<NewPurchaseCubit>()) {
      GetIt.I.unregister<NewPurchaseCubit>();
    }

    return super.close();
  }
}
