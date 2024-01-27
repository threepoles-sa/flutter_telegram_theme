part of 'new_purchase_cubit.dart';

class NewPurchaseState extends Equatable {
  final int activeIndex;
  final RequestStatus requestStatus;
  final String? supplierName;
  final String? supplierPhoneNumber;
  final String? invoiceNumber;
  final PurchaseCategory? purchaseCategory;
  final List<User> users;
  final List<Product> products;
  final PaymentMethod? paymentMethod;
  final double? price;

  const NewPurchaseState({
    this.activeIndex = 0,
    this.requestStatus = RequestStatus.initial,
    this.supplierName,
    this.supplierPhoneNumber,
    this.invoiceNumber,
    this.purchaseCategory,
    this.users = const <User>[],
    this.products = const <Product>[],
    this.paymentMethod,
    this.price,
  });

  NewPurchaseState copyWith({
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
    PaymentMethod? paymentMethod,
    double? price,
    bool clearPrice = false,
  }) =>
      NewPurchaseState(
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
        paymentMethod: paymentMethod ?? this.paymentMethod,
        price: clearPrice ? null : price ?? price,
      );

  @override
  List<Object?> get props => <Object?>[
        activeIndex,
        requestStatus,
        supplierName,
        supplierPhoneNumber,
        invoiceNumber,
        purchaseCategory,
        users,
        products,
        price,
        paymentMethod,
      ];
}
