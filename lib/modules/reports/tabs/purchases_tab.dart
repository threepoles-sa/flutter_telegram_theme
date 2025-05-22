part of '../reports_view.dart';

class PurchasesTab extends StatefulWidget {
  final bool isForSpecialist;
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;
  final TabController tabController;

  const PurchasesTab({
    required this.isForSpecialist,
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
  late final bool isForSpecialist = widget.isForSpecialist;
  late String currency = widget.currency;
  late String dateFormat = widget.dateFormat;
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async {
        final String? error =
            await context.read<ReportsCubit>().fetchPurchasesReport();

        if (error?.isNotBlank ?? false) {
          context.showErrorSnackBar(
            message: error ?? LocaleKeys.error_happened.tr(),
          );
        }
      },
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
                isForSpecialist
                    ? LocaleKeys.overview_of_purchases.tr()
                    : LocaleKeys.overview_of_purchases_salon.tr(),
                style: textTheme.titleMedium,
                softWrap: true,
              ),
              subtitle: Text(
                LocaleKeys.months_with_highest_highest_purchase_rate.tr(),
                softWrap: true,
                style: textTheme.bodyLarge?.copyWith(
                  color: kDarkWhiteColor400,
                ),
              ),
              trailing: SizedBox(
                width: 130,
                child: FilterBox(
                  margin: EdgeInsets.zero,
                  isEnabled: true,
                  title: filter.periodFilter != null
                      ? filter.periodFilter!.title.tr()
                      : '${startDate.formatDate(dateFormat: dateFormat)} - ${endDate.formatDate(dateFormat: dateFormat)}',
                  onTap: () => CustomBottomSheet.filterDatePicker(
                    context: context,
                    showPredefinedRanges: true,
                    maxDate: DateTime.now(),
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
                      final DateTime? startDateX = periodFilter != null
                          ? periodFilter.startDate
                          : startDate;
                      final DateTime endDateX = (periodFilter != null
                              ? periodFilter.endDate
                              : endDate) ??
                          startDateX ??
                          DateTime.now();

                      final int difference =
                          endDateX.difference(startDateX!).inDays;

                      context.read<ReportsCubit>().setPurchasesReportFilterData(
                            filter.copyWith(
                              startDate: startDate,
                              endDate: endDate,
                              isDateFilterFixed: isDateFilterFixed,
                              isAllMonthsSelected: isAllMonthsSelected,
                              periodFilter: periodFilter,
                              clearPeriodFilter: periodFilter == null,
                              groupBy:
                                  difference > 30 ? GroupBy.month : GroupBy.day,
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
            onRefresh: () async {
              final String? error =
                  await context.read<ReportsCubit>().fetchPurchasesReport();

              if (error?.isNotBlank ?? false) {
                context.showErrorSnackBar(
                  message: error ?? LocaleKeys.error_happened.tr(),
                );

                return IndicatorResult.fail;
              }
              return IndicatorResult.success;
            },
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
                                current.showingPurchaseTooltip ||
                            previous.purchasesTabFilterData !=
                                current.purchasesTabFilterData ||
                            previous.purchasesBarChartTabReportStatus !=
                                current.purchasesBarChartTabReportStatus ||
                            previous.purchasesBarChartTabReport !=
                                current.purchasesBarChartTabReport,
                        builder: (
                          BuildContext context,
                          ReportsState state,
                        ) {
                          final bool isShimmering = state
                                  .purchasesBarChartTabReportStatus.isLoading &&
                              state.purchasesBarChartTabReport == null;
                          final Map<DateTime, double>? report =
                              state.purchasesBarChartTabReport?.barChartData ??
                                  (isShimmering
                                      ? DummyData.financialReport.barChartData
                                      : <DateTime, double>{});
                          final bool isGroupByDay =
                              state.purchasesTabFilterData.groupBy?.isDay ??
                                  true;
                          final int showingTooltip =
                              state.showingPurchaseTooltip;
                          final List<BarChartGroupData> barGroups =
                              (_ReportsViewState().buildBarGroups)(
                            report: report,
                            showingTooltip: showingTooltip,
                          );

                          return Skeletonizer(
                            enabled: isShimmering,
                            child: Skeleton.shade(
                              child: BarChart(
                                BarChartData(
                                  extraLinesData: ExtraLinesData(
                                    horizontalLines: <HorizontalLine>[
                                      HorizontalLine(
                                        y: 0,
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
                                        ) {
                                          final String label =
                                              (_ReportsViewState().getBarLabel)(
                                            barIndex: value.toInt() - 1,
                                            barGroups: barGroups,
                                            report: report,
                                            isGroupByDay: isGroupByDay,
                                          );
                                          return SideTitleWidget(
                                            meta: meta,
                                            angle: -0.5,
                                            space: 14,
                                            child: Text(
                                              label,
                                              style: widget.chartsTextStyle,
                                              textDirection: TextDirection.ltr,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  barTouchData: BarTouchData(
                                    enabled: true,
                                    touchTooltipData: BarTouchTooltipData(
                                      getTooltipColor: (
                                        BarChartGroupData group,
                                      ) =>
                                          kPrimaryColor200,
                                      tooltipPadding:
                                          const EdgeInsets.symmetric(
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
                                        // final spot = response.spot!;
                                        // final int index = report?.
                                        // // .showingTooltipIndicators[spot.touchedRodDataIndex];
                                        // logger.i(
                                        //   'PurchasesTab: x: $x, showingTooltip: $showingTooltip',
                                        // );

                                        // context
                                        //     .read<ReportsCubit>()
                                        //     .updateShowingPurchaseTooltip(0);
                                      }
                                    },
                                    mouseCursorResolver: (
                                      FlTouchEvent event,
                                      BarTouchResponse? response,
                                    ) =>
                                        response == null ||
                                                response.spot == null
                                            ? MouseCursor.defer
                                            : SystemMouseCursors.click,
                                  ),
                                  barGroups: barGroups,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                const SliverGap(20),

                // Most purchasing specialists
                SliverToBoxAdapter(
                  child: BlocBuilder<ReportsCubit, ReportsState>(
                    buildWhen: (ReportsState previous, ReportsState current) =>
                        previous.usersPurchasesStatus !=
                            current.usersPurchasesStatus ||
                        previous.usersPurchases != current.usersPurchases,
                    builder: (BuildContext context, ReportsState state) {
                      final bool isShimmering =
                          state.usersPurchasesStatus.isLoading &&
                              state.usersPurchases == null;
                      final List<FinancialReport> usersPurchases =
                          state.usersPurchases ??
                              (isShimmering
                                  ? List<FinancialReport>.filled(
                                      isForSpecialist ? 1 : 5,
                                      DummyData.financialReport,
                                    )
                                  : <FinancialReport>[]);

                      return Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                        child: InfoCard(
                          title: Text(
                            LocaleKeys.most_purchasing.tr(),
                          ),
                          body: usersPurchases.isEmpty && !isShimmering
                              ? const EmptyDataWidget()
                              : Column(
                                  spacing: 16,
                                  children: usersPurchases.map(
                                    (FinancialReport specialistReport) {
                                      final User specialist =
                                          specialistReport.user ?? kNullUser;

                                      return Material(
                                        color: kWhiteColor,
                                        child: Skeletonizer(
                                          enabled: state.usersPurchasesStatus
                                                  .isLoading &&
                                              state.usersPurchases == null,
                                          child: ListTile(
                                            shape: const RoundedRectangleBorder(
                                              side: BorderSide(
                                                width: 1,
                                                color: kWhiteColor200,
                                              ),
                                              borderRadius: kDefaultRadius,
                                            ),
                                            leading: Skeleton.shade(
                                              child: CircleAvatar(
                                                radius: 20,
                                                backgroundColor: kWhiteColor200,
                                                backgroundImage: specialist
                                                        .imgUrl.isBlank
                                                    ? kPersonPlaceholder.image
                                                    : CachedNetworkImageProvider(
                                                        specialist.imgUrl ?? '',
                                                      ),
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
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: <Widget>[
                                                // Name
                                                Flexible(
                                                  child: Text(
                                                    specialist.name,
                                                    softWrap: true,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),

                                                // Total purchases
                                                Flexible(
                                                  child: MoneyText(
                                                    currency: currency,
                                                    value: specialistReport
                                                        .totalPurchases,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            subtitle: Skeleton.keep(
                                              child: Row(
                                                spacing: 8,
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: <Widget>[
                                                  // Role
                                                  Flexible(
                                                    child: Text(
                                                      specialist.role.isAdmin
                                                          ? LocaleKeys.salon
                                                              .tr()
                                                          : specialist.role
                                                                  .isSupervisor
                                                              ? LocaleKeys
                                                                  .supervisor
                                                                  .tr()
                                                              : LocaleKeys
                                                                  .specialist
                                                                  .tr(),
                                                      softWrap: true,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),

                                                  // Title
                                                  Flexible(
                                                    child: Text(
                                                      LocaleKeys.total_purchases
                                                          .tr(),
                                                      softWrap: true,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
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
