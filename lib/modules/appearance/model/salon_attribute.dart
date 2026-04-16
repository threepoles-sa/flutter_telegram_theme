import 'dart:ui';

import 'package:equatable/equatable.dart';

class SalonAttribute extends Equatable {
  const SalonAttribute({
    required this.attributeName,
    required this.attributeValue,
    this.id,
  });
  final String? id;
  final String attributeName;
  final String attributeValue;

  static const String logoKey = 'logo';
  static const String galleryKey = 'gallery';
  static const String slugKey = 'slug';
  static const String primaryColorKey = 'salon_primary_color';
  static const String googlePlaceIdKey = 'google_place_id';
  static const String invoiceTemplateIdKey = 'invoice_template_id-test2';

  static String colorToHex(Color color) =>
      '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  factory SalonAttribute.fromJson(Map<String, dynamic> json) => SalonAttribute(
    id: json['id']?.toString(),
    attributeName: json['attribute_name'] as String? ?? '',
    attributeValue: json['attribute_value'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    if (id != null) 'id': id,
    'attribute_name': attributeName,
    'attribute_value': attributeValue,
  };

  Map<String, dynamic> toRequestJson() => <String, dynamic>{
    'attribute_name': attributeName,
    'attribute_value': attributeValue,
  };

  SalonAttribute copyWith({
    String? id,
    String? attributeName,
    String? attributeValue,
  }) => SalonAttribute(
    id: id ?? this.id,
    attributeName: attributeName ?? this.attributeName,
    attributeValue: attributeValue ?? this.attributeValue,
  );

  @override
  List<Object?> get props => <Object?>[id, attributeName, attributeValue];
}

extension SalonAttributeListX on List<SalonAttribute> {
  SalonAttribute? get logo => where(
    (SalonAttribute attr) => attr.attributeName == SalonAttribute.logoKey,
  ).firstOrNull;

  List<SalonAttribute> get gallery => where(
    (SalonAttribute attr) => attr.attributeName == SalonAttribute.galleryKey,
  ).toList();

  SalonAttribute? get slug => where(
    (SalonAttribute attr) => attr.attributeName == SalonAttribute.slugKey,
  ).firstOrNull;

  SalonAttribute? get primaryColor => where(
    (SalonAttribute attr) =>
        attr.attributeName == SalonAttribute.primaryColorKey,
  ).firstOrNull;

  SalonAttribute? get invoiceTemplateId => where(
    (SalonAttribute attr) =>
        attr.attributeName == SalonAttribute.invoiceTemplateIdKey,
  ).firstOrNull;
}
