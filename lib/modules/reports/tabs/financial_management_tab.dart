part of '../reports_view.dart';

class FinancialManagementTab extends StatelessWidget {
  final EdgeInsetsGeometry horizontalPadding;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;
  final TabController tabController;

  const FinancialManagementTab({
    required this.horizontalPadding,
    required this.currency,
    required this.chartsTextStyle,
    required this.textDirection,
    required this.tabController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return Column(
      children: <Widget>[
        // History filter
        BlocBuilder<ReportsCubit, ReportsState>(
          buildWhen: (
            ReportsState previous,
            ReportsState current,
          ) =>
              previous.generalTabFilterData != current.generalTabFilterData,
          builder: (BuildContext context, ReportsState state) => ListTile(
            shape: InputBorder.none,
            tileColor: kPrimaryColor100,
            contentPadding: horizontalPadding,
            title: Text(
              LocaleKeys.highest_buying_months.tr(),
              style: textTheme.titleMedium,
            ),
            subtitle: Text(
              LocaleKeys.months_with_highest_highest_purchase_rate.tr(),
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor400,
              ),
            ),
            trailing: SizedBox(
              width: 100,
              child: FilterBox(
                title: LocaleKeys.date.tr(),
                onTap: () => CustomBottomSheet.filterDatePicker(
                  context: context,
                  showPredefinedRanges: true,
                  periodFilter: state.generalTabFilterData.periodFilter,
                  startDate: state.generalTabFilterData.startDate,
                  endDate: state.generalTabFilterData.endDate,
                  onConfirm: (DateTime? startDate, DateTime? endDate, PeriodFilter? periodFilter, bool isDateFilterFixed, bool isAllMonthsSelected) {
                    context.read<ReportsCubit>().setGeneralReportFilterData(
                          state.generalTabFilterData.copyWith(
                            startDate: startDate,
                            endDate: endDate,
                            isDateFilterFixed: isDateFilterFixed,
                            isAllMonthsSelected: isAllMonthsSelected,
                            periodFilter: periodFilter,
                            clearPeriodFilter: periodFilter == null,
                          ),
                        );

                        
                  },
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              12,
              20,
              12,
              80,
            ),
            children: <Widget>[
              // Chart
              SizedBox(
                height: 250,
                child: BlocBuilder<ReportsCubit, ReportsState>(
                  buildWhen: (
                    ReportsState previous,
                    ReportsState current,
                  ) =>
                      previous.showingProfitTooltip !=
                      current.showingProfitTooltip,
                  builder: (
                    BuildContext context,
                    ReportsState state,
                  ) {
                    final int showingTooltip = state.showingProfitTooltip;

                    return BarChart(
                      BarChartData(
                        maxY: 500,
                        extraLinesData: ExtraLinesData(
                          horizontalLines: <HorizontalLine>[
                            HorizontalLine(
                              y: 0,
                              color: kWhiteColor200,
                              strokeWidth: 1,
                            ),
                            HorizontalLine(
                              y: 500,
                              color: kWhiteColor200,
                              strokeWidth: 1,
                            ),
                          ],
                        ),
                        borderData: FlBorderData(
                          show: false,
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawHorizontalLine: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (double value) =>
                              const FlLine(
                            color: kWhiteColor200,
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: kEmptyAxisTitles,
                          leftTitles: kEmptyAxisTitles,
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (
                                double value,
                                TitleMeta meta,
                              ) =>
                                  Text(
                                value.round().toString(),
                                style: chartsTextStyle,
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (
                                double value,
                                TitleMeta meta,
                              ) =>
                                  Text(
                                DateTimeUtils.getWeekDayNameFromIndex(
                                      weekDay: value.round(),
                                      languageCode: context.languageCode,
                                    ) ??
                                    '',
                                style: chartsTextStyle,
                              ),
                            ),
                          ),
                        ),
                        barGroups: <BarChartGroupData>[
                          (_ReportsViewState().generateGroupData)(
                            0,
                            100,
                            showingTooltip,
                          ),
                          (_ReportsViewState().generateGroupData)(
                            1,
                            180,
                            showingTooltip,
                          ),
                          (_ReportsViewState().generateGroupData)(
                            2,
                            180,
                            showingTooltip,
                          ),
                          (_ReportsViewState().generateGroupData)(
                            3,
                            280,
                            showingTooltip,
                          ),
                          (_ReportsViewState().generateGroupData)(
                            4,
                            400,
                            showingTooltip,
                          ),
                          (_ReportsViewState().generateGroupData)(
                            5,
                            430,
                            showingTooltip,
                          ),
                          (_ReportsViewState().generateGroupData)(
                            6,
                            480,
                            showingTooltip,
                          ),
                        ].reversed.toList(),
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (
                              BarChartGroupData group,
                            ) =>
                                kPrimaryColor200,
                            tooltipPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 20,
                            ),
                            getTooltipItem: (
                              BarChartGroupData group,
                              int groupIndex,
                              BarChartRodData rod,
                              int rodIndex,
                            ) =>
                                BarTooltipItem(
                              '${rod.toY.toCurrency} $currency',
                              textTheme.titleSmall!.copyWith(
                                color: kDarkWhiteColor500,
                              ),
                              textDirection: textDirection,
                            ),
                          ),
                          touchCallback: (
                            FlTouchEvent event,
                            BarTouchResponse? response,
                          ) {
                            if (response != null &&
                                response.spot != null &&
                                event is FlTapUpEvent) {
                              final int x = response.spot!.touchedBarGroup.x;

                              context
                                  .read<ReportsCubit>()
                                  .updateShowingProfitTooltip(
                                    showingTooltip == x ? -1 : x,
                                  );
                            }
                          },
                          mouseCursorResolver: (
                            FlTouchEvent event,
                            BarTouchResponse? response,
                          ) =>
                              response == null || response.spot == null
                                  ? MouseCursor.defer
                                  : SystemMouseCursors.click,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
