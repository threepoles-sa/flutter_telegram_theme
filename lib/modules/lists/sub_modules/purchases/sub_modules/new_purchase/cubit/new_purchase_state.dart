part of 'new_purchase_cubit.dart';

class NewPurchaseState extends Equatable {
  final DateTime? purchasedTime;
  final DateTime? purchasedDate;
  final int activeIndex;
  final RequestStatus requestStatus;
  final RequestStatus moduleStatus;
  final Supplier? selectedSupplier;
  final String? invoiceNumber;
  final String? purchaseCategory;
  final User? selectedBeneficiary;
  final List<User> beneficiaries;
  final List<User> users;
  final List<Product> products;
  final List<Supplier> suppliers;
  final PaymentMethod paymentMethod;
  final double cost;
  final double credit;
  final double cash;
  final Country selectedCountry;

  const NewPurchaseState({
    required this.selectedCountry,
    this.purchasedTime,
    this.purchasedDate,
    this.activeIndex = 0,
    this.requestStatus = RequestStatus.initial,
    this.moduleStatus = RequestStatus.initial,
    this.selectedSupplier,
    this.invoiceNumber,
    this.purchaseCategory,
    this.selectedBeneficiary,
    this.beneficiaries = const <User>[],
    this.users = const <User>[],
    this.products = const <Product>[],
    this.suppliers = const <Supplier>[],
    this.paymentMethod = PaymentMethod.credit,
    this.cost = 0,
    this.credit = 0,
    this.cash = 0,
  });

  NewPurchaseState copyWith({
    DateTime? purchasedTime,
    DateTime? purchasedDate,
    int? activeIndex,
    RequestStatus? requestStatus,
    RequestStatus? moduleStatus,
    String? invoiceNumber,
    Supplier? selectedSupplier,
    bool clearInvoiceNumber = false,
    String? purchaseCategory,
    bool clearPurchaseCategory = false,
    List<User>? users,
    List<User>? beneficiaries,
    List<Product>? products,
    List<Supplier>? suppliers,
    PaymentMethod? paymentMethod,
    double? cost,
    double? credit,
    double? cash,
    List<String>? unvalidatedFields,
    Country? selectedCountry,
    User? selectedBeneficiary,
  }) =>
      NewPurchaseState(
        purchasedTime: purchasedTime ?? this.purchasedTime,
        purchasedDate: purchasedDate ?? this.purchasedDate,
        activeIndex: activeIndex ?? this.activeIndex,
        requestStatus: requestStatus ?? this.requestStatus,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        selectedSupplier: selectedSupplier ?? this.selectedSupplier,
        invoiceNumber:
            clearInvoiceNumber ? null : invoiceNumber ?? this.invoiceNumber,
        purchaseCategory: clearPurchaseCategory
            ? null
            : purchaseCategory ?? this.purchaseCategory,
        beneficiaries: beneficiaries ?? this.beneficiaries,
        users: users ?? this.users,
        products: products ?? this.products,
        suppliers: suppliers ?? this.suppliers,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        cost: cost ?? this.cost,
        credit: credit ?? this.credit,
        cash: cash ?? this.cash,
        selectedCountry: selectedCountry ?? this.selectedCountry,
        selectedBeneficiary: selectedBeneficiary ?? this.selectedBeneficiary,
      );

  @override
  List<Object?> get props => <Object?>[
        purchasedTime,
        purchasedDate,
        activeIndex,
        requestStatus,
        moduleStatus,
        selectedSupplier,
        invoiceNumber,
        purchaseCategory,
        selectedBeneficiary,
        beneficiaries,
        users,
        products,
        suppliers,
        paymentMethod,
        cost,
        credit,
        cash,
        paymentMethod,
        selectedCountry,
      ];
}
