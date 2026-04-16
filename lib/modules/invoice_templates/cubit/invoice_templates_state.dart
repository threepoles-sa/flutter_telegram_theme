part of 'invoice_templates_cubit.dart';

class InvoiceTemplatesState extends Equatable {
  final RequestStatus status;
  final RequestStatus generationStatus;
  final RequestStatus saveStatus;
  final SalonAttribute? salonInvoiceConfig;
  final String? errorMessage;
  final String? successMessage;
  final List<InvoiceTemplate> exampleTemplates;
  final Map<String, Uint8List> templatePreviews;
  final Map<String, Uint8List> templateMiniPreviews;
  final InvoiceData? exampleInvoiceData;
  final String? exampleTemplateAssetPath;
  final Uint8List? examplePdfBytes;
  final Uint8List? examplePreviewImageBytes;
  final List<String> exampleTemplateUrls;

  String? get selectedTemplateFamilyId {
    final String? templateId = salonInvoiceConfig?.attributeValue;
    if (templateId == null) {
      return null;
    }

    return InvoiceTemplateType.fromId(templateId).familyId;
  }

  InvoiceTemplate? get selectedTemplate {
    final String? familyId = selectedTemplateFamilyId;
    if (familyId == null) {
      return null;
    }

    final List<InvoiceTemplate> matches = exampleTemplates
        .where((InvoiceTemplate template) => template.id == familyId)
        .toList(growable: false);
    return matches.isNotEmpty ? matches.first : null;
  }

  bool get hasExampleTemplate =>
      exampleTemplates.isNotEmpty && exampleInvoiceData != null;

  bool get hasPreview => examplePreviewImageBytes != null;

  const InvoiceTemplatesState({
    this.status = RequestStatus.initial,
    this.generationStatus = RequestStatus.initial,
    this.saveStatus = RequestStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.exampleTemplates = const <InvoiceTemplate>[],
    this.templatePreviews = const <String, Uint8List>{},
    this.templateMiniPreviews = const <String, Uint8List>{},
    this.exampleInvoiceData,
    this.exampleTemplateAssetPath,
    this.examplePdfBytes,
    this.examplePreviewImageBytes,
    this.exampleTemplateUrls = const <String>[],
    this.salonInvoiceConfig,
  });

  InvoiceTemplatesState copyWith({
    RequestStatus? status,
    RequestStatus? generationStatus,
    RequestStatus? saveStatus,
    String? errorMessage,
    String? successMessage,
    bool clearErrorMessage = false,
    bool clearSuccessMessage = false,
    List<InvoiceTemplate>? exampleTemplates,
    Map<String, Uint8List>? templatePreviews,
    Map<String, Uint8List>? templateMiniPreviews,
    InvoiceData? exampleInvoiceData,
    String? exampleTemplateAssetPath,
    Uint8List? examplePdfBytes,
    Uint8List? examplePreviewImageBytes,
    List<String>? exampleTemplateUrls,
    SalonAttribute? salonInvoiceConfig,
  }) => InvoiceTemplatesState(
    status: status ?? this.status,
    generationStatus: generationStatus ?? this.generationStatus,
    saveStatus: saveStatus ?? this.saveStatus,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    successMessage: clearSuccessMessage
        ? null
        : successMessage ?? this.successMessage,
    exampleTemplates: exampleTemplates ?? this.exampleTemplates,
    templatePreviews: templatePreviews ?? this.templatePreviews,
    templateMiniPreviews: templateMiniPreviews ?? this.templateMiniPreviews,
    exampleInvoiceData: exampleInvoiceData ?? this.exampleInvoiceData,
    exampleTemplateAssetPath:
        exampleTemplateAssetPath ?? this.exampleTemplateAssetPath,
    examplePdfBytes: examplePdfBytes ?? this.examplePdfBytes,
    examplePreviewImageBytes:
        examplePreviewImageBytes ?? this.examplePreviewImageBytes,
    exampleTemplateUrls: exampleTemplateUrls ?? this.exampleTemplateUrls,
    salonInvoiceConfig: salonInvoiceConfig ?? this.salonInvoiceConfig,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    generationStatus,
    saveStatus,
    errorMessage,
    successMessage,
    exampleTemplates,
    templatePreviews,
    templateMiniPreviews,
    exampleInvoiceData,
    exampleTemplateAssetPath,
    examplePdfBytes,
    examplePreviewImageBytes,
    exampleTemplateUrls,
    salonInvoiceConfig,
  ];
}
