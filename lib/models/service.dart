import 'dart:convert';

class Service {
  final String id;
  String name;
  String? nameAr;
  String? nameEn;
  double time;
  double price;
  bool isAvailable;

  Service({
    required this.id,
    required this.name,
    this.nameAr,
    this.nameEn,
    required this.time,
    required this.price,
    required this.isAvailable,
  });

  Service copyWith({
    String? id,
    String? name,
    String? nameAr,
    String? nameEn,
    double? time,
    double? price,
    bool? isAvailable,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      time: time ?? this.time,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      'name_en': nameEn,
      'time': time,
      'price': price,
      'is_available': isAvailable,
    };
  }


  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      nameAr: map['name_ar'] ?? '',
      nameEn: map['name_en'] ?? '',
      time: double.tryParse(map['time'].toString()) ?? 0.0,
      price: double.tryParse(map['price'].toString()) ?? 0.0,
      isAvailable: map['is_available'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'price': price,
      'time': time,
      'name': name,
      'name_ar': nameAr,
      'name_en': nameEn,
      'isAvailable': isAvailable,
    };
  }

  factory Service.fromJson(String source) =>
      Service.fromMap(json.decode(source));

  bool isBelongTo(List<Service> servicesList) {
    return servicesList.any((element) => element.id == id);
  }

  String getTranslatedName(String local) {
    return local == 'ar' ? nameAr ?? name : nameEn ?? name;
  }

  @override
  String toString() {
    return 'Service{id: $id, name: $name, nameAr: $nameAr, nameEn: $nameEn, time: $time, price: $price, isAvailable: $isAvailable}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Service &&
        other.id == id &&
        other.name == name &&
        other.nameAr == nameAr &&
        other.nameEn == nameEn &&
        other.time == time &&
        other.price == price &&
        other.isAvailable == isAvailable;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        nameAr.hashCode ^
        nameEn.hashCode ^
        time.hashCode ^
        price.hashCode ^
        isAvailable.hashCode;
  }
}
