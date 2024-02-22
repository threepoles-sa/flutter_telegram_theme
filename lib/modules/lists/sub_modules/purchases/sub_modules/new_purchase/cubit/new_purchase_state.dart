part of 'new_purchase_cubit.dart';

class NewPurchaseState extends Equatable {
  final DateTime? purchasedTime;
  final DateTime? purchasedDate;
  final int activeIndex;
  final RequestStatus requestStatus;
  final String? supplierName;
  final String? supplierPhoneNumber;
  final String? invoiceNumber;
  final PurchaseCategory? purchaseCategory;
  final List<User> users;
  final List<Product> products;
  final List<Supplier> suppliers;
  final PaymentMethod paymentMethod;
  final double cost;
  final double credit;
  final double cash;

  final bool isSupplierPhoneNumberValid;

  const NewPurchaseState({
    this.purchasedTime,
    this.purchasedDate,
    this.activeIndex = 0,
    this.requestStatus = RequestStatus.initial,
    this.supplierName,
    this.supplierPhoneNumber,
    this.invoiceNumber,
    this.purchaseCategory,
    this.users = const <User>[],
    this.products = const <Product>[],
    this.suppliers = const <Supplier>[],
    this.paymentMethod = PaymentMethod.credit,
    this.cost = 0,
    this.credit = 0,
    this.cash = 0,
    this.isSupplierPhoneNumberValid = true,
  });

  NewPurchaseState copyWith({
    DateTime? purchasedTime,
    DateTime? purchasedDate,
    int? activeIndex,
    RequestStatus? requestStatus,
    String? supplierName,
    String? supplierPhoneNumber,
    String? invoiceNumber,
    bool clearSupplierName = false,
    bool clearSupplierPhoneNumber = false,
    bool clearInvoiceNumber = false,
    PurchaseCategory? purchaseCategory,
    bool clearPurchaseCategory = false,
    List<User>? users,
    List<Product>? products,
    List<Supplier>? suppliers,
    PaymentMethod? paymentMethod,
    double? cost,
    double? credit,
    double? cash,
    List<String>? unvalidatedFields,
    bool? isSupplierPhoneNumberValid,
  }) =>
      NewPurchaseState(
        purchasedTime: purchasedTime ?? this.purchasedTime,
        purchasedDate: purchasedDate ?? this.purchasedDate,
        activeIndex: activeIndex ?? this.activeIndex,
        requestStatus: requestStatus ?? this.requestStatus,
        supplierName:
            clearSupplierName ? null : supplierName ?? this.supplierName,
        supplierPhoneNumber: clearSupplierPhoneNumber
            ? null
            : supplierPhoneNumber ?? this.supplierPhoneNumber,
        invoiceNumber:
            clearInvoiceNumber ? null : invoiceNumber ?? this.invoiceNumber,
        purchaseCategory: clearPurchaseCategory
            ? null
            : purchaseCategory ?? this.purchaseCategory,
        users: users ?? this.users,
        products: products ?? this.products,
        suppliers: suppliers ?? this.suppliers,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        cost: cost ?? this.cost,
        credit: credit ?? this.credit,
        cash: cash ?? this.cash,
        isSupplierPhoneNumberValid:
            isSupplierPhoneNumberValid ?? this.isSupplierPhoneNumberValid,
      );

  @override
  List<Object?> get props => <Object?>[
        purchasedTime,
        purchasedDate,
        activeIndex,
        requestStatus,
        supplierName,
        supplierPhoneNumber,
        invoiceNumber,
        purchaseCategory,
        users,
        products,
        suppliers,
        paymentMethod,
        cost,
        credit,
        cash,
        paymentMethod,
        isSupplierPhoneNumberValid,
      ];
}
