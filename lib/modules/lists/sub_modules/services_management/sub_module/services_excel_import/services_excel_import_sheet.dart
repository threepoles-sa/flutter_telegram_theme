import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:io' as io;

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:super_animations/super_animations.dart';
import 'package:intl/intl.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/cubit/services_excel_import_cubit.dart';
import 'package:salon_template/widgets/underline_tab.dart';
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
    super.key,
    required this.currency,
    this.onServicesImported,
    this.onPackagesImported,
    this.currentServices = const <Service>[],
    this.currentPackages = const <ServicesPackage>[],
  });

  String _buildExportFileName(String kind) {
    final String timestamp = DateFormat(
      'yyyy-MM-dd_HH-mm-ss',
      kEnLocale.languageCode,
    ).format(DateTime.now());
    return '${kind}_export_$timestamp.xlsx';
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Column(
      children: <Widget>[
        const UnderlineTabs(
          tabs: <String>[LocaleKeys.services, LocaleKeys.services_packages],
          fillWidth: true,
          backgroundColor: kTransparent,
          slim: true,
        ),
        Expanded(
          child: TabBarView(
            children: <Widget>[
              // Services tab
              BlocProvider<ServicesExcelImportCubit>(
                create: (_) => ServicesExcelImportCubit(),
                child: _ExcelTabBody(
                  currency: currency,
                  buildExportXlsx: () =>
                      ServicesExcelImportCubit.buildServicesXlsx(
                        currentServices,
                        nameHeader: LocaleKeys.name_column.tr(),
                        priceHeader: LocaleKeys.price_column.tr(),
                      ),
                  exportFileNameBuilder: () => _buildExportFileName('services'),
                  canExport: currentServices.isNotEmpty,
                  onImport: (ServicesExcelImportCubit cubit) {
                    final List<Service> services = cubit.parseServices();
                    if (services.isNotEmpty) {
                      onServicesImported?.call(services);
                    }
                  },
                ),
              ),
              // Packages tab
              BlocProvider<ServicesExcelImportCubit>(
                create: (_) => ServicesExcelImportCubit(),
                child: _ExcelTabBody(
                  currency: currency,
                  buildExportXlsx: () =>
                      ServicesExcelImportCubit.buildPackagesXlsx(
                        currentPackages,
                        nameHeader: LocaleKeys.name_column.tr(),
                        priceHeader: LocaleKeys.price_column.tr(),
                      ),
                  exportFileNameBuilder: () => _buildExportFileName('packages'),
                  canExport: currentPackages.isNotEmpty,
                  onImport: (ServicesExcelImportCubit cubit) {
                    final List<ServicesPackage> packages = cubit
                        .parsePackages();
                    if (packages.isNotEmpty) {
                      onPackagesImported?.call(packages);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// One tab body: export section + animated pick→map import flow
// ─────────────────────────────────────────────────────────────────────────────

class _ExcelTabBody extends StatelessWidget {
  final String currency;
  final Uint8List Function() buildExportXlsx;
  final String Function() exportFileNameBuilder;
  final bool canExport;
  final void Function(ServicesExcelImportCubit cubit) onImport;

  const _ExcelTabBody({
    required this.currency,
    required this.buildExportXlsx,
    required this.exportFileNameBuilder,
    required this.canExport,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
        child: _ExportSection(
          buildExportXlsx: buildExportXlsx,
          exportFileNameBuilder: exportFileNameBuilder,
          canExport: canExport,
        ),
      ),
      const Divider(height: 24),
      Expanded(
        child: _ImportFlow(currency: currency, onImport: onImport),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Export section widget
// ─────────────────────────────────────────────────────────────────────────────

class _ExportSection extends StatefulWidget {
  final Uint8List Function() buildExportXlsx;
  final String Function() exportFileNameBuilder;
  final bool canExport;

  const _ExportSection({
    required this.buildExportXlsx,
    required this.exportFileNameBuilder,
    required this.canExport,
  });

  @override
  State<_ExportSection> createState() => _ExportSectionState();
}

class _ExportSectionState extends State<_ExportSection> {
  bool _isExporting = false;

  Future<void> _export() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final Uint8List bytes = widget.buildExportXlsx();
      final String fileName = widget.exportFileNameBuilder();

      final XFile xFile;
      if (kIsWeb) {
        xFile = XFile.fromData(
          bytes,
          mimeType:
              'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          name: fileName,
        );
      } else {
        final io.Directory tempDir = await getTemporaryDirectory();
        final String filePath = path.join(tempDir.path, fileName);
        final io.File file = io.File(filePath);
        await file.writeAsBytes(bytes, flush: true);
        xFile = XFile(file.path);
      }

      await SharePlus.instance.share(ShareParams(files: <XFile>[xFile]));
    } catch (_) {
      // ignore
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Row(
      spacing: 20,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Flexible(
          fit: FlexFit.loose,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                LocaleKeys.export_to_excel.tr(),
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.canExport
                    ? LocaleKeys.download.tr()
                    : LocaleKeys.no_data_in_file.tr(),
                style: textTheme.bodySmall?.copyWith(color: kGrayColor),
              ),
            ],
          ),
        ),

        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160),
          child: IndicatorButton(
            onPressed: widget.canExport ? _export : () {},
            isLoading: _isExporting,
            text: LocaleKeys.download.tr(),
            onLoadingText: LocaleKeys.download.tr(),
            isEnabled: widget.canExport,
            icon: const Icon(Icons.download_outlined, size: 18),
            maxWidth: 160,
            outlined: true,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Import flow (animated pick → map steps)
// ─────────────────────────────────────────────────────────────────────────────

class _ImportFlow extends StatelessWidget {
  final String currency;
  final void Function(ServicesExcelImportCubit cubit) onImport;

  const _ImportFlow({required this.currency, required this.onImport});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ServicesExcelImportCubit, ServicesExcelImportState>(
        builder: (BuildContext context, ServicesExcelImportState state) =>
            AnimatedContent<ExcelImportStep>(
              state: state.step,
              animations: const <SuperAnimationStep>[
                SuperAnimationStep.fade(
                  duration: Duration(milliseconds: 220),
                  begin: 0.0,
                  end: 1.0,
                  curve: Curves.easeOut,
                ),
                SuperAnimationStep.slide(
                  duration: Duration(milliseconds: 280),
                  begin: Offset(0.04, 0),
                  end: Offset.zero,
                  curve: Curves.easeOut,
                ),
              ],
              exitAnimations: const <SuperAnimationStep>[
                SuperAnimationStep.fade(
                  duration: Duration(milliseconds: 180),
                  begin: 1.0,
                  end: 0.0,
                  curve: Curves.easeIn,
                ),
                SuperAnimationStep.slide(
                  duration: Duration(milliseconds: 180),
                  begin: Offset.zero,
                  end: Offset(-0.04, 0),
                  curve: Curves.easeIn,
                ),
              ],
              builder: (BuildContext context, ExcelImportStep step) =>
                  switch (step) {
                    ExcelImportStep.pick => const _PickStep(),
                    ExcelImportStep.map => _MapStep(
                      currency: currency,
                      onImport: onImport,
                    ),
                  },
            ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 1 — Pick a file
// ─────────────────────────────────────────────────────────────────────────────

class _PickStep extends StatefulWidget {
  const _PickStep();

  @override
  State<_PickStep> createState() => _PickStepState();
}

class _PickStepState extends State<_PickStep> {
  DropzoneViewController? _dropzoneController;
  bool _isDraggingOver = false;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return BlocBuilder<ServicesExcelImportCubit, ServicesExcelImportState>(
      builder: (BuildContext context, ServicesExcelImportState state) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Drop zone
            GestureDetector(
              onTap: state.isLoading
                  ? null
                  : () => context.read<ServicesExcelImportCubit>().pickFile(),
              child: Stack(
                children: <Widget>[
                  // Web-only transparent DropzoneView layer
                  if (kIsWeb)
                    Positioned.fill(
                      child: DropzoneView(
                        onCreated: (DropzoneViewController ctrl) =>
                            _dropzoneController = ctrl,
                        onHover: () => setState(() => _isDraggingOver = true),
                        onLeave: () => setState(() => _isDraggingOver = false),
                        onDropFile: (DropzoneFileInterface file) {
                          setState(() => _isDraggingOver = false);
                          final DropzoneViewController? ctrl =
                              _dropzoneController;
                          if (ctrl != null) {
                            context
                                .read<ServicesExcelImportCubit>()
                                .processDroppedFile(file, ctrl);
                          }
                        },
                      ),
                    ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(kRadius),
                      color: _isDraggingOver
                          ? kBlueColor.withValues(alpha: 0.06)
                          : Colors.transparent,
                    ),
                    child: DottedBorder(
                      options: RoundedRectDottedBorderOptions(
                        radius: const Radius.circular(kRadius),
                        strokeWidth: 1.5,
                        color: _isDraggingOver ? kBlueColor : kBlueColor,
                        dashPattern: _isDraggingOver
                            ? const <double>[6, 4]
                            : const <double>[8, 8],
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(kRadius),
                          color: _isDraggingOver
                              ? Colors.transparent
                              : kInputBackgroundColor,
                        ),
                        child: state.isLoading
                            ? const Center(
                                child: CircularProgressIndicator.adaptive(),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Container(
                                    width: 44,
                                    height: 44,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: kWhiteColor,
                                      borderRadius: BorderRadius.circular(
                                        kRadius,
                                      ),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: kBlackColor.withValues(
                                            alpha: 0.08,
                                          ),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: SvgPicture.asset(
                                      AppStrings.uploadIcon,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    kIsWeb
                                        ? LocaleKeys
                                              .tap_or_drag_to_select_excel_file
                                              .tr()
                                        : LocaleKeys.tap_to_select_excel_file
                                              .tr(),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: kBlackColor.withValues(alpha: 0.6),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Error message
            if (state.errorMessage != null) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      state.errorMessage == 'no_data_in_file'
                          ? LocaleKeys.no_data_in_file.tr()
                          : LocaleKeys.invalid_excel_file.tr(),
                      style: textTheme.bodySmall?.copyWith(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 2 — Map columns
// ─────────────────────────────────────────────────────────────────────────────

class _MapStep extends StatelessWidget {
  final String currency;
  final void Function(ServicesExcelImportCubit cubit) onImport;

  const _MapStep({required this.currency, required this.onImport});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return BlocBuilder<ServicesExcelImportCubit, ServicesExcelImportState>(
      builder: (BuildContext context, ServicesExcelImportState state) {
        final ServicesExcelImportCubit cubit = context
            .read<ServicesExcelImportCubit>();

        final List<DropdownMenuItem<int>> columnItems = state.headers
            .asMap()
            .entries
            .map(
              (MapEntry<int, String> e) => DropdownMenuItem<int>(
                value: e.key,
                child: Text(
                  '${e.key + 1}. ${e.value}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList();

        return Column(
          children: [
            Expanded(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: <PointerDeviceKind>{
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.stylus,
                  },
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // File name badge
                      if (state.fileName != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: kBlueColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(kRadius),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.insert_drive_file_outlined,
                                size: 16,
                                color: kBlueColor,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  state.fileName!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: kBlueColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Column mapping title
                      Text(
                        LocaleKeys.column_mapping.tr(),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Name column
                      _ColumnDropdown(
                        label: LocaleKeys.name_column.tr(),
                        value: state.nameColumnIndex,
                        items: columnItems,
                        onChanged: cubit.setNameColumn,
                      ),
                      const SizedBox(height: 10),

                      // Price column
                      _ColumnDropdown(
                        label: LocaleKeys.price_column.tr(),
                        value: state.priceColumnIndex,
                        items: columnItems,
                        onChanged: cubit.setPriceColumn,
                      ),
                      const SizedBox(height: 16),

                      // Start row
                      Row(
                        children: <Widget>[
                          Text(
                            LocaleKeys.start_from_row.tr(),
                            style: textTheme.titleSmall,
                          ),
                          const Spacer(),
                          _CounterWidget(
                            value: state.startRowIndex,
                            onDecrement: () =>
                                cubit.setStartRow(state.startRowIndex - 1),
                            onIncrement: () =>
                                cubit.setStartRow(state.startRowIndex + 1),
                          ),
                        ],
                      ),

                      // Preview table
                      if (state.rawRows.length > 1) ...<Widget>[
                        const SizedBox(height: 16),
                        Text(
                          LocaleKeys.imported_services_preview.tr(),
                          style: textTheme.bodySmall?.copyWith(
                            color: kGrayColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _PreviewTable(
                          headers: state.headers,
                          rows: state.rawRows
                              .skip(state.startRowIndex)
                              .take(3)
                              .toList(),
                          nameColumnIndex: state.nameColumnIndex,
                          priceColumnIndex: state.priceColumnIndex,
                        ),
                      ],

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              spacing: 12,
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: cubit.goBack,
                    child: Text(LocaleKeys.back.tr()),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => onImport(cubit),
                    child: Text(LocaleKeys.next.tr()),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _ColumnDropdown extends StatelessWidget {
  final String label;
  final int value;
  final List<DropdownMenuItem<int>> items;
  final void Function(int) onChanged;

  const _ColumnDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<int>(
    value: value,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: label,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadius)),
      filled: true,
      fillColor: kInputBackgroundColor,
    ),
    items: items,
    onChanged: (int? v) {
      if (v != null) onChanged(v);
    },
  );
}

class _CounterWidget extends StatelessWidget {
  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _CounterWidget({
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      IconButton.outlined(
        iconSize: 18,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        padding: EdgeInsets.zero,
        onPressed: value > 0 ? onDecrement : null,
        icon: const Icon(Icons.remove_rounded),
      ),
      SizedBox(
        width: 36,
        child: Text(
          '$value',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      IconButton.outlined(
        iconSize: 18,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        padding: EdgeInsets.zero,
        onPressed: onIncrement,
        icon: const Icon(Icons.add_rounded),
      ),
    ],
  );
}

class _PreviewTable extends StatelessWidget {
  final List<String> headers;
  final List<List<dynamic>> rows;
  final int nameColumnIndex;
  final int priceColumnIndex;

  const _PreviewTable({
    required this.headers,
    required this.rows,
    required this.nameColumnIndex,
    required this.priceColumnIndex,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    // Only show name and price columns in preview
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: kWhiteColor300),
        borderRadius: BorderRadius.circular(kRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: const TableBorder.symmetric(
          inside: BorderSide(color: kWhiteColor300),
        ),
        columnWidths: const <int, TableColumnWidth>{
          0: FlexColumnWidth(0.5),
          1: FlexColumnWidth(2.0),
          2: FlexColumnWidth(1.0),
        },
        children: <TableRow>[
          // Header row
          TableRow(
            decoration: const BoxDecoration(color: kInputBackgroundColor),
            children: <Widget>[
              _tableCell('#', textTheme, isHeader: true),
              _tableCell(
                LocaleKeys.name_column.tr(),
                textTheme,
                isHeader: true,
              ),
              _tableCell(
                LocaleKeys.price_column.tr(),
                textTheme,
                isHeader: true,
              ),
            ],
          ),
          // Data rows
          ...rows.asMap().entries.map((MapEntry<int, List<dynamic>> entry) {
            final int index = entry.key;
            final List<dynamic> row = entry.value;
            return TableRow(
              children: <Widget>[
                _tableCell('${index + 1}', textTheme),
                _tableCell(
                  row.length > nameColumnIndex
                      ? row[nameColumnIndex].toString()
                      : '',
                  textTheme,
                ),
                _tableCell(
                  row.length > priceColumnIndex
                      ? row[priceColumnIndex].toString()
                      : '',
                  textTheme,
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _tableCell(
    String text,
    TextTheme textTheme, {
    bool isHeader = false,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    child: Text(
      text,
      style: isHeader
          ? textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: kBlackColor900,
            )
          : textTheme.bodySmall,
      overflow: TextOverflow.ellipsis,
    ),
  );
}
