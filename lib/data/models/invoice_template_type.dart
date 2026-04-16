import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:salon_template/data/repositories/appearance_repository.dart';
import 'package:salon_template/modules/invoice_templates/models/invoice_template.dart';

enum InvoiceTemplateType {
  /// The default invoice template.
  invoiceTemplate(
    'invoice_template',
    'assets/invoice_templates/invoice_template.json',
    'assets/invoice_templates/invoice_template_v1_mini.json',
  ),
  invoiceTemplateMini(
    'invoice_template_mini',
    'assets/invoice_templates/invoice_template_v1_mini.json',
    'assets/invoice_templates/invoice_template_v1_mini.json',
  ),
  invoiceTemplateV2(
    'invoice_template_v2',
    'assets/invoice_templates/invoice_template_v2.json',
    'assets/invoice_templates/invoice_template_v1_mini.json',
  );
  // invoiceTemplateV3(
  //   'invoice_template_v3',
  //   'assets/invoice_templates/invoice_template_v3.json',
  //   'assets/invoice_templates/invoice_template_v1_mini.json',
  // )

  static const List<InvoiceTemplateType> familyVariants = <InvoiceTemplateType>[
    InvoiceTemplateType.invoiceTemplate,
    InvoiceTemplateType.invoiceTemplateV2,
    // InvoiceTemplateType.invoiceTemplateV3,
  ];

  const InvoiceTemplateType(this.id, this.assetPath, this.miniAssetPath);

  final String id;
  final String assetPath;
  final String miniAssetPath;

  bool get isMini => this == InvoiceTemplateType.invoiceTemplateMini;

  InvoiceTemplateType get mainVariant => switch (this) {
    InvoiceTemplateType.invoiceTemplateMini =>
      InvoiceTemplateType.invoiceTemplate,
    _ => this,
  };

  String get familyId => mainVariant.id;

  String get familyAssetPath => mainVariant.assetPath;

  String get familyMiniAssetPath => mainVariant.miniAssetPath;

  static InvoiceTemplateType fromId(String? id) {
    switch (id) {
      case 'invoice_template_v2':
        return InvoiceTemplateType.invoiceTemplateV2;
      case 'invoice_template_v2_mini':
        return InvoiceTemplateType.invoiceTemplateV2;
      // case 'invoice_template_v3_mini':
      //   return InvoiceTemplateType.invoiceTemplateV3;
      // case 'invoice_template_v3':
      //   return InvoiceTemplateType.invoiceTemplateV3;
      case 'invoice_template_mini':
        return InvoiceTemplateType.invoiceTemplateMini;
      case 'invoice_template':
      default:
        return InvoiceTemplateType.invoiceTemplate;
    }
  }

  String path({bool mini = false}) =>
      mini ? familyMiniAssetPath : familyAssetPath;

  /// Loads the [InvoiceTemplate] JSON for this template type from the bundle.
  Future<InvoiceTemplate> load({bool mini = false}) async {
    final String raw = await rootBundle.loadString(path(mini: mini));
    return InvoiceTemplate.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Fetches the salon's saved appearance settings, resolves the selected
  /// [InvoiceTemplateType], and returns the loaded [InvoiceTemplate].
  /// Falls back to [InvoiceTemplateType.invoiceTemplate] if nothing is saved
  /// or if any error occurs.
  static Future<InvoiceTemplate> loadSelectedTemplate() async {
    try {
      final result = await AppearanceRepository().getAppearanceSettings();
      final templateId = result.fold(
        (_) => null,
        (s) => s.invoiceTemplate?.attributeValue,
      );
      final type = InvoiceTemplateType.fromId(templateId);
      return type.load();
    } catch (_) {
      return InvoiceTemplateType.invoiceTemplate.load();
    }
  }
}
