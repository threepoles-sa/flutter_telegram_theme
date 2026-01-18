import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';

class HomePerformanceSection extends StatefulWidget {
  final List<List<double>> series;

  const HomePerformanceSection({required this.series, super.key});

  @override
  State<HomePerformanceSection> createState() => _HomePerformanceSectionState();
}

class _HomePerformanceSectionState extends State<HomePerformanceSection> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: colors.outline.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          HomeSectionHeader(title: LocaleKeys.home_salon_performance.tr()),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: <Widget>[
              _buildChip(LocaleKeys.today.tr(), 0),
              _buildChip(LocaleKeys.week.tr(), 1),
              _buildChip(LocaleKeys.months.tr(), 2),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(height: 180, child: BarChart(_barChartData(context))),
        ],
      ),
    );
  }

  Widget _buildChip(String title, int index) => ChoiceChip(
    label: Text(title),
    selected: _selectedIndex == index,
    onSelected: (_) => setState(() => _selectedIndex = index),
    selectedColor: Theme.of(context).colorScheme.primary,
    labelStyle: TextStyle(
      color: _selectedIndex == index
          ? Theme.of(context).colorScheme.onPrimary
          : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
    ),
    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  );

  BarChartData _barChartData(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<List<double>> dataSets = widget.series;
    final List<double> values = dataSets.isNotEmpty
        ? dataSets[_selectedIndex % dataSets.length]
        : const <double>[];

    return BarChartData(
      maxY: 14,
      minY: 0,
      gridData: FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (double value, TitleMeta meta) {
              final List<String> labels = _monthLabels();
              final int index = value.toInt();
              if (index < 0 || index >= labels.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  labels[index],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface.withOpacity(0.7),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      barGroups: List<BarChartGroupData>.generate(
        values.length,
        (int index) => BarChartGroupData(
          x: index,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: values[index],
              width: 16,
              borderRadius: BorderRadius.circular(8),
              color: colors.primary,
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 14,
                color: colors.primary.withOpacity(0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _monthLabels() => <String>[
    LocaleKeys.january.tr(),
    LocaleKeys.february.tr(),
    LocaleKeys.march.tr(),
    LocaleKeys.april.tr(),
    LocaleKeys.may.tr(),
    LocaleKeys.june.tr(),
  ];
}
