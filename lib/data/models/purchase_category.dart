import 'package:flutter/material.dart';

class PurchaseCategory {
  final String arName;
  final String enName;
  final IconData icon;

  String name(String languageCode) => languageCode == 'ar' ? arName : enName;

  const PurchaseCategory({
    required this.arName,
    required this.enName,
    required this.icon,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseCategory &&
          runtimeType == other.runtimeType &&
          arName == other.arName &&
          enName == other.enName &&
          icon == other.icon);

  @override
  int get hashCode => arName.hashCode ^ enName.hashCode ^ icon.hashCode;

  @override
  String toString() =>
      'PurchaseInvoiceCategory{ arName: $arName, enName: $enName, icon: $icon,}';

  PurchaseCategory copyWith({
    String? arName,
    String? enName,
    IconData? icon,
  }) =>
      PurchaseCategory(
        arName: arName ?? this.arName,
        enName: enName ?? this.enName,
        icon: icon ?? this.icon,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'arName': arName,
        'enName': enName,
        'icon': icon,
      };

  factory PurchaseCategory.fromMap(Map<String, dynamic> map) =>
      PurchaseCategory(
        arName: map['arName'] as String,
        enName: map['enName'] as String,
        icon: IconData(map['icon'], fontFamily: 'MaterialIcons'),
      );
}
