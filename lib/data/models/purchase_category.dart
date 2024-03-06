import 'package:flutter/material.dart';

class PurchaseCategory {
  final String name;
  final IconData icon;

  const PurchaseCategory({
    required this.name,
    required this.icon,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseCategory &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          icon == other.icon);

  @override
  int get hashCode => name.hashCode ^ icon.hashCode;

  @override
  String toString() => 'PurchaseInvoiceCategory{ arName: $name, icon: $icon,}';

  PurchaseCategory copyWith({
    String? name,
    IconData? icon,
  }) =>
      PurchaseCategory(
        name: name ?? this.name,
        icon: icon ?? this.icon,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'name': name,
        'icon': icon,
      };

  factory PurchaseCategory.fromMap(Map<String, dynamic> map) =>
      PurchaseCategory(
        name: map['name'],
        icon: IconData(map['icon'], fontFamily: 'MaterialIcons'),
      );
}
