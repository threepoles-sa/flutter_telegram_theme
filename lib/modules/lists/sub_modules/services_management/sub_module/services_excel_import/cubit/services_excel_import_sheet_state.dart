part of 'services_excel_import_sheet_cubit.dart';

final class ServicesExcelImportSheetState extends Equatable {
  final bool exportingServices;
  final bool exportingPackages;

  const ServicesExcelImportSheetState({
    this.exportingServices = false,
    this.exportingPackages = false,
  });

  ServicesExcelImportSheetState copyWith({
    bool? exportingServices,
    bool? exportingPackages,
  }) => ServicesExcelImportSheetState(
    exportingServices: exportingServices ?? this.exportingServices,
    exportingPackages: exportingPackages ?? this.exportingPackages,
  );

  @override
  List<Object?> get props => <Object?>[exportingServices, exportingPackages];
}
