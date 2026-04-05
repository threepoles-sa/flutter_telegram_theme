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
}
