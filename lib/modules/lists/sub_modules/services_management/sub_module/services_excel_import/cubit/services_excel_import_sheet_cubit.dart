import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'services_excel_import_sheet_state.dart';

final class ServicesExcelImportSheetCubit
    extends Cubit<ServicesExcelImportSheetState> {
  ServicesExcelImportSheetCubit()
    : super(const ServicesExcelImportSheetState());

  void setExportingServices({required bool value}) =>
      emit(state.copyWith(exportingServices: value));

  void setExportingPackages({required bool value}) =>
      emit(state.copyWith(exportingPackages: value));
}
