import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/cubit/services_excel_import_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/cubit/services_excel_import_sheet_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/helper/excel_share_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/widgets/import_flow.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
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

  @override
  Widget build(BuildContext context) =>
      BlocProvider<ServicesExcelImportSheetCubit>(
        create: (_) => ServicesExcelImportSheetCubit(),
        child: _ServicesExcelImportSheetView(
          currency: currency,
          onServicesImported: onServicesImported,
          onPackagesImported: onPackagesImported,
          currentServices: currentServices,
          currentPackages: currentPackages,
        ),
      );
}

class _ServicesExcelImportSheetView extends StatelessWidget {
  final String currency;
  final void Function(List<Service> services)? onServicesImported;
  final void Function(List<ServicesPackage> packages)? onPackagesImported;
  final List<Service> currentServices;
  final List<ServicesPackage> currentPackages;

  const _ServicesExcelImportSheetView({
    required this.currency,
    required this.currentServices,
    required this.currentPackages,
    this.onServicesImported,
    this.onPackagesImported,
  });

  Future<void> _showImportSheet(
    BuildContext context, {
    required bool isServices,
  }) async {
    final BuildContext navContext = Navigator.of(context).context;
    await Navigator.of(context).maybePop();

    if (!navContext.mounted) return;

    await CustomBottomSheet.show(
      navContext,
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
            onImport: (ServicesExcelImportCubit cubit) async {
              if (isServices) {
                final List<Service> services = cubit.parseServices();
                if (services.isNotEmpty) {
                  await Navigator.of(sheetContext).maybePop();
                  onServicesImported?.call(services);
                }
              } else {
                final List<ServicesPackage> packages = cubit.parsePackages();
                if (packages.isNotEmpty) {
                  await Navigator.of(sheetContext).maybePop();
                  onPackagesImported?.call(packages);
                }
              }
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 14,
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      kGap15,

      // Title — Services
      Text(
        LocaleKeys.services.tr(),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      Column(
        children: <Widget>[
          // Services: Export
          BlocSelector<
            ServicesExcelImportSheetCubit,
            ServicesExcelImportSheetState,
            bool
          >(
            selector: (ServicesExcelImportSheetState s) => s.exportingServices,
            builder: (BuildContext context, bool exportingServices) =>
                PatternGridTile(
                  title: LocaleKeys.export.tr(),
                  icon: Icons.upload_file_outlined,
                  backgroundColor: kTransparent,
                  border: Border.all(color: Colors.transparent),
                  trailing: exportingServices
                      ? LoadingAnimationWidget.fourRotatingDots(
                          key: const ValueKey<int>(0),
                          size: 24,
                          color: context.appTheme.primaryColor,
                        )
                      : null,
                  onTap: currentServices.isNotEmpty && !exportingServices
                      ? () async {
                          final ServicesExcelImportSheetCubit cubit = context
                              .read<ServicesExcelImportSheetCubit>();
                          final BuildContext navContext = Navigator.of(
                            context,
                          ).context;
                          cubit.setExportingServices(value: true);
                          try {
                            await ExcelShareHelper.exportServices(
                              context: navContext,
                              services: currentServices,
                            );
                          } finally {
                            cubit.setExportingServices(value: false);
                            if (context.mounted) {
                              Navigator.of(context).maybePop();
                            }
                          }
                        }
                      : null,
                ),
          ),

          // Services: Import
          PatternGridTile(
            title: LocaleKeys.import.tr(),
            icon: Icons.download_outlined,
            backgroundColor: kTransparent,
            border: Border.all(color: Colors.transparent),
            onTap: () => _showImportSheet(context, isServices: true),
          ),
        ],
      ),
      const Padding(
        padding: EdgeInsets.all(8.0),
        child: Divider(height: 1, indent: 16, endIndent: 16),
      ),

      // Title — Packages
      Text(
        LocaleKeys.services_packages.tr(),
        style: Theme.of(context).textTheme.titleLarge,
      ),

      Column(
        children: <Widget>[
          // Packages: Export
          BlocSelector<
            ServicesExcelImportSheetCubit,
            ServicesExcelImportSheetState,
            bool
          >(
            selector: (ServicesExcelImportSheetState s) => s.exportingPackages,
            builder: (BuildContext context, bool exportingPackages) =>
                PatternGridTile(
                  title: LocaleKeys.export.tr(),
                  icon: Icons.upload_file_outlined,
                  backgroundColor: kTransparent,
                  border: Border.all(color: Colors.transparent),
                  trailing: exportingPackages
                      ? LoadingAnimationWidget.fourRotatingDots(
                          key: const ValueKey<int>(1),
                          size: 24,
                          color: context.appTheme.primaryColor,
                        )
                      : null,
                  onTap: currentPackages.isNotEmpty && !exportingPackages
                      ? () async {
                          final ServicesExcelImportSheetCubit cubit = context
                              .read<ServicesExcelImportSheetCubit>();
                          final BuildContext navContext = Navigator.of(
                            context,
                          ).context;
                          cubit.setExportingPackages(value: true);
                          try {
                            await ExcelShareHelper.exportPackages(
                              context: navContext,
                              packages: currentPackages,
                            );
                          } finally {
                            cubit.setExportingPackages(value: false);
                            if (context.mounted) {
                              Navigator.of(context).maybePop();
                            }
                          }
                        }
                      : null,
                ),
          ),

          // Packages: Import
          PatternGridTile(
            title: LocaleKeys.import.tr(),
            icon: Icons.download_outlined,
            backgroundColor: kTransparent,
            border: Border.all(color: Colors.transparent),
            onTap: () => _showImportSheet(context, isServices: false),
          ),
        ],
      ).withPremiumOverlay(),
    ],
  );
}
