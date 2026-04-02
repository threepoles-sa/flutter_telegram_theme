enum InvoiceTemplateType {
  /// The default invoice template.
  invoiceTemplate(
    'invoice_template',
    'assets/invoice_templates/invoice_template.json',
  ),
  invoiceTemplateV2(
    'invoice_template_v2',
    'assets/invoice_templates/invoice_template_v2.json',
  ),
  invoiceTemplateV3(
    'invoice_template_v3',
    'assets/invoice_templates/invoice_template_v3.json',
  );

  const InvoiceTemplateType(this.id, this.assetPath);

  final String id;
  final String assetPath;

  static InvoiceTemplateType fromId(String? id) {
    switch (id) {
      case 'invoice_template_v2':
        return InvoiceTemplateType.invoiceTemplateV2;
      case 'invoice_template_v3':
        return InvoiceTemplateType.invoiceTemplateV3;
      case 'invoice_template':
      default:
        return InvoiceTemplateType.invoiceTemplate;
    }
  }
}
