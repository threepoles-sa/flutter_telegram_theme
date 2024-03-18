import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/supplier.dart';

class Purchase {
  final String? id;
  final String salonId;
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
  final String paymentMethod;

  // final String localInvoiceId;
  final DateTime createdAt;
  final DateTime boughtAt;
  final bool isCanceled;
  final String? causeCancel;
  final String? category;

  // final String? categoryEn;

  // String? getCategoryName(String languageCode) =>
  //     languageCode == 'ar' ? category : categoryEn;

//<editor-fold desc="Data Methods">
  const Purchase({
    required this.salonId,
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
    required this.isCanceled,
    this.id,
    this.sourceInvoiceId,
    this.supplier,
    this.causeCancel,
    this.category,
    // this.categoryEn,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          salonId == other.salonId &&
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
          isCanceled == other.isCanceled &&
          causeCancel == other.causeCancel &&
          category == other.category
      // && categoryEn == other.categoryEn
      );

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
      isCanceled.hashCode ^
      causeCancel.hashCode ^
      category.hashCode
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
    String? paymentMethod,
    String? localInvoiceId,
    DateTime? createdAt,
    DateTime? boughtAt,
    bool? isCanceled,
    String? causeCancel,
    String? category,
  }) =>
      Purchase(
        id: id ?? this.id,
        salonId: salonId ?? this.salonId,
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
        isCanceled: isCanceled ?? this.isCanceled,
        causeCancel: causeCancel ?? this.causeCancel,
        category: category ?? this.category,
        // categoryEn: categoryEn ?? this.categoryEn,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'salonId': salonId,
        'creatorId': creatorId,
        // 'isCreatorSpecialist': isCreatorSpecialist,
        // 'isForSpecialist': isForSpecialist,
        'forWhoId': beneficiariesIds,
        'sourceInvoiceId': sourceInvoiceId,
        'products': products.map((Product? x) => x?.toJson()).toList(),
        'supplier': supplier?.toJson(),
        'totalPriceCredit': totalPriceCredit,
        'totalPriceCash': totalPriceCash,
        'totalPrice': totalPrice,
        'actualPrice': actualPrice,
        'discount': discount,
        // 'totalTax': totalTax,
        // 'tax': tax,
        'paymentMethod': paymentMethod,
        // 'localInvoiceId': localInvoiceId,
        'createdAt': createdAt,
        'boughtAt': boughtAt,
        'isCanceled': isCanceled,
        'causeCancel': causeCancel,
        'categoryAr': category,
        // 'categoryEn': categoryEn,
      };

  factory Purchase.fromMap(Map<String, dynamic> map) => Purchase(
        id: map['id'],
        salonId: map['salonId'],
        creatorId: map['creatorId'],
        beneficiariesIds: map['forWhoId'],
        // isCreatorSpecialist: map['isCreatorSpecialist'] as bool,
        // isForSpecialist: map['isForSpecialist'] as bool,
        sourceInvoiceId: map['sourceInvoiceId'] as String?,
        products: List<Product>.from(
          map['products']?.map((x) => Product.fromJson(x)),
        ),
        supplier:
            map['supplier'] != null ? Supplier.fromJson(map['supplier']) : null,
        totalPriceCredit: map['totalPriceCredit'] as double,
        totalPriceCash: map['totalPriceCash'] as double,
        totalPrice: map['totalPrice'] as double,
        actualPrice: map['actualPrice'] as double,
        discount: map['discount'] as double,
        // totalTax: map['totalTax'] as double,
        // tax: map['tax'] as double,
        paymentMethod: map['paymentMethod'] as String,
        // localInvoiceId: map['localInvoiceId'],
        createdAt: map['createdAt'].toDate(),
        boughtAt: map['boughtAt'].toDate(),
        isCanceled: map['isCanceled'] as bool,
        causeCancel: map['causeCancel'] as String?,
        category: map['categoryAr'] as String?,
        // categoryEn: map['categoryEn'] as String?,
      );

//</editor-fold>
}
