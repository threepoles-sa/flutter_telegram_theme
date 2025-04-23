abstract class AbstractService {
  final String id;

  String name;
  double price;
  bool isActive;
  bool deleted;
  int orderCount;
  int order;
  String? imgUrl;
  String? description;

  AbstractService({
    required this.id,
    // required this.nameEn,
    required this.name,
    required this.price,
    required this.orderCount,
    this.isActive = true,
    this.deleted = false,
    this.order = -1, // -1 means unordered
    this.imgUrl,
    this.description,
  });

  Map<String, dynamic> toMap();
}
