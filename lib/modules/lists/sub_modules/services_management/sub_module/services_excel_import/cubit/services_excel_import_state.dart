part of 'services_excel_import_cubit.dart';

enum ExcelImportStep { pick, map }

class ServicesExcelImportState extends Equatable {
  final ExcelImportStep step;
  final String? fileName;
  final List<String> headers;
  final List<List<dynamic>> rawRows;
  final int nameColumnIndex;
  final int descriptionColumnIndex;
  final int durationColumnIndex;
  final int priceColumnIndex;
  final int startRowIndex;
  final List<Service> parsedServices;
  final String? errorMessage;
  final bool isLoading;

  const ServicesExcelImportState({
    this.step = ExcelImportStep.pick,
    this.fileName,
    this.headers = const <String>[],
    this.rawRows = const <List<dynamic>>[],
    this.nameColumnIndex = 0,
    this.descriptionColumnIndex = -1,
    this.durationColumnIndex = -1,
    this.priceColumnIndex = 1,
    this.startRowIndex = 1,
    this.parsedServices = const <Service>[],
    this.errorMessage,
    this.isLoading = false,
  });

  ServicesExcelImportState copyWith({
    ExcelImportStep? step,
    String? fileName,
    List<String>? headers,
    List<List<dynamic>>? rawRows,
    int? nameColumnIndex,
    int? descriptionColumnIndex,
    int? durationColumnIndex,
    int? priceColumnIndex,
    int? startRowIndex,
    List<Service>? parsedServices,
    String? errorMessage,
    bool clearError = false,
    bool? isLoading,
  }) => ServicesExcelImportState(
    step: step ?? this.step,
    fileName: fileName ?? this.fileName,
    headers: headers ?? this.headers,
    rawRows: rawRows ?? this.rawRows,
    nameColumnIndex: nameColumnIndex ?? this.nameColumnIndex,
    descriptionColumnIndex:
        descriptionColumnIndex ?? this.descriptionColumnIndex,
    durationColumnIndex: durationColumnIndex ?? this.durationColumnIndex,
    priceColumnIndex: priceColumnIndex ?? this.priceColumnIndex,
    startRowIndex: startRowIndex ?? this.startRowIndex,
    parsedServices: parsedServices ?? this.parsedServices,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    isLoading: isLoading ?? this.isLoading,
  );

  @override
  List<Object?> get props => <Object?>[
    step,
    fileName,
    headers,
    rawRows,
    nameColumnIndex,
    descriptionColumnIndex,
    durationColumnIndex,
    priceColumnIndex,
    startRowIndex,
    parsedServices,
    errorMessage,
    isLoading,
  ];
}
