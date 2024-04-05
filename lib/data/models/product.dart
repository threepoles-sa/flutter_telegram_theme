import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/product.freezed.dart';

part 'product.g.dart';

@freezed
class Product with _$Product {
  const factory Product({
    required String name,
    required double cost,
    required double totalCost,
    required int quantity,
    String? category,
  }) = _Product;

  const Product._();

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);

  factory Product.fromResponse(Map<String, dynamic> map) {
    final double cost = double.tryParse(map['price'].toString()) ?? 0;
    final int quantity = int.tryParse(map['quantity'].toString()) ?? 0;

    return Product(
      name: map['product_name'].toString(),
      category: map['product_type'].toString(),
      cost: cost,
      quantity: quantity,
      totalCost: cost * quantity,
    );
  }
}
