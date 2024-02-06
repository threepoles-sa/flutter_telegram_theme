abstract class AbstractService {
  final BigInt id;
  String nameEn;
  String nameAr;
  double price;
  bool enabled;
  bool deleted;
  int orderCount;
  int order;
  String? imgUrl;
  String? description;

  AbstractService({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.price,
    required this.orderCount,
    this.enabled = true,
    this.deleted = false,
    this.order = -1, // -1 means unordered
    this.imgUrl,
    this.description,
  });

  String getName(String languageLocale) => languageLocale == 'ar'
      ? nameAr.isNotEmpty
          ? nameAr
          : nameEn
      : nameEn.isNotEmpty
          ? nameEn
          : nameAr;

  Map<String, dynamic> toMap();
}
