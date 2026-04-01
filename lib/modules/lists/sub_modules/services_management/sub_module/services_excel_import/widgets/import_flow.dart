import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dropzone/flutter_dropzone.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/services_management/sub_module/services_excel_import/cubit/services_excel_import_cubit.dart';
import 'package:super_animations/super_animations.dart';

class ImportFlow extends StatelessWidget {
  final String currency;
  final void Function(ServicesExcelImportCubit cubit) onImport;

  const ImportFlow({required this.currency, required this.onImport, super.key});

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
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return BlocBuilder<ServicesExcelImportCubit, ServicesExcelImportState>(
      builder: (BuildContext context, ServicesExcelImportState state) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            GestureDetector(
              onTap: state.isLoading
                  ? null
                  : () => context.read<ServicesExcelImportCubit>().pickFile(),
              child: Stack(
                children: <Widget>[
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
                        color: kBlueColor,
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
                              : theme.inputDecorationTheme.fillColor,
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
                                      color: theme.cardColor,
                                      borderRadius: BorderRadius.circular(
                                        kRadius,
                                      ),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: theme.shadowColor.withValues(
                                            alpha: 0.08,
                                          ),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: SvgPicture.asset(
                                      AppStrings.uploadIcon,
                                      colorFilter: const ColorFilter.mode(
                                        kBlueColor,
                                        BlendMode.srcIn,
                                      ),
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
                                      color: theme.textTheme.bodyMedium?.color
                                          ?.withOpacity(0.6),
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
            if (state.errorMessage != null) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Icon(
                    Icons.error_outline_rounded,
                    color: theme.colorScheme.error,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      state.errorMessage == 'no_data_in_file'
                          ? LocaleKeys.no_data_in_file.tr()
                          : LocaleKeys.invalid_excel_file.tr(),
                      style: textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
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
        final List<DropdownMenuItem<int>> optionalColumnItems =
            <DropdownMenuItem<int>>[
              const DropdownMenuItem<int>(value: -1, child: Text('-')),
              ...columnItems,
            ];

        return Column(
          children: <Widget>[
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
                      Text(
                        LocaleKeys.column_mapping.tr(),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ColumnDropdown(
                        label: LocaleKeys.name_column.tr(),
                        value: state.nameColumnIndex,
                        items: columnItems,
                        onChanged: cubit.setNameColumn,
                      ),
                      const SizedBox(height: 10),
                      _ColumnDropdown(
                        label: LocaleKeys.service_description.tr(),
                        value: state.descriptionColumnIndex,
                        items: optionalColumnItems,
                        onChanged: cubit.setDescriptionColumn,
                      ),
                      const SizedBox(height: 10),
                      _ColumnDropdown(
                        label: LocaleKeys.service_duration.tr(),
                        value: state.durationColumnIndex,
                        items: optionalColumnItems,
                        onChanged: cubit.setDurationColumn,
                      ),
                      const SizedBox(height: 10),
                      _ColumnDropdown(
                        label: LocaleKeys.price_column.tr(),
                        value: state.priceColumnIndex,
                        items: columnItems,
                        onChanged: cubit.setPriceColumn,
                      ),
                      const SizedBox(height: 16),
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
                          rows: state.rawRows
                              .skip(state.startRowIndex)
                              .take(3)
                              .toList(),
                          nameColumnIndex: state.nameColumnIndex,
                          descriptionColumnIndex: state.descriptionColumnIndex,
                          durationColumnIndex: state.durationColumnIndex,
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
    initialValue: value,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: label,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadius)),
      filled: true,
    ),
    items: items,
    onChanged: (int? value) {
      if (value != null) {
        onChanged(value);
      }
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
  final List<List<dynamic>> rows;
  final int nameColumnIndex;
  final int descriptionColumnIndex;
  final int durationColumnIndex;
  final int priceColumnIndex;

  const _PreviewTable({
    required this.rows,
    required this.nameColumnIndex,
    required this.descriptionColumnIndex,
    required this.durationColumnIndex,
    required this.priceColumnIndex,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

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
          1: FlexColumnWidth(1.4),
          2: FlexColumnWidth(1.9),
          3: FlexColumnWidth(1.0),
          4: FlexColumnWidth(1.0),
        },
        children: <TableRow>[
          TableRow(
            decoration: BoxDecoration(color: theme.inputDecorationTheme.fillColor),
            children: <Widget>[
              _tableCell('#', textTheme, isHeader: true),
              _tableCell(
                LocaleKeys.name_column.tr(),
                textTheme,
                isHeader: true,
              ),
              _tableCell(
                LocaleKeys.package_description.tr(),
                textTheme,
                isHeader: true,
              ),
              _tableCell(
                LocaleKeys.package_duration.tr(),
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
                  descriptionColumnIndex >= 0 &&
                          row.length > descriptionColumnIndex
                      ? row[descriptionColumnIndex].toString()
                      : '',
                  textTheme,
                ),
                _tableCell(
                  durationColumnIndex >= 0 && row.length > durationColumnIndex
                      ? row[durationColumnIndex].toString()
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
            )
          : textTheme.bodySmall,
      overflow: TextOverflow.ellipsis,
    ),
  );
}
