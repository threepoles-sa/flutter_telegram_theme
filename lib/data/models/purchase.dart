import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/supplier.dart';
import 'package:salon_template/global.dart';

class Purchase {
  final String? id;

  // final String salonId;
  final String creatorId;
  final List<String> beneficiariesIds;
  final String? sourceInvoiceId;

  // final bool isCreatorSpecialist;
  // final bool isForSpecialist;

  final List<Product> products;
  final Supplier? supplier;
  final double totalPriceCredit;
  final double totalPriceCash;
  final double totalPrice;
  final double actualPrice;
  final double discount;

  // final double totalTax;
  // final double tax;
  final PaymentMethod paymentMethod;

  // final String localInvoiceId;
  final DateTime createdAt;
  final DateTime boughtAt;

  // final bool isCanceled;
  final String? causeCancel;
  final String? category;
  final ElementStatus status;

  // final String? categoryEn;

  // String? getCategoryName(String languageCode) =>
  //     languageCode == 'ar' ? category : categoryEn;

//<editor-fold desc="Data Methods">
  const Purchase({
    // required this.salonId,
    required this.creatorId,
    // required this.isCreatorSpecialist,
    // required this.isForSpecialist,
    required this.beneficiariesIds,
    required this.products,
    required this.totalPriceCredit,
    required this.totalPriceCash,
    required this.totalPrice,
    required this.actualPrice,
    required this.discount,
    // required this.totalTax,
    // required this.tax,
    required this.paymentMethod,
    // required this.localInvoiceId,
    required this.createdAt,
    required this.boughtAt,
    // required this.isCanceled,
    this.id,
    this.sourceInvoiceId,
    this.supplier,
    this.causeCancel,
    this.category,
    // this.categoryEn,
    this.status = ElementStatus.active,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          // salonId == other.salonId &&
          creatorId == other.creatorId &&
          // isCreatorSpecialist == other.isCreatorSpecialist &&
          // isForSpecialist == other.isForSpecialist &&
          beneficiariesIds == other.beneficiariesIds &&
          sourceInvoiceId == other.sourceInvoiceId &&
          products == other.products &&
          supplier == other.supplier &&
          totalPriceCredit == other.totalPriceCredit &&
          totalPriceCash == other.totalPriceCash &&
          totalPrice == other.totalPrice &&
          actualPrice == other.actualPrice &&
          discount == other.discount &&
          // totalTax == other.totalTax &&
          // tax == other.tax &&
          paymentMethod == other.paymentMethod &&
          // localInvoiceId == other.localInvoiceId &&
          createdAt == other.createdAt &&
          boughtAt == other.boughtAt &&
          causeCancel == other.causeCancel &&
          category == other.category &&
          // && categoryEn == other.categoryEn
          status == other.status);

  @override
  int get hashCode =>
      id.hashCode ^
      salonId.hashCode ^
      creatorId.hashCode ^
      // isCreatorSpecialist.hashCode ^
      // isForSpecialist.hashCode ^
      beneficiariesIds.hashCode ^
      sourceInvoiceId.hashCode ^
      products.hashCode ^
      supplier.hashCode ^
      totalPriceCredit.hashCode ^
      totalPriceCash.hashCode ^
      totalPrice.hashCode ^
      actualPrice.hashCode ^
      discount.hashCode ^
      // totalTax.hashCode ^
      // tax.hashCode ^
      paymentMethod.hashCode ^
      // localInvoiceId.hashCode ^
      createdAt.hashCode ^
      boughtAt.hashCode ^
      causeCancel.hashCode ^
      category.hashCode ^
      status.hashCode
      // ^ categoryEn.hashCode
      ;

  Purchase copyWith({
    String? id,
    String? salonId,
    String? creatorId,
    List<String>? beneficiariesIds,
    // bool? isCreatorSpecialist,
    bool? isForSpecialist,
    String? sourceInvoiceId,
    List<Product>? products,
    Supplier? supplier,
    double? totalPriceCredit,
    double? totalPriceCash,
    double? totalPrice,
    double? actualPrice,
    double? discount,
    double? totalTax,
    double? tax,
    PaymentMethod? paymentMethod,
    String? localInvoiceId,
    DateTime? createdAt,
    DateTime? boughtAt,
    String? causeCancel,
    String? category,
    ElementStatus? status,
  }) =>
      Purchase(
        id: id ?? this.id,
        // salonId: salonId ?? this.salonId,
        creatorId: creatorId ?? this.creatorId,
        // isCreatorSpecialist: isCreatorSpecialist ?? this.isCreatorSpecialist,
        // isForSpecialist: isForSpecialist ?? this.isForSpecialist,
        beneficiariesIds: beneficiariesIds ?? this.beneficiariesIds,
        sourceInvoiceId: sourceInvoiceId ?? this.sourceInvoiceId,
        products: products ?? this.products,
        supplier: supplier ?? this.supplier,
        totalPriceCredit: totalPriceCredit ?? this.totalPriceCredit,
        totalPriceCash: totalPriceCash ?? this.totalPriceCash,
        totalPrice: totalPrice ?? this.totalPrice,
        actualPrice: actualPrice ?? this.actualPrice,
        discount: discount ?? this.discount,
        // totalTax: totalTax ?? this.totalTax,
        // tax: tax ?? this.tax,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        // localInvoiceId: localInvoiceId ?? this.localInvoiceId,
        createdAt: createdAt ?? this.createdAt,
        boughtAt: boughtAt ?? this.boughtAt,
        causeCancel: causeCancel ?? this.causeCancel,
        category: category ?? this.category,
        // categoryEn: categoryEn ?? this.categoryEn,
        status: status ?? this.status,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'salonId': salonId,
        'creatorId': creatorId,
        'forWhoId': beneficiariesIds,
        'sourceInvoiceId': sourceInvoiceId,
        'products': products,
        'supplier': supplier?.toJson(),
        'totalPriceCredit': totalPriceCredit,
        'totalPriceCash': totalPriceCash,
        'totalPrice': totalPrice,
        'actualPrice': actualPrice,
        'discount': discount,
        'paymentMethod': paymentMethod.name,
        'createdAt': createdAt.toString(),
        'boughtAt': boughtAt.toString(),
        'causeCancel': causeCancel,
        'category': category,
        'status': status.name,
      };

  factory Purchase.fromMap(Map<String, dynamic> map) {
    logger.i('Purchase.fromMap: $map');
    return Purchase(
      id: map['id'],
      // salonId: map['salonId'],
      creatorId: map['creatorId'],
      beneficiariesIds: List<String>.from(map['forWhoId']),
      sourceInvoiceId: map['sourceInvoiceId'] as String?,
      products: map['products'] != null
          ? List<Product>.from(
              map['products'].map((x) => Product.fromJson(x)),
            )
          : <Product>[],
      supplier:
          map['supplier'] != null ? Supplier.fromJson(map['supplier']) : null,
      totalPriceCredit: map['totalPriceCredit']?.toDouble() ?? 0,
      totalPriceCash: map['totalPriceCash']?.toDouble() ?? 0,
      totalPrice: map['totalPrice']?.toDouble() ?? 0,
      actualPrice: map['actualPrice']?.toDouble() ?? 0,
      discount: map['discount']?.toDouble() ?? 0,
      paymentMethod: PaymentMethod.fromString(map['paymentMethod']),
      createdAt: DateTime.tryParse(map['createdAt']) ?? DateTime.now(),
      boughtAt: DateTime.tryParse(map['boughtAt']) ?? DateTime.now(),
      causeCancel: map['causeCancel'] as String?,
      category: map['category'] as String?,
      // categoryEn: map['categoryEn'] as String?,
      status: ElementStatus.fromString(map['status']),
    );
  }

  factory Purchase.fromResponse(Map<String, dynamic> map) {
    final Map<String, dynamic> purchaseAttributes = map['attributes'];

    return Purchase(
      id: map['id'],
      creatorId: purchaseAttributes['creator_id'] ?? '',
      beneficiariesIds:
          List<String>.from(purchaseAttributes['for_who_id'] ?? []),
      sourceInvoiceId: purchaseAttributes['source_invoice_id'] ?? '',
      products: List<Product>.from(
          purchaseAttributes['products'].map((x) => Product.fromResponse(x))),
      supplier: purchaseAttributes['supplier'] == null
          ? null
          : Supplier.fromResponse(purchaseAttributes['supplier']),
      // totalPriceCredit: purchaseAttributes['total_price_credit'],
      // totalPriceCash: purchaseAttributes['total_price_cash'],
      // totalPrice: purchaseAttributes['total_price'],
      // actualPrice: purchaseAttributes['actual_price'],
      // discount: purchaseAttributes['discount'],
      totalPriceCredit: double.tryParse(
            purchaseAttributes['CardPaymentTotal']?.toString() ?? '0.0',
          ) ??
          0.0,
      totalPriceCash: double.tryParse(
            purchaseAttributes['CashPaymentTotal']?.toString() ?? '0.0',
          ) ??
          0.0,
      totalPrice: double.tryParse(
            purchaseAttributes['amount']?.toString() ?? '0.0',
          ) ??
          0.0,
      actualPrice: double.tryParse(
            purchaseAttributes['total']?.toString() ?? '0.0',
          ) ??
          0.0,
      discount: double.tryParse(
            purchaseAttributes['discount_amount']?.toString() ?? '0.0',
          ) ??
          0.0,
      paymentMethod:
          PaymentMethod.fromString(purchaseAttributes['payment_method']??'cash'),
      createdAt:
          DateTime.tryParse(purchaseAttributes['createdAt']) ?? DateTime.now(),
      boughtAt:
          DateTime.tryParse(purchaseAttributes['updatedAt']) ?? DateTime.now(),
      causeCancel: purchaseAttributes['cause_cancel'],
      category: purchaseAttributes['category'],
      status: ElementStatus.fromString(purchaseAttributes['status']),
    );
  }

//</editor-fold>
}
