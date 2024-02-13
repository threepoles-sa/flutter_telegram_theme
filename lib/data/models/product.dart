import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/product.freezed.dart';

part 'product.g.dart';

@freezed
class Product with _$Product {
  const factory Product({
    required String arName,
    required String enName,
    required String description,
    required double cost,
    required double totalCost,
    required int quantity,
    String? category,
  }) = _Product;

  const Product._();

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);

  String name(String languageCode) => languageCode == 'ar' ? arName : enName;
}
