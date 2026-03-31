import 'dart:typed_data';

import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/cubit/services_excel_import_cubit.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';

Uint8List buildExcelBytesFromPayload(Map<String, dynamic> payload) {
  final String type = payload['type'] as String? ?? '';

  return switch (type) {
    'services' => _buildServicesXlsxFromPayload(payload),
    'packages' => _buildPackagesXlsxFromPayload(payload),
    _ => throw Exception('Unknown Excel export type: $type'),
  };
}

Uint8List _buildServicesXlsxFromPayload(Map<String, dynamic> payload) {
  final List<Service> services = (payload['rows'] as List<dynamic>)
      .cast<Map<dynamic, dynamic>>()
      .map<Service>(_serviceFromMap)
      .toList();

  return ServicesExcelImportCubit.buildServicesXlsx(
    services,
    nameHeader: payload['nameHeader'] as String? ?? 'Name',
    descriptionHeader: payload['descriptionHeader'] as String? ?? 'Description',
    durationHeader: payload['durationHeader'] as String? ?? 'Duration',
    priceHeader: payload['priceHeader'] as String? ?? 'Price',
    sheetName: payload['sheetName'] as String?,
  );
}

Uint8List _buildPackagesXlsxFromPayload(Map<String, dynamic> payload) {
  final List<ServicesPackage> packages = (payload['rows'] as List<dynamic>)
      .cast<Map<dynamic, dynamic>>()
      .map<ServicesPackage>(_packageFromMap)
      .toList();

  return ServicesExcelImportCubit.buildPackagesXlsx(
    packages,
    packageHeader: payload['packageHeader'] as String? ?? 'Package',
    nameHeader: payload['nameHeader'] as String? ?? 'Name',
    descriptionHeader: payload['descriptionHeader'] as String? ?? 'Description',
    durationHeader: payload['durationHeader'] as String? ?? 'Duration',
    priceHeader: payload['priceHeader'] as String? ?? 'Price',
    packagesSheetName: payload['packagesSheetName'] as String?,
    servicesSheetName: payload['servicesSheetName'] as String?,
  );
}

Service _serviceFromMap(Map<dynamic, dynamic> data) => Service(
  id: 'excel_export_service',
  name: data['name'] as String? ?? '',
  description: data['description'] as String?,
  duration: Duration(minutes: (data['duration'] as num?)?.round() ?? 0),
  price: (data['price'] as num?)?.toDouble() ?? 0,
  orderCount: 0,
  isActive: true,
);

ServicesPackage _packageFromMap(Map<dynamic, dynamic> data) => ServicesPackage(
  id: 'excel_export_package',
  name: data['name'] as String? ?? '',
  description: data['description'] as String?,
  duration: Duration(minutes: (data['duration'] as num?)?.round() ?? 0),
  price: (data['price'] as num?)?.toDouble() ?? 0,
  services: (data['services'] as List<dynamic>? ?? <dynamic>[])
      .cast<Map<dynamic, dynamic>>()
      .map<Service>(_serviceFromMap)
      .toList(),
  orderCount: 0,
);
