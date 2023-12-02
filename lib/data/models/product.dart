class Product {
  final String arName;
  final String enName;
  final String description;
  final double cost;
  final double totalCost;
  final int quantity;

  String name(String languageCode) => languageCode == 'ar' ? arName : enName;

//<editor-fold desc="Data Methods">
  const Product({
    required this.arName,
    required this.enName,
    required this.description,
    required this.cost,
    required this.totalCost,
    required this.quantity,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          runtimeType == other.runtimeType &&
          arName == other.arName &&
          enName == other.enName &&
          description == other.description &&
          cost == other.cost &&
          totalCost == other.totalCost &&
          quantity == other.quantity);

  @override
  int get hashCode =>
      arName.hashCode ^
      enName.hashCode ^
      description.hashCode ^
      cost.hashCode ^
      totalCost.hashCode ^
      quantity.hashCode;

  @override
  String toString() =>
      'Product{ arName: $arName, enName: $enName, description: $description, cost: $cost, totalCost: $totalCost, quantity: $quantity,}';

  Product copyWith({
    String? arName,
    String? enName,
    String? description,
    double? cost,
    double? totalCost,
    int? quantity,
  }) =>
      Product(
        arName: arName ?? this.arName,
        enName: enName ?? this.enName,
        description: description ?? this.description,
        cost: cost ?? this.cost,
        totalCost: totalCost ?? this.totalCost,
        quantity: quantity ?? this.quantity,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'arName': arName,
        'enName': enName,
        'description': description,
        'cost': cost,
        'totalCost': totalCost,
        'quantity': quantity,
      };

  factory Product.fromMap(Map<String, dynamic> map) => Product(
        arName: map['arName'] as String,
        enName: map['enName'] as String,
        description: map['description'] as String,
        cost: map['cost'] as double,
        totalCost: map['totalCost'] as double,
        quantity: map['quantity'] as int,
      );

//</editor-fold>
}
