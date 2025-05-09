part of '../reports_view.dart';

class PurchasesTab extends StatelessWidget {
  final EdgeInsetsGeometry horizontalPadding;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;
  final TabController tabController;

  const PurchasesTab({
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

    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (BuildContext context, ReportsState state) {
        final FinancialReport report =
            state.financialReport ?? DummyData.financialReport;

        return Column(
          children: <Widget>[
            // History filter
            ListTile(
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
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  12,
                  60,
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
                          previous.showingPurchaseTooltip !=
                          current.showingPurchaseTooltip,
                      builder: (
                        BuildContext context,
                        ReportsState state,
                      ) {
                        final int showingTooltip = state.showingPurchaseTooltip;

                        return BarChart(
                          BarChartData(
                            maxY: 400,
                            extraLinesData: ExtraLinesData(
                              horizontalLines: <HorizontalLine>[
                                HorizontalLine(
                                  y: 0,
                                  color: kWhiteColor200,
                                  strokeWidth: 1,
                                ),
                                HorizontalLine(
                                  y: 400,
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
                                    DateTimeUtils.getMonthNameFromIndex(
                                          month: value.round(),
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
                            ],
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
                                  final int x =
                                      response.spot!.touchedBarGroup.x;

                                  context
                                      .read<ReportsCubit>()
                                      .updateShowingPurchaseTooltip(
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
                  // Most purchasing specialists
                  InfoCard(
                    title: Text(
                      LocaleKeys.most_purchasing_specialists.tr(),
                    ),
                    body: Column(
                      children: context
                          .read<ReportsCubit>()
                          .state
                          .mostSpecialistsPurchases
                          .map(
                            (User specialist) => Padding(
                              padding: EdgeInsets.only(
                                top: context
                                            .read<ReportsCubit>()
                                            .state
                                            .mostSpecialistsPurchases
                                            .first ==
                                        specialist
                                    ? 0
                                    : 12.0,
                              ),
                              child: InfoCard(
                                bodyPadding: EdgeInsets.zero,
                                titlePadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                title: ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    backgroundColor: kWhiteColor200,
                                    backgroundImage: specialist.imgUrl.isBlank
                                        ? kPersonPlaceholder.image
                                        : CachedNetworkImageProvider(
                                            specialist.imgUrl!,
                                          ),
                                  ),
                                  title: Text(
                                    specialist.name,
                                    style: textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: Text(
                                    specialist.role.isSupervisor
                                        ? LocaleKeys.supervisor.tr()
                                        : LocaleKeys.specialist.tr(),
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: kDarkWhiteColor400,
                                    ),
                                  ),
                                ),
                                body: Column(
                                  children: <Widget>[
                                    SimpleTableRow(
                                      titleWidget:
                                          (_ReportsViewState().getItem)(
                                        textTheme: textTheme,
                                        
                                        title: LocaleKeys.total_income.tr(),
                                        amount: report.totalIncome,
                                        currency: currency,
                                      ),
                                      valueWidget:
                                          (_ReportsViewState().getItem)(
                                        textTheme: textTheme,
                                        
                                        title:
                                            LocaleKeys.total_percentages.tr(),
                                        amount: report.totalPercentagesOfIncome,
                                        currency: currency,
                                      ),
                                    ),
                                    SimpleTableRow(
                                      isDark: true,
                                      titleWidget:
                                          (_ReportsViewState().getItem)(
                                        textTheme: textTheme,
                                        
                                        title: LocaleKeys.total_incentives.tr(),
                                        amount: report.totalIncentives,
                                        currency: currency,
                                      ),
                                      valueWidget:
                                          (_ReportsViewState().getItem)(
                                        textTheme: textTheme,
                                        
                                        title: LocaleKeys.total_deductions.tr(),
                                        amount: report.totalDeductions,
                                        currency: currency,
                                      ),
                                    ),
                                    SimpleTableRow(
                                      titleWidget:
                                          (_ReportsViewState().getItem)(
                                        textTheme: textTheme,
                                        
                                        title: LocaleKeys.total_purchases.tr(),
                                        amount: report.totalPurchases,
                                        currency: currency,
                                      ),
                                      valueWidget:
                                          (_ReportsViewState().getItem)(
                                        textTheme: textTheme,
                                        
                                        title: LocaleKeys.total_salaries.tr(),
                                        amount: report.totalSalaries,
                                        currency: currency,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8.0,
                                      ),
                                      child: DashedLine(
                                        path: Path()..lineTo(500, -1),
                                        color: kWhiteColor200,
                                      ),
                                    ),
                                    SimpleTableRow(
                                      titleWidget: Text(
                                        LocaleKeys.net_income.tr(),
                                        style: textTheme.titleMedium,
                                      ),
                                      valueWidget: MoneyText(
                                        value: report.netIncome,
                                        currency: currency,
                                        valueStyle: textTheme.titleMedium,
                                        currencyStyle: textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
