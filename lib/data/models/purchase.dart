import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/supplier.dart';

class Purchase {
  final BigInt? id;
  final BigInt salonId;
  final BigInt creatorId;
  final BigInt forWhoId;
  final String? sourceInvoiceId;
  final bool isCreatorSpecialist;
  final bool isForSpecialist;

  final List<Product> products;
  final Supplier? supplier;
  final double totalPriceCredit;
  final double totalPriceCash;
  final double totalPrice;
  final double actualPrice;
  final double discount;
  final double totalTax;
  final double tax;
  final String paymentMethod;
  final BigInt localInvoiceId;
  final DateTime createdAt;
  final DateTime boughtAt;
  final bool isCanceled;
  final String? causeCancel;
  final String? categoryAr;
  final String? categoryEn;

  String? getCategoryName(String languageCode) =>
      languageCode == 'ar' ? categoryAr : categoryEn;

//<editor-fold desc="Data Methods">
  const Purchase({
    required this.salonId,
    required this.creatorId,
    required this.isCreatorSpecialist,
    required this.isForSpecialist,
    required this.forWhoId,
    required this.products,
    required this.totalPriceCredit,
    required this.totalPriceCash,
    required this.totalPrice,
    required this.actualPrice,
    required this.discount,
    required this.totalTax,
    required this.tax,
    required this.paymentMethod,
    required this.localInvoiceId,
    required this.createdAt,
    required this.boughtAt,
    required this.isCanceled,
    this.id,
    this.sourceInvoiceId,
    this.supplier,
    this.causeCancel,
    this.categoryAr,
    this.categoryEn,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          salonId == other.salonId &&
          creatorId == other.creatorId &&
          isCreatorSpecialist == other.isCreatorSpecialist &&
          isForSpecialist == other.isForSpecialist &&
          forWhoId == other.forWhoId &&
          sourceInvoiceId == other.sourceInvoiceId &&
          products == other.products &&
          supplier == other.supplier &&
          totalPriceCredit == other.totalPriceCredit &&
          totalPriceCash == other.totalPriceCash &&
          totalPrice == other.totalPrice &&
          actualPrice == other.actualPrice &&
          discount == other.discount &&
          totalTax == other.totalTax &&
          tax == other.tax &&
          paymentMethod == other.paymentMethod &&
          localInvoiceId == other.localInvoiceId &&
          createdAt == other.createdAt &&
          boughtAt == other.boughtAt &&
          isCanceled == other.isCanceled &&
          causeCancel == other.causeCancel &&
          categoryAr == other.categoryAr &&
          categoryEn == other.categoryEn);

  @override
  int get hashCode =>
      id.hashCode ^
      salonId.hashCode ^
      creatorId.hashCode ^
      isCreatorSpecialist.hashCode ^
      isForSpecialist.hashCode ^
      forWhoId.hashCode ^
      sourceInvoiceId.hashCode ^
      products.hashCode ^
      supplier.hashCode ^
      totalPriceCredit.hashCode ^
      totalPriceCash.hashCode ^
      totalPrice.hashCode ^
      actualPrice.hashCode ^
      discount.hashCode ^
      totalTax.hashCode ^
      tax.hashCode ^
      paymentMethod.hashCode ^
      localInvoiceId.hashCode ^
      createdAt.hashCode ^
      boughtAt.hashCode ^
      isCanceled.hashCode ^
      causeCancel.hashCode ^
      categoryAr.hashCode ^
      categoryEn.hashCode;

  @override
  String toString() =>
      'Purchase{ id: $id, salonId: $salonId, creatorId: $creatorId, isCreatorSpecialist: $isCreatorSpecialist, isForSpecialist: $isForSpecialist, forWhoId: $forWhoId, sourceInvoiceId: $sourceInvoiceId, products: $products, supplier: $supplier, totalPriceCredit: $totalPriceCredit, totalPriceCash: $totalPriceCash, totalPrice: $totalPrice, actualPrice: $actualPrice, discount: $discount, totalTax: $totalTax, tax: $tax, paymentMethod: $paymentMethod, localInvoiceId: $localInvoiceId, createdAt: $createdAt, boughtAt: $boughtAt, isCanceled: $isCanceled, causeCancel: $causeCancel, categoryAr: $categoryAr, categoryEn: $categoryEn,}';

  Purchase copyWith({
    BigInt? id,
    BigInt? salonId,
    BigInt? creatorId,
    BigInt? forWhoId,
    bool? isCreatorSpecialist,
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
    BigInt? localInvoiceId,
    DateTime? createdAt,
    DateTime? boughtAt,
    bool? isCanceled,
    String? causeCancel,
    String? categoryAr,
    String? categoryEn,
  }) =>
      Purchase(
        id: id ?? this.id,
        salonId: salonId ?? this.salonId,
        creatorId: creatorId ?? this.creatorId,
        isCreatorSpecialist: isCreatorSpecialist ?? this.isCreatorSpecialist,
        isForSpecialist: isForSpecialist ?? this.isForSpecialist,
        forWhoId: forWhoId ?? this.forWhoId,
        sourceInvoiceId: sourceInvoiceId ?? this.sourceInvoiceId,
        products: products ?? this.products,
        supplier: supplier ?? this.supplier,
        totalPriceCredit: totalPriceCredit ?? this.totalPriceCredit,
        totalPriceCash: totalPriceCash ?? this.totalPriceCash,
        totalPrice: totalPrice ?? this.totalPrice,
        actualPrice: actualPrice ?? this.actualPrice,
        discount: discount ?? this.discount,
        totalTax: totalTax ?? this.totalTax,
        tax: tax ?? this.tax,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        localInvoiceId: localInvoiceId ?? this.localInvoiceId,
        createdAt: createdAt ?? this.createdAt,
        boughtAt: boughtAt ?? this.boughtAt,
        isCanceled: isCanceled ?? this.isCanceled,
        causeCancel: causeCancel ?? this.causeCancel,
        categoryAr: categoryAr ?? this.categoryAr,
        categoryEn: categoryEn ?? this.categoryEn,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'salonId': salonId,
        'creatorId': creatorId,
        'isCreatorSpecialist': isCreatorSpecialist,
        'isForSpecialist': isForSpecialist,
        'forWhoId': forWhoId,
        'sourceInvoiceId': sourceInvoiceId,
        'products': products.map((Product? x) => x?.toJson()).toList(),
        'supplier': supplier?.toJson(),
        'totalPriceCredit': totalPriceCredit,
        'totalPriceCash': totalPriceCash,
        'totalPrice': totalPrice,
        'actualPrice': actualPrice,
        'discount': discount,
        'totalTax': totalTax,
        'tax': tax,
        'paymentMethod': paymentMethod,
        'localInvoiceId': localInvoiceId,
        'createdAt': createdAt,
        'boughtAt': boughtAt,
        'isCanceled': isCanceled,
        'causeCancel': causeCancel,
        'categoryAr': categoryAr,
        'categoryEn': categoryEn,
      };

  factory Purchase.fromMap(Map<String, dynamic> map) => Purchase(
        id: BigInt.parse(map['id']),
        salonId: BigInt.parse(map['salonId']),
        creatorId: BigInt.parse(map['creatorId']),
        forWhoId: BigInt.parse(map['forWhoId']),
        isCreatorSpecialist: map['isCreatorSpecialist'] as bool,
        isForSpecialist: map['isForSpecialist'] as bool,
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
        totalTax: map['totalTax'] as double,
        tax: map['tax'] as double,
        paymentMethod: map['paymentMethod'] as String,
        localInvoiceId: BigInt.parse(map['localInvoiceId']),
        createdAt: map['createdAt'].toDate(),
        boughtAt: map['boughtAt'].toDate(),
        isCanceled: map['isCanceled'] as bool,
        causeCancel: map['causeCancel'] as String?,
        categoryAr: map['categoryAr'] as String?,
        categoryEn: map['categoryEn'] as String?,
      );

//</editor-fold>
}
