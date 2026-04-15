import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/helper/excel_share_runtime_io.dart'
    if (dart.library.html) 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/helper/excel_share_runtime_web.dart'
    as runtime;
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';

enum _ExcelExportKind { services, packages }

extension on _ExcelExportKind {
  int get notificationId => switch (this) {
    _ExcelExportKind.services => 92101,
    _ExcelExportKind.packages => 92102,
  };
}

class ExcelShareHelper {
  ExcelShareHelper._();

  static final Set<_ExcelExportKind> _activeExports = <_ExcelExportKind>{};

  static String buildExportFileName(String kind) {
    final String timestamp = DateFormat(
      'yyyy-MM-dd_HH-mm-ss',
      'en',
    ).format(DateTime.now());
    final String normalizedKind = _normalizeFileNameSegment(kind);
    return '${normalizedKind}_export_$timestamp.xlsx';
  }

  static String _normalizeFileNameSegment(String value) => value
      .trim()
      .replaceAll(RegExp(r'[<>:"/\\|?*]+'), '_')
      .replaceAll(RegExp(r'\s+'), '_');

  static Future<void> exportServices({
    required BuildContext context,
    required List<Service> services,
  }) => _handleExport(
    context: context,
    kind: _ExcelExportKind.services,
    notificationTitle: LocaleKeys.export_services.tr(),
    fileNameLabel: LocaleKeys.services.tr(),
    payload: _buildServicesPayload(services),
  );

  static Future<void> exportPackages({
    required BuildContext context,
    required List<ServicesPackage> packages,
  }) => _handleExport(
    context: context,
    kind: _ExcelExportKind.packages,
    notificationTitle: LocaleKeys.export_packages.tr(),
    fileNameLabel: LocaleKeys.services_packages.tr(),
    payload: _buildPackagesPayload(packages),
  );

  static Future<void> _handleExport({
    required BuildContext context,
    required _ExcelExportKind kind,
    required String notificationTitle,
    required String fileNameLabel,
    required Map<String, dynamic> payload,
  }) async {
    if (_activeExports.contains(kind)) {
      return;
    }

    _activeExports.add(kind);
    final String languageCode = Localizations.localeOf(context).languageCode;
    final String fileName = buildExportFileName(fileNameLabel);
    final String downloadingMessage = LocaleKeys.downloading.tr();
    final String savedMessage = LocaleKeys.file_saved_successfully.tr();
    final String errorMessage = LocaleKeys.error_occurred_while_saving_file
        .tr();
    final String openMessage = LocaleKeys.open.tr();

    try {
      await runtime.beginExport(
        context: context,
        languageCode: languageCode,
        notificationId: kind.notificationId,
        notificationTitle: notificationTitle,
        downloadingMessage: downloadingMessage,
      );

      final Uint8List bytes = await runtime.buildExcelBytes(payload);

      if (!context.mounted) {
        return;
      }

      await runtime.finishExport(
        context: context,
        languageCode: languageCode,
        notificationId: kind.notificationId,
        notificationTitle: notificationTitle,
        bytes: bytes,
        fileName: fileName,
        savedMessage: savedMessage,
        openMessage: openMessage,
      );
    } catch (_) {
      if (!context.mounted) {
        return;
      }

      await runtime.failExport(
        context: context,
        languageCode: languageCode,
        notificationId: kind.notificationId,
        notificationTitle: notificationTitle,
        errorMessage: errorMessage,
      );
    } finally {
      _activeExports.remove(kind);
    }
  }

  static Map<String, dynamic> _buildServicesPayload(List<Service> services) =>
      <String, dynamic>{
        'type': 'services',
        'sheetName': LocaleKeys.services.tr(),
        'nameHeader': LocaleKeys.name.tr(),
        'descriptionHeader': LocaleKeys.service_description.tr(),
        'durationHeader': LocaleKeys.service_duration.tr(),
        'priceHeader': LocaleKeys.price.tr(),
        'rows': services.map(_serializeService).toList(),
      };

  static Map<String, dynamic> _buildPackagesPayload(
    List<ServicesPackage> packages,
  ) => <String, dynamic>{
    'type': 'packages',
    'packagesSheetName': LocaleKeys.services_packages.tr(),
    'servicesSheetName': LocaleKeys.services.tr(),
    'packageHeader': LocaleKeys.package.tr(),
    'nameHeader': LocaleKeys.name.tr(),
    'descriptionHeader': LocaleKeys.package_description.tr(),
    'durationHeader': LocaleKeys.package_duration.tr(),
    'priceHeader': LocaleKeys.price.tr(),
    'rows': packages.map(_serializePackage).toList(),
  };

  static Map<String, dynamic> _serializeService(Service service) =>
      <String, dynamic>{
        'name': service.name,
        'description': service.description,
        'duration': service.duration.inMinutes,
        'price': service.price,
      };

  static Map<String, dynamic> _serializePackage(ServicesPackage package) =>
      <String, dynamic>{
        'name': package.name,
        'description': package.description,
        'duration': package.duration.inMinutes,
        'price': package.price,
        'services': package.services.map(_serializeService).toList(),
      };
}
