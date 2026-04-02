part of 'invoice_templates_cubit.dart';

class InvoiceTemplatesState extends Equatable {
  final RequestStatus status;
  final RequestStatus generationStatus;
  final RequestStatus saveStatus;
  final AppearanceSettings? appearanceSettings;
  final String? errorMessage;
  final List<InvoiceTemplate> exampleTemplates;
  final Map<String, Uint8List> templatePreviews;
  final InvoiceData? exampleInvoiceData;
  final String? exampleTemplateAssetPath;
  final Uint8List? examplePdfBytes;
  final Uint8List? examplePreviewImageBytes;
  final List<String> exampleTemplateUrls;
  final String? selectedTemplateId;

  InvoiceTemplate? get selectedTemplate {
    if (selectedTemplateId == null) return null;
    final List<InvoiceTemplate> matches = exampleTemplates
        .where((InvoiceTemplate template) => template.id == selectedTemplateId)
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
    this.exampleTemplates = const <InvoiceTemplate>[],
    this.templatePreviews = const <String, Uint8List>{},
    this.exampleInvoiceData,
    this.exampleTemplateAssetPath,
    this.examplePdfBytes,
    this.examplePreviewImageBytes,
    this.exampleTemplateUrls = const <String>[],
    this.selectedTemplateId,
    this.appearanceSettings,
  });

  InvoiceTemplatesState copyWith({
    RequestStatus? status,
    RequestStatus? generationStatus,
    RequestStatus? saveStatus,
    String? errorMessage,
    bool clearErrorMessage = false,
    List<InvoiceTemplate>? exampleTemplates,
    Map<String, Uint8List>? templatePreviews,
    InvoiceData? exampleInvoiceData,
    String? exampleTemplateAssetPath,
    Uint8List? examplePdfBytes,
    Uint8List? examplePreviewImageBytes,
    List<String>? exampleTemplateUrls,
    String? selectedTemplateId,
    AppearanceSettings? appearanceSettings,
  }) => InvoiceTemplatesState(
    status: status ?? this.status,
    generationStatus: generationStatus ?? this.generationStatus,
    saveStatus: saveStatus ?? this.saveStatus,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    exampleTemplates: exampleTemplates ?? this.exampleTemplates,
    templatePreviews: templatePreviews ?? this.templatePreviews,
    exampleInvoiceData: exampleInvoiceData ?? this.exampleInvoiceData,
    exampleTemplateAssetPath:
        exampleTemplateAssetPath ?? this.exampleTemplateAssetPath,
    examplePdfBytes: examplePdfBytes ?? this.examplePdfBytes,
    examplePreviewImageBytes:
        examplePreviewImageBytes ?? this.examplePreviewImageBytes,
    exampleTemplateUrls: exampleTemplateUrls ?? this.exampleTemplateUrls,
    selectedTemplateId: selectedTemplateId ?? this.selectedTemplateId,
    appearanceSettings: appearanceSettings ?? this.appearanceSettings,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    generationStatus,
    saveStatus,
    errorMessage,
    exampleTemplates,
    templatePreviews,
    exampleInvoiceData,
    exampleTemplateAssetPath,
    examplePdfBytes,
    examplePreviewImageBytes,
    exampleTemplateUrls,
    selectedTemplateId,
    appearanceSettings,
  ];
}
