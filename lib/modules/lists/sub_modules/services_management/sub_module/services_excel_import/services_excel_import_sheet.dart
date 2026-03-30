import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/cubit/services_excel_import_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/widgets/export_option_tile.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/widgets/import_flow.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/widgets/import_option_tile.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';

class ServicesExcelImportSheet extends StatelessWidget {
  final String currency;
  final void Function(List<Service> services)? onServicesImported;
  final void Function(List<ServicesPackage> packages)? onPackagesImported;

  /// Existing services list supplied for the export-to-Excel button.
  final List<Service> currentServices;

  /// Existing packages list supplied for the export-to-Excel button.
  final List<ServicesPackage> currentPackages;

  const ServicesExcelImportSheet({
    required this.currency,
    this.onServicesImported,
    this.onPackagesImported,
    this.currentServices = const <Service>[],
    this.currentPackages = const <ServicesPackage>[],
    super.key,
  });

  String _buildExportFileName(String kind) {
    final String timestamp = DateFormat(
      'yyyy-MM-dd_HH-mm-ss',
      kEnLocale.languageCode,
    ).format(DateTime.now());
    return '${kind}_export_$timestamp.xlsx';
  }

  Future<void> _showImportSheet(
    BuildContext context, {
    required bool isServices,
  }) => CustomBottomSheet.show(
    context,
    title:
        (isServices ? LocaleKeys.import_services : LocaleKeys.import_packages)
            .tr(),
    height: 700,
    widget: (BuildContext sheetContext) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: BlocProvider<ServicesExcelImportCubit>(
        create: (_) => ServicesExcelImportCubit(),
        child: ImportFlow(
          currency: currency,
          onImport: (ServicesExcelImportCubit cubit) {
            if (isServices) {
              final List<Service> services = cubit.parseServices();
              if (services.isNotEmpty) {
                Navigator.of(sheetContext).pop();
                onServicesImported?.call(services);
              }
            } else {
              final List<ServicesPackage> packages = cubit.parsePackages();
              if (packages.isNotEmpty) {
                Navigator.of(sheetContext).pop();
                onPackagesImported?.call(packages);
              }
            }
          },
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    spacing: 14,
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      // Title
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          LocaleKeys.services.tr(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      Row(
        spacing: 14,
        children: <Widget>[
          // Services: Export
          Expanded(
            child: ExportOptionTile(
              canExport: currentServices.isNotEmpty,
              buildExportXlsx: () => ServicesExcelImportCubit.buildServicesXlsx(
                currentServices,
                nameHeader: LocaleKeys.name.tr(),
                priceHeader: LocaleKeys.price.tr(),
              ),
              exportFileNameBuilder: () => _buildExportFileName('services'),
            ),
          ),

          // Services: Import
          Expanded(
            child: ImportOptionTile(
              onTap: () => _showImportSheet(context, isServices: true),
            ),
          ),
        ],
      ),
      const Padding(
        padding: EdgeInsets.all(8.0),
        child: Divider(height: 1, indent: 16, endIndent: 16),
      ),

      // Title
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          LocaleKeys.services_packages.tr(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      Row(
        spacing: 14,
        children: <Widget>[
          // Packages: Export
          Expanded(
            child: ExportOptionTile(
              canExport: currentPackages.isNotEmpty,
              buildExportXlsx: () => ServicesExcelImportCubit.buildPackagesXlsx(
                currentPackages,
                packageHeader: LocaleKeys.package.tr(),
                nameHeader: LocaleKeys.name.tr(),
                priceHeader: LocaleKeys.price.tr(),
              ),
              exportFileNameBuilder: () => _buildExportFileName('packages'),
            ),
          ),
          // Packages: Import
          Expanded(
            child: ImportOptionTile(
              onTap: () => _showImportSheet(context, isServices: false),
            ),
          ),
        ],
      ),
    ],
  );
}
