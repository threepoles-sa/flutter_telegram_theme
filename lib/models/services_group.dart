import 'service.dart';

class ServicesGroup {
  final String? id;
  String nameEn;
  String nameAr;
  double price;
  bool enable;
  final List<Service> services;

  ServicesGroup(
      {this.id,
      required this.nameEn,
      required this.nameAr,
      required this.price,
      required this.enable,
      required this.services});

  String getServicesGroupName(String local) {
    return local == 'ar'
        ? nameAr.isNotEmpty
            ? nameAr
            : nameEn
        : nameEn.isNotEmpty
            ? nameEn
            : nameAr;
  }

  ServicesGroup copyWith({
    String? id,
    String? nameEn,
    String? nameAr,
    double? price,
    bool? enable,
    List<Service>? services,
  }) =>
      ServicesGroup(
          id: id ?? this.id,
          nameEn: nameEn ?? this.nameEn,
          nameAr: nameAr ?? this.nameAr,
          price: price ?? this.price,
          enable: enable ?? this.enable,
          services: services ?? this.services);

  double getTime() {
    double value = 0;
    for (var service in services) {
      value += service.time;
    }
    return value;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_ar': nameAr,
      'price': price,
      'enable': enable,
      'services': services.map((x) => x.toMap()).toList(),
    };
  }

  factory ServicesGroup.fromMap(
    Map<String, dynamic> map,
  ) =>
      ServicesGroup(
        id: map['id'] ?? '',
        nameEn: map['name_en'] ?? '',
        nameAr: map['name_ar'] ?? '',
        price: map['price'].toDouble() ?? 0.0,
        enable: map['enable'] ?? true,
        services:
            List<Service>.from(map['services']?.map((x) => Service.fromMap(x))),
      );

  @override
  String toString() {
    return 'ServicesGroup{id: $id, nameEn: $nameEn, nameAr: $nameAr, price: $price, enable: $enable, services: $services}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ServicesGroup &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nameEn == other.nameEn &&
          nameAr == other.nameAr &&
          price == other.price &&
          enable == other.enable;

  // services == other.services;

  @override
  int get hashCode =>
      id.hashCode ^
      nameEn.hashCode ^
      nameAr.hashCode ^
      price.hashCode ^
      enable.hashCode ^
      services.hashCode;
}
