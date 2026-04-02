import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:excel/excel.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';

part 'services_excel_import_state.dart';

class ServicesExcelImportCubit extends Cubit<ServicesExcelImportState> {
  static String get _servicesSheetName => LocaleKeys.services.tr();
  static String get _packagesSheetName => LocaleKeys.services_packages.tr();
  static String get _packageServicesSheetName => LocaleKeys.services.tr();

  ServicesExcelImportCubit() : super(const ServicesExcelImportState());

  Future<void> pickFile() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: <String>['xlsx', 'csv', 'tsv'],
        allowMultiple: false,
        withData: true,
      );

      if (result == null || result.files.single.bytes == null) {
        emit(state.copyWith(isLoading: false));
        return;
      }

      final Uint8List bytes = result.files.single.bytes!;
      final String ext = (result.files.single.extension ?? '').toLowerCase();
      await _loadFromBytes(
        bytes: bytes,
        ext: ext,
        fileName: result.files.single.name,
      );
    } catch (_) {
      emit(
        state.copyWith(isLoading: false, errorMessage: 'invalid_excel_file'),
      );
    }
  }

  /// Called from the web drop-zone when a file is dragged onto the widget.
  Future<void> processDroppedFile(
    DropzoneFileInterface file,
    DropzoneViewController controller,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final String fileName = await controller.getFilename(file);
      final Uint8List bytes = await controller.getFileData(file);
      final String ext = fileName.contains('.')
          ? fileName.split('.').last.toLowerCase()
          : '';
      await _loadFromBytes(bytes: bytes, ext: ext, fileName: fileName);
    } catch (_) {
      emit(
        state.copyWith(isLoading: false, errorMessage: 'invalid_excel_file'),
      );
    }
  }

  Future<void> _loadFromBytes({
    required Uint8List bytes,
    required String ext,
    required String fileName,
  }) async {
    final List<List<dynamic>> rows;
    if (ext == 'xlsx') {
      rows = _parseXlsx(bytes);
    } else {
      final String content = utf8.decode(bytes);
      final String delimiter = ext == 'tsv' ? '\t' : ',';
      rows = _parseCsv(content, delimiter: delimiter);
    }

    if (rows.isEmpty) {
      emit(state.copyWith(isLoading: false, errorMessage: 'no_data_in_file'));
      return;
    }

    final List<String> headers = rows.first
        .map((dynamic e) => e.toString())
        .toList();

    final ({int name, int? description, int? duration, int price}) detected =
        _detectColumns(
          headers: headers,
          firstDataRow: rows.length > 1 ? rows[1] : null,
        );

    emit(
      state.copyWith(
        step: ExcelImportStep.map,
        fileName: fileName,
        headers: headers,
        rawRows: rows,
        nameColumnIndex: detected.name,
        descriptionColumnIndex: detected.description ?? -1,
        durationColumnIndex: detected.duration ?? -1,
        priceColumnIndex: detected.price,
        startRowIndex: 1,
        isLoading: false,
        clearError: true,
      ),
    );
  }

  void setNameColumn(int index) =>
      emit(state.copyWith(nameColumnIndex: index, clearError: true));

  void setDescriptionColumn(int index) =>
      emit(state.copyWith(descriptionColumnIndex: index, clearError: true));

  void setDurationColumn(int index) =>
      emit(state.copyWith(durationColumnIndex: index, clearError: true));

  void setPriceColumn(int index) =>
      emit(state.copyWith(priceColumnIndex: index, clearError: true));

  void setStartRow(int index) {
    if (index < 0) return;
    emit(state.copyWith(startRowIndex: index, clearError: true));
  }

  /// Returns null when the cell has no meaningful value (empty / unparseable).
  /// Tries to parse a numeric price value from free-form text.
  ///
  /// Examples:
  /// - "100" -> 100.0
  /// - "-100" -> 100.0 (leading minus is ignored)
  /// - "SAR 100" -> 100.0 (non-numeric chars are stripped)
  /// - "1,000.50" -> 1000.5
  /// - "20,5" -> 20.5
  /// - "" -> null
  static double? _extractPriceNullable(String input) {
    final String raw = input.trim();
    if (raw.isEmpty) return null;

    String cleaned = raw.replaceAll(RegExp(r"[^0-9.,-]"), '');
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.isEmpty) return null;

    if (cleaned.contains('.') && cleaned.contains(',')) {
      cleaned = cleaned.replaceAll(',', '');
    } else if (cleaned.contains(',')) {
      if (RegExp(r',').allMatches(cleaned).length > 1) {
        cleaned = cleaned.replaceAll(',', '');
      } else {
        cleaned = cleaned.replaceAll(',', '.');
      }
    }

    final double? parsed = double.tryParse(cleaned);
    if (parsed == null) return null;
    return parsed.abs();
  }

  /// Returns duration as a [Duration].
  /// Parses a duration value from text. Supports several formats and treats
  /// negative values as positive durations.
  ///
  /// Supported examples:
  /// - "00:20" -> Duration(minutes: 20)
  /// - "-00:20" -> Duration(minutes: 20) (leading minus is ignored)
  /// - "20" -> Duration(minutes: 20)
  /// - "-20" -> Duration(minutes: 20)
  /// - "1:30" -> Duration(hours: 1, minutes: 30)
  /// - "20.5" -> Duration(minutes: 21) (numeric values are rounded)
  /// - invalid examples: "1:60" -> null
  static Duration? _extractDurationNullable(String input) {
    final String raw = input.trim();
    if (raw.isEmpty) return null;

    final String normalized = raw.replaceAll(RegExp(r'\s+'), '');
    // Allow negative inputs like "-00:20" or "-20" by stripping a leading
    // minus for time parsing, and using absolute value for numeric minutes.
    final String normalizedForTime = normalized.replaceFirst(RegExp(r'^-'), '');
    final Match? timeMatch = RegExp(
      r'^(\d{1,2}):(\d{1,2})$',
    ).firstMatch(normalizedForTime);
    if (timeMatch != null) {
      final int? hours = int.tryParse(timeMatch.group(1) ?? '');
      final int? minutes = int.tryParse(timeMatch.group(2) ?? '');
      if (hours == null || minutes == null || minutes >= 60) {
        return null;
      }
      return Duration(hours: hours, minutes: minutes);
    }

    final String cleaned = normalized.replaceAll(RegExp(r'[^0-9.,-]'), '');
    if (cleaned.isEmpty) return null;

    final String numeric = cleaned.contains(',') && !cleaned.contains('.')
        ? cleaned.replaceAll(',', '.')
        : cleaned.replaceAll(',', '');

    final double? parsedMinutes = double.tryParse(numeric);
    if (parsedMinutes == null) {
      return null;
    }

    return Duration(minutes: parsedMinutes.abs().round());
  }

  /// Auto-detects which column index is likely the name and which is the price.
  ///
  /// Strategy:
  /// 1. Scan headers for keywords (name/price in English and Arabic).
  /// 2. Fall back to scanning the first data row for numeric content.
  /// 3. Last resort: name=0, price=1 (or 0 if only one column).
  static ({int name, int? description, int? duration, int price})
  _detectColumns({required List<String> headers, List<dynamic>? firstDataRow}) {
    // Keywords that suggest a name column (case-insensitive)
    const List<String> nameKeywords = <String>[
      'name',
      'service',
      'item',
      'خدمة',
      'اسم',
    ];
    const List<String> descriptionKeywords = <String>[
      'description',
      'desc',
      'details',
      'notes',
      'وصف',
      'تفاصيل',
    ];
    const List<String> durationKeywords = <String>[
      'duration',
      'time',
      'minutes',
      'mins',
      'مدة',
      'وقت',
      'دقائق',
    ];
    // Keywords that suggest a price column
    const List<String> priceKeywords = <String>[
      'price',
      'cost',
      'rate',
      'amount',
      'fee',
      'سعر',
      'تكلفة',
      'مبلغ',
    ];

    int? nameIdx;
    int? descriptionIdx;
    int? durationIdx;
    int? priceIdx;

    for (int i = 0; i < headers.length; i++) {
      final String lower = headers[i].toLowerCase();
      if (nameIdx == null &&
          nameKeywords.any((String k) => lower.contains(k))) {
        nameIdx = i;
      }
      if (descriptionIdx == null &&
          descriptionKeywords.any((String k) => lower.contains(k))) {
        descriptionIdx = i;
      }
      if (durationIdx == null &&
          durationKeywords.any((String k) => lower.contains(k))) {
        durationIdx = i;
      }
      if (priceIdx == null &&
          priceKeywords.any((String k) => lower.contains(k))) {
        priceIdx = i;
      }
    }

    // If header scan was inconclusive, use first data row to find a numeric column
    if ((nameIdx == null ||
            priceIdx == null ||
            descriptionIdx == null ||
            durationIdx == null) &&
        firstDataRow != null) {
      for (int i = 0; i < firstDataRow.length; i++) {
        final String cell = firstDataRow[i].toString().trim();
        final bool isNumeric = _extractPriceNullable(cell) != null;
        final bool isDuration = _extractDurationNullable(cell) != null;
        if (!isNumeric && nameIdx == null) {
          nameIdx = i; // first non-numeric → likely a name
        } else if (!isNumeric && descriptionIdx == null && i != nameIdx) {
          descriptionIdx = i; // next non-numeric → likely description
        } else if (isDuration && durationIdx == null && i != priceIdx) {
          durationIdx = i;
        } else if (isNumeric && priceIdx == null) {
          priceIdx = i; // first numeric → likely a price
        }
        if (nameIdx != null &&
            priceIdx != null &&
            descriptionIdx != null &&
            durationIdx != null) {
          break;
        }
      }
    }

    // Final fallbacks
    nameIdx ??= 0;
    priceIdx ??= headers.length > 1 ? 1 : 0;

    // Avoid both mapping to the same column
    if (priceIdx == nameIdx) {
      priceIdx = nameIdx == 0 ? (headers.length > 1 ? 1 : 0) : 0;
    }

    if (descriptionIdx == nameIdx || descriptionIdx == priceIdx) {
      descriptionIdx = null;
    }

    if (durationIdx == nameIdx ||
        durationIdx == descriptionIdx ||
        durationIdx == priceIdx) {
      durationIdx = null;
    }

    return (
      name: nameIdx,
      description: descriptionIdx,
      duration: durationIdx,
      price: priceIdx,
    );
  }

  List<Service> parseServices() {
    final List<Service> services = <Service>[];
    final List<List<dynamic>> rows = state.rawRows;

    for (int i = state.startRowIndex; i < rows.length; i++) {
      final List<dynamic> row = rows[i];

      final String name =
          (row.length > state.nameColumnIndex ? row[state.nameColumnIndex] : '')
              .toString()
              .trim();

      final String rawPrice =
          (row.length > state.priceColumnIndex
                  ? row[state.priceColumnIndex]
                  : '')
              .toString()
              .trim();
      final String description =
          (state.descriptionColumnIndex >= 0 &&
                      row.length > state.descriptionColumnIndex
                  ? row[state.descriptionColumnIndex]
                  : '')
              .toString()
              .trim();
      final String truncatedDescription = description.length > 255
          ? description.substring(0, 255)
          : description;
      final String rawDuration =
          (state.durationColumnIndex >= 0 &&
                      row.length > state.durationColumnIndex
                  ? row[state.durationColumnIndex]
                  : '')
              .toString()
              .trim();
      final Duration duration =
          _extractDurationNullable(rawDuration) ?? const Duration(minutes: 30);
      final double price = _extractPriceNullable(rawPrice) ?? 0.0;

      if (name.isNotEmpty) {
        services.add(
          Service(
            id: 'excel_import_$i',
            name: name,
            description: truncatedDescription.isEmpty
                ? null
                : truncatedDescription,
            duration: duration,
            price: price,
            orderCount: 0,
            isActive: true,
          ),
        );
      }
    }

    if (services.isEmpty) {
      emit(
        state.copyWith(
          parsedServices: services,
          errorMessage: 'no_data_in_file',
          clearError: false,
        ),
      );
    } else {
      emit(state.copyWith(parsedServices: services, clearError: true));
    }

    return services;
  }

  List<ServicesPackage> parsePackages() {
    final List<ServicesPackage> packages = <ServicesPackage>[];
    final List<List<dynamic>> rows = state.rawRows;

    for (int i = state.startRowIndex; i < rows.length; i++) {
      final List<dynamic> row = rows[i];

      final String name =
          (row.length > state.nameColumnIndex ? row[state.nameColumnIndex] : '')
              .toString()
              .trim();

      final String rawPrice =
          (row.length > state.priceColumnIndex
                  ? row[state.priceColumnIndex]
                  : '')
              .toString()
              .trim();
      final String description =
          (state.descriptionColumnIndex >= 0 &&
                      row.length > state.descriptionColumnIndex
                  ? row[state.descriptionColumnIndex]
                  : '')
              .toString()
              .trim();
      final String truncatedDescription = description.length > 255
          ? description.substring(0, 255)
          : description;
      final String rawDuration =
          (state.durationColumnIndex >= 0 &&
                      row.length > state.durationColumnIndex
                  ? row[state.durationColumnIndex]
                  : '')
              .toString()
              .trim();
      final Duration duration =
          _extractDurationNullable(rawDuration) ?? const Duration(minutes: 30);
      final double price = _extractPriceNullable(rawPrice) ?? 0.0;

      if (name.isNotEmpty) {
        packages.add(
          ServicesPackage(
            id: 'excel_import_$i',
            name: name,
            description: truncatedDescription.isEmpty
                ? null
                : truncatedDescription,
            duration: duration,
            price: price,
            services: const <Service>[],
            orderCount: 0,
          ),
        );
      }
    }

    if (packages.isEmpty) {
      emit(state.copyWith(errorMessage: 'no_data_in_file', clearError: false));
    } else {
      emit(state.copyWith(clearError: true));
    }

    return packages;
  }

  void goBack() {
    if (state.step == ExcelImportStep.map) {
      emit(state.copyWith(step: ExcelImportStep.pick));
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Excel export helpers
  // ─────────────────────────────────────────────────────────────────────────

  /// Builds an xlsx workbook from a list of [services] and returns the bytes.
  static Uint8List buildServicesXlsx(
    List<Service> services, {
    String nameHeader = 'Name',
    String descriptionHeader = 'Description',
    String durationHeader = 'Duration',
    String priceHeader = 'Price',
    String? sheetName,
  }) {
    final Excel excel = Excel.createExcel();
    final Sheet sheet = _preparePrimarySheet(
      excel,
      sheetName ?? _servicesSheetName,
    );

    sheet.appendRow(<CellValue>[
      TextCellValue(nameHeader),
      TextCellValue(descriptionHeader),
      TextCellValue(durationHeader),
      TextCellValue(priceHeader),
    ]);
    for (final Service s in services) {
      sheet.appendRow(<CellValue>[
        TextCellValue(s.name),
        TextCellValue(s.description ?? ''),
        TextCellValue(_formatDurationForExcel(s.duration)),
        DoubleCellValue(s.price),
      ]);
    }

    return Uint8List.fromList(excel.encode() ?? <int>[]);
  }

  /// Builds an xlsx workbook from a list of [packages] and returns the bytes.
  static Uint8List buildPackagesXlsx(
    List<ServicesPackage> packages, {
    String packageHeader = 'Package',
    String nameHeader = 'Name',
    String descriptionHeader = 'Description',
    String durationHeader = 'Duration',
    String priceHeader = 'Price',
    String? packagesSheetName,
    String? servicesSheetName,
  }) {
    final Excel excel = Excel.createExcel();

    final Sheet sheet = _preparePrimarySheet(
      excel,
      packagesSheetName ?? _packagesSheetName,
    );
    sheet.appendRow(<CellValue>[
      TextCellValue(nameHeader),
      TextCellValue(descriptionHeader),
      TextCellValue(durationHeader),
      TextCellValue(priceHeader),
    ]);
    for (final ServicesPackage p in packages) {
      sheet.appendRow(<CellValue>[
        TextCellValue(p.name),
        TextCellValue(p.description ?? ''),
        TextCellValue(_formatDurationForExcel(p.duration)),
        DoubleCellValue(p.price),
      ]);
    }

    final Sheet servicesSheet =
        excel[servicesSheetName ?? _packageServicesSheetName];
    servicesSheet.appendRow(<CellValue>[
      TextCellValue(packageHeader),
      TextCellValue(nameHeader),
      TextCellValue(descriptionHeader),
      TextCellValue(durationHeader),
      TextCellValue(priceHeader),
    ]);

    for (final ServicesPackage package in packages) {
      for (final Service service in package.services) {
        servicesSheet.appendRow(<CellValue>[
          TextCellValue(package.name),
          TextCellValue(service.name),
          TextCellValue(service.description ?? ''),
          TextCellValue(_formatDurationForExcel(service.duration)),
          DoubleCellValue(service.price),
        ]);
      }
    }

    return Uint8List.fromList(excel.encode() ?? <int>[]);
  }

  static String _formatDurationForExcel(Duration duration) =>
      DateTimeHelper.formatDuration(duration: duration);

  static Sheet _preparePrimarySheet(Excel excel, String targetSheetName) {
    final String? defaultSheetName = excel.getDefaultSheet();

    if (defaultSheetName != null && defaultSheetName != targetSheetName) {
      excel.rename(defaultSheetName, targetSheetName);
      excel.setDefaultSheet(targetSheetName);
    }

    return excel[targetSheetName];
  }

  // ─────────────────────────────────────────────────────────────────────────
  // XLSX parsing via excel package
  // ─────────────────────────────────────────────────────────────────────────

  static List<List<dynamic>> _parseXlsx(Uint8List bytes) {
    final Excel excel = Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) {
      return <List<dynamic>>[];
    }

    final String sheetName = excel.tables.keys.first;
    final Sheet? sheet = excel.tables[sheetName];
    if (sheet == null) {
      return <List<dynamic>>[];
    }

    return sheet.rows
        .map<List<dynamic>>(
          (List<Data?> row) =>
              row.map<dynamic>((Data? cell) => cell?.value ?? '').toList(),
        )
        .toList();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CSV / TSV parsing via csv package
  // ─────────────────────────────────────────────────────────────────────────

  static List<List<dynamic>> _parseCsv(
    String content, {
    required String delimiter,
  }) {
    final CsvToListConverter converter = CsvToListConverter(
      fieldDelimiter: delimiter,
      textDelimiter: '"',
      eol: '\n',
      shouldParseNumbers: false,
    );
    return converter.convert(content);
  }
}
