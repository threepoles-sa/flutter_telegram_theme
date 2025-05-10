part of '../reports_view.dart';

class PurchasesTab extends StatefulWidget {
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;
  final TabController tabController;

  const PurchasesTab({
    required this.dateFormat,
    required this.currency,
    required this.chartsTextStyle,
    required this.textDirection,
    required this.tabController,
    super.key,
  });

  @override
  State<PurchasesTab> createState() => _PurchasesTabState();
}

class _PurchasesTabState extends State<PurchasesTab>
    with AutomaticKeepAliveClientMixin {
  late String currency = widget.currency;
  late String dateFormat = widget.dateFormat;
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context
          .read<ReportsCubit>()
          .retrievePurchasesReport()
          .then((String? error) {
        error.isNotBlank && context.mounted
            ? context.showErrorSnackBar(
                message: error ?? LocaleKeys.error_happened.tr(),
              )
            : null;
      }),
    );
  }

  @override
  void didUpdateWidget(covariant PurchasesTab oldWidget) {
    if (oldWidget.dateFormat != widget.dateFormat ||
        oldWidget.currency != widget.currency) {
      setState(() {
        dateFormat = widget.dateFormat;
        currency = widget.currency;
      });
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final TextTheme textTheme = context.textTheme;

    return Column(
      children: <Widget>[
        // History filter
        BlocBuilder<ReportsCubit, ReportsState>(
          buildWhen: (ReportsState previous, ReportsState current) =>
              previous.purchasesTabFilterData != current.purchasesTabFilterData,
          builder: (BuildContext context, ReportsState state) {
            final FilterData filter = state.purchasesTabFilterData;
            final DateTime startDate = (filter.periodFilter != null
                    ? filter.periodFilter!.startDate
                    : filter.startDate) ??
                DateTime.now().copyWith(day: 1);
            final DateTime endDate = (filter.periodFilter != null
                    ? filter.periodFilter!.endDate
                    : filter.endDate) ??
                DateTime.now();
            return ListTile(
              shape: InputBorder.none,
              tileColor: kTransparent,
              contentPadding: EdgeInsets.zero,
              title: Text(
                LocaleKeys.highest_buying_months.tr(),
                style: textTheme.titleMedium,
              ),
              subtitle: DefaultTextStyle(
                style: textTheme.bodyLarge?.copyWith(
                      color: kDarkWhiteColor400,
                    ) ??
                    const TextStyle(
                      color: kDarkWhiteColor400,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                child: Text(
                  LocaleKeys.months_with_highest_highest_purchase_rate.tr(),
                  softWrap: true,
                ),
              ),
              trailing: SizedBox(
                width: 140,
                child: FilterBox(
                  margin: EdgeInsets.zero,
                  isEnabled: true,
                  title:
                      '${startDate.formatDate(dateFormat: dateFormat)} - ${endDate.formatDate(dateFormat: dateFormat)}',
                  onTap: () => CustomBottomSheet.filterDatePicker(
                    context: context,
                    showPredefinedRanges: true,
                    isDateFilterFixed: filter.isDateFilterFixed,
                    periodFilter: filter.periodFilter,
                    startDate: filter.startDate,
                    endDate: filter.endDate,
                    onConfirm: (
                      DateTime? startDate,
                      DateTime? endDate,
                      PeriodFilter? periodFilter,
                      bool isDateFilterFixed,
                      bool isAllMonthsSelected,
                    ) {
                      context.read<ReportsCubit>().setPurchasesReportFilterData(
                            filter.copyWith(
                              startDate: startDate,
                              endDate: endDate,
                              isDateFilterFixed: isDateFilterFixed,
                              isAllMonthsSelected: isAllMonthsSelected,
                              periodFilter: periodFilter,
                              clearPeriodFilter: periodFilter == null,
                            ),
                          );

                      easyRefreshController.callRefresh();
                    },
                  ),
                ),
              ),
            );
          },
        ),

        // Body
        Expanded(
          child: EasyRefresh.builder(
            controller: easyRefreshController,
            refreshOnStart: false,
            scrollController: scrollController,
            resetAfterRefresh: true,
            callRefreshOverOffset: 100,
            scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                const BouncingScrollBehavior(),
            onRefresh: () async {},
            header: ClassicHeader(
              position: IndicatorPosition.locator,
              showMessage: false,
              safeArea: true,
              clamping: false,
              spacing: 0,
              triggerOffset: 46,
              textBuilder: (
                BuildContext context,
                IndicatorState state,
                String text,
              ) =>
                  Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                child: Text(
                  text,
                  style: textTheme.titleMedium?.copyWith(
                    color: kDarkWhiteColor500,
                  ),
                ),
              ),
              dragText: LocaleKeys.pull_to_refresh.tr(),
              armedText: LocaleKeys.drop_to_refresh.tr(),
              readyText: LocaleKeys.refreshing.tr(),
              processingText: LocaleKeys.refreshing.tr(),
              processedText: LocaleKeys.refreshed_successfully.tr(),
              failedText: LocaleKeys.failed_refreshed.tr(),
              noMoreText: LocaleKeys.no_more_data.tr(),
              messageText: LocaleKeys.loading.tr(),
            ),
            childBuilder: (
              BuildContext context,
              ScrollPhysics physics,
            ) =>
                CustomScrollView(
              physics: physics,
              controller: scrollController,
              slivers: <Widget>[
                const HeaderLocator.sliver(clearExtent: false),
                // Chart
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 60, 12, 0),
                    child: SizedBox(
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
                          final int showingTooltip =
                              state.showingPurchaseTooltip;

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
                                      style: widget.chartsTextStyle,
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
                                      style: widget.chartsTextStyle,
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
                                    '${rod.toY.toCurrency} ${widget.currency}',
                                    textTheme.titleSmall!.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                    textDirection: widget.textDirection,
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
                  ),
                ),

                // Most purchasing specialists
                SliverToBoxAdapter(
                  child: BlocBuilder<ReportsCubit, ReportsState>(
                    buildWhen: (ReportsState previous, ReportsState current) =>
                        previous.purchasesTabStatus !=
                            current.purchasesTabStatus ||
                        previous.usersPurchases != current.usersPurchases,
                    builder: (BuildContext context, ReportsState state) {
                      final List<FinancialReport> usersPurchases =
                          List<FinancialReport>.filled(
                        5,
                        DummyData.financialReport,
                      );

                      return Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                        child: InfoCard(
                          title: Text(
                            LocaleKeys.most_purchasing_specialists.tr(),
                          ),
                          body: Column(
                            spacing: 16,
                            children: usersPurchases.map(
                              (FinancialReport specialistReport) {
                                final User specialist =
                                    specialistReport.user ?? kNullUser;

                                return Material(
                                  color:
                                      kWhiteColor, // or any color to make the shape visible

                                  child: ListTile(
                                    shape: const RoundedRectangleBorder(
                                      side: BorderSide(
                                        width: 1,
                                        color: kWhiteColor200,
                                      ),
                                      borderRadius: kDefaultRadius,
                                    ),
                                    leading: CircleAvatar(
                                      radius: 20,
                                      backgroundImage:
                                          CachedNetworkImageProvider(
                                        specialist.imgUrl ?? '',
                                      ),
                                    ),
                                    titleTextStyle:
                                        textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                    subtitleTextStyle:
                                        textTheme.bodyLarge?.copyWith(
                                      color: kWhiteColor200,
                                    ),
                                    title: Row(
                                      spacing: 8,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        // Name
                                        Flexible(
                                          child: Text(
                                            specialist.name,
                                            softWrap: true,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),

                                        // Total purchases
                                        Flexible(
                                          child: MoneyText(
                                            currency: currency,
                                            value:
                                                specialistReport.totalPurchases,
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Row(
                                      spacing: 8,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        // Role
                                        Flexible(
                                          child: Text(
                                            specialist.role.isSupervisor
                                                ? LocaleKeys.supervisor.tr()
                                                : LocaleKeys.specialist.tr(),
                                            softWrap: true,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),

                                        // Title
                                        Flexible(
                                          child: Text(
                                            LocaleKeys.total_purchases.tr(),
                                            softWrap: true,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ).toList(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
//  InfoCard(
//                                     isShimmering:
//                                         state.purchasesTabStatus.isLoading &&
//                                             state.usersPurchases == null,
//                                     bodyPadding: EdgeInsets.zero,
//                                     titlePadding: const EdgeInsets.symmetric(
//                                       horizontal: 12,
//                                     ),
//                                     title: ListTile(
//                                       contentPadding: EdgeInsets.zero,
//                                       leading: CircleAvatar(
//                                         backgroundColor: kWhiteColor200,
//                                         backgroundImage:
//                                             specialist.imgUrl.isBlank
//                                                 ? kPersonPlaceholder.image
//                                                 : CachedNetworkImageProvider(
//                                                     specialist.imgUrl!,
//                                                   ),
//                                       ),
//                                       title: Text(
//                                         specialist.name,
//                                         style: textTheme.bodyLarge?.copyWith(
//                                           fontWeight: FontWeight.w500,
//                                         ),
//                                       ),
//                                       subtitle: Text(
//                                         specialist.role.isSupervisor
//                                             ? LocaleKeys.supervisor.tr()
//                                             : LocaleKeys.specialist.tr(),
//                                         style: textTheme.bodyLarge?.copyWith(
//                                           color: kDarkWhiteColor400,
//                                         ),
//                                       ),
//                                     ),
//                                     body: Column(
//                                       children: <Widget>[
//                                         SimpleTableRow(
//                                           titleWidget:
//                                               (_ReportsViewState().getItem)(
//                                             textTheme: textTheme,
//                                             title: LocaleKeys.total_income.tr(),
//                                             amount: report.totalIncome,
//                                             currency: widget.currency,
//                                           ),
//                                           valueWidget:
//                                               (_ReportsViewState().getItem)(
//                                             textTheme: textTheme,
//                                             title: LocaleKeys.total_percentages
//                                                 .tr(),
//                                             amount:
//                                                 report.totalPercentagesOfIncome,
//                                             currency: widget.currency,
//                                           ),
//                                         ),
//                                         SimpleTableRow(
//                                           isDark: true,
//                                           titleWidget:
//                                               (_ReportsViewState().getItem)(
//                                             textTheme: textTheme,
//                                             title: LocaleKeys.total_incentives
//                                                 .tr(),
//                                             amount: report.totalIncentives,
//                                             currency: widget.currency,
//                                           ),
//                                           valueWidget:
//                                               (_ReportsViewState().getItem)(
//                                             textTheme: textTheme,
//                                             title: LocaleKeys.total_deductions
//                                                 .tr(),
//                                             amount: report.totalDeductions,
//                                             currency: widget.currency,
//                                           ),
//                                         ),
//                                         SimpleTableRow(
//                                           titleWidget:
//                                               (_ReportsViewState().getItem)(
//                                             textTheme: textTheme,
//                                             title:
//                                                 LocaleKeys.total_purchases.tr(),
//                                             amount: report.totalPurchases,
//                                             currency: widget.currency,
//                                           ),
//                                           valueWidget:
//                                               (_ReportsViewState().getItem)(
//                                             textTheme: textTheme,
//                                             title:
//                                                 LocaleKeys.total_salaries.tr(),
//                                             amount: report.totalSalaries,
//                                             currency: widget.currency,
//                                           ),
//                                         ),
//                                         Padding(
//                                           padding: const EdgeInsets.symmetric(
//                                             vertical: 8.0,
//                                           ),
//                                           child: DashedLine(
//                                             path: Path()..lineTo(500, -1),
//                                             color: kWhiteColor200,
//                                           ),
//                                         ),
//                                         SimpleTableRow(
//                                           titleWidget: Text(
//                                             LocaleKeys.net_income.tr(),
//                                             style: textTheme.titleMedium,
//                                           ),
//                                           valueWidget: MoneyText(
//                                             value: report.netIncome,
//                                             currency: widget.currency,
//                                             valueStyle: textTheme.titleMedium,
//                                             currencyStyle:
//                                                 textTheme.titleMedium,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
