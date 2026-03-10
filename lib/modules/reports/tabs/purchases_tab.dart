part of '../reports_view.dart';

class PurchasesTab extends StatefulWidget {
  final bool isForSpecialist;
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;
  final TabController tabController;
  final ShareekEventTags eventTags;
  final EventSender? eventSender;

  const PurchasesTab({
    required this.isForSpecialist,
    required this.dateFormat,
    required this.currency,
    required this.chartsTextStyle,
    required this.textDirection,
    required this.tabController,
    required this.eventTags,
    this.eventSender,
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
  void dispose() {
    easyRefreshController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final TextTheme textTheme = context.textTheme;

    return Column(
      spacing: 20,
      children: <Widget>[
        _PurchasesFilterHeader(
          isForSpecialist: isForSpecialist,
          dateFormat: dateFormat,
          currency: currency,
          chartsTextStyle: widget.chartsTextStyle,
          tabController: widget.tabController,
          easyRefreshController: easyRefreshController,
          eventTags: widget.eventTags,
          eventSender: widget.eventSender,
        ),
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
              widget.eventSender?.addEvent(
                AnalyticsEvent(
                  widget.eventTags.itemClicked,
                  properties: <String, dynamic>{
                    'item_type': 'report_tab',
                    'tab_type': 'purchases',
                    'action': 'refresh',
                  },
                ),
              );
              final String? error = await context
                  .read<ReportsCubit>()
                  .fetchPurchasesReport();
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
              textBuilder:
                  (BuildContext context, IndicatorState state, String text) =>
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          text,
                          style: textTheme.titleMedium?.copyWith(
                            color: context.appColors.onSurfaceHint,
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
            childBuilder: (BuildContext context, ScrollPhysics physics) =>
                CustomScrollView(
                  physics: physics,
                  controller: scrollController,
                  slivers: <Widget>[
                    const HeaderLocator.sliver(clearExtent: false),
                    // Chart
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 80),
                        child: SizedBox(
                          height: 250,
                          child: _PurchasesBarChart(
                            dateFormat: dateFormat,
                            currency: currency,
                            chartsTextStyle: widget.chartsTextStyle,
                            textDirection: widget.textDirection,
                          ),
                        ),
                      ),
                    ),
                    const SliverGap(40),
                    // Most purchasing specialists
                    SliverToBoxAdapter(
                      child: _MostPurchasingSpecialistsCard(
                        isForSpecialist: isForSpecialist,
                        currency: currency,
                      ),
                    ),

                    const SliverGap(80),
                  ],
                ).withPremiumOverlay(),
          ),
        ),
      ],
    );
  }
}

/// Header widget for the purchases filter and title.
class _PurchasesFilterHeader extends StatelessWidget {
  final bool isForSpecialist;
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TabController tabController;
  final EasyRefreshController easyRefreshController;
  final ShareekEventTags eventTags;
  final EventSender? eventSender;

  const _PurchasesFilterHeader({
    required this.isForSpecialist,
    required this.dateFormat,
    required this.currency,
    required this.chartsTextStyle,
    required this.tabController,
    required this.easyRefreshController,
    required this.eventTags,
    this.eventSender,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return BlocBuilder<ReportsCubit, ReportsState>(
      buildWhen: (ReportsState previous, ReportsState current) =>
          previous.purchasesTabFilterData != current.purchasesTabFilterData,
      builder: (BuildContext context, ReportsState state) {
        final FilterData filter = state.purchasesTabFilterData;
        final DateTime startDate =
            (filter.periodFilter != null
                ? filter.periodFilter!.startDate
                : filter.startDate) ??
            DateTime.now().copyWith(day: 1);
        final DateTime endDate =
            (filter.periodFilter != null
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
              color: context.appColors.secondary,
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
              onTap: () => PremiumHelper.wrapMethodWithPremium(() {
                eventSender?.addEvent(
                  AnalyticsEvent(
                    eventTags.itemClicked,
                    properties: <String, dynamic>{
                      'item_type': 'report_filter',
                      'filter_type': 'purchases',
                      'filter': filter.toString(),
                    },
                  ),
                );
                CustomBottomSheet.filterDatePicker(
                  context: context,
                  showPredefinedRanges: true,
                  maxDate: DateTime.now(),
                  isDateFilterFixed: filter.isDateFilterFixed,
                  periodFilter: filter.periodFilter,
                  startDate: filter.startDate,
                  endDate: filter.endDate,

                  // Defaults to restore when Reset is tapped (cubit initial defaults)
                  defaultIsDateFilterFixed: true,
                  defaultIsAllMonthsSelected: true,
                  defaultPeriodFilter: PeriodFilter.currentMonth,
                  defaultStartDate: PeriodFilter.currentMonth.startDate,
                  defaultEndDate: PeriodFilter.currentMonth.endDate,

                  onConfirm:
                      (
                        DateTime? startDate,
                        DateTime? endDate,
                        PeriodFilter? periodFilter,
                        bool isDateFilterFixed,
                        bool isAllMonthsSelected,
                      ) {
                        eventSender?.addEvent(
                          AnalyticsEvent(
                            eventTags.itemClicked,
                            properties: <String, dynamic>{
                              'item_type': 'report_filter',
                              'filter_type': 'purchases',
                              'action': 'confirm',
                              'filter': filter.toString(),
                              'start_date': startDate?.toIso8601String(),
                              'end_date': endDate?.toIso8601String(),
                              'period_filter': periodFilter?.toString(),
                            },
                          ),
                        );
                        final DateTime? startDateX = periodFilter != null
                            ? periodFilter.startDate
                            : startDate;
                        final DateTime endDateX =
                            (periodFilter != null
                                ? periodFilter.endDate
                                : endDate) ??
                            startDateX ??
                            DateTime.now();
                        final int difference = endDateX
                            .difference(startDateX!)
                            .inDays;
                        context
                            .read<ReportsCubit>()
                            .setPurchasesReportFilterData(
                              filter.copyWith(
                                startDate: startDate,
                                endDate: endDate,
                                isDateFilterFixed: isDateFilterFixed,
                                isAllMonthsSelected: isAllMonthsSelected,
                                periodFilter: periodFilter,
                                clearPeriodFilter: periodFilter == null,
                                groupBy: difference > 30
                                    ? GroupBy.month
                                    : GroupBy.day,
                              ),
                            );
                        easyRefreshController.callRefresh();
                      },
                );
              }, context: context),
            ),
          ),
        );
      },
    );
  }
}

/// Widget for the purchases bar chart.
class _PurchasesBarChart extends StatelessWidget {
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;

  const _PurchasesBarChart({
    required this.dateFormat,
    required this.currency,
    required this.chartsTextStyle,
    required this.textDirection,
  });

  @override
  Widget build(BuildContext context) => BlocBuilder<ReportsCubit, ReportsState>(
    buildWhen: (ReportsState previous, ReportsState current) =>
        previous.showingPurchaseTooltip != current.showingPurchaseTooltip ||
        previous.purchasesTabFilterData != current.purchasesTabFilterData ||
        previous.purchasesBarChartTabReportStatus !=
            current.purchasesBarChartTabReportStatus ||
        previous.purchasesBarChartTabReport !=
            current.purchasesBarChartTabReport ||
        previous.isPurchasesBarChartTabUnauthorized !=
            current.isPurchasesBarChartTabUnauthorized,
    builder: (BuildContext context, ReportsState state) {
      // Hide section if unauthorized or data is null after loading
      if (state.isPurchasesBarChartTabUnauthorized ||
          (state.purchasesBarChartTabReportStatus.isFailure &&
              state.purchasesBarChartTabReport == null)) {
        return const SizedBox.shrink();
      }
      final bool isShimmering =
          state.purchasesBarChartTabReportStatus.isLoading &&
          state.purchasesBarChartTabReport == null;
      final Map<DateTime, double>? report =
          state.purchasesBarChartTabReport?.barChartData ??
          (isShimmering
              ? DummyData.financialReport.barChartData
              : <DateTime, double>{});
      final bool isGroupByDay =
          state.purchasesTabFilterData.groupBy?.isDay ?? true;
      final int showingTooltip = state.showingPurchaseTooltip;
      final Tuple2<List<BarChartGroupData>, Map<int, List<DateTime>>>
      barGroupsWithDates = (_ReportsViewState().buildBarGroupsWithDates)(
        report: report,
        showingTooltip: showingTooltip,
        barColor: context.appColors.primary,
      );
      final List<BarChartGroupData> barGroups = barGroupsWithDates.value1;
      final Map<int, List<DateTime>> groupToDates = barGroupsWithDates.value2;

      return Skeletonizer(
        enabled: isShimmering,
        child: Skeleton.shade(
          child: BarChart(
            BarChartData(
              extraLinesData: ExtraLinesData(
                horizontalLines: <HorizontalLine>[
                  HorizontalLine(
                    y: 0,
                    color: context.appColors.outline,
                    strokeWidth: 1,
                  ),
                ],
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawHorizontalLine: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (double value) =>
                    FlLine(color: context.appColors.outline, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles: kEmptyAxisTitles,
                leftTitles: kEmptyAxisTitles,
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    maxIncluded: false,
                    reservedSize: 28,
                    getTitlesWidget: (double value, TitleMeta meta) =>
                        Text(value.round().toString(), style: chartsTextStyle),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 100,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final String label = (_ReportsViewState().getBarLabel)(
                        barIndex: value.toInt() - 1,
                        barGroups: barGroups,
                        report: report,
                        isGroupByDay: isGroupByDay,
                      );
                      return SideTitleWidget(
                        meta: meta,
                        // angle: -0.5,
                        space: 14,
                        child: Text(
                          label,
                          style: chartsTextStyle,
                          textAlign: TextAlign.center,
                          maxLines: 4,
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
                  getTooltipColor: (BarChartGroupData group) =>
                      context.appColors.primaryContainer,
                  tooltipPadding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 20,
                  ),
                  getTooltipItem:
                      (
                        BarChartGroupData group,
                        int groupIndex,
                        BarChartRodData rod,
                        int rodIndex,
                      ) {
                        String dateLabel = '';
                        final List<DateTime> dates =
                            groupToDates[group.x] ?? <DateTime>[];
                        if (dates.isNotEmpty) {
                          // Show only the date for the selected bar (rodIndex)
                          final DateTime date = dates.length > rodIndex
                              ? dates[rodIndex]
                              : dates.first;
                          dateLabel = date.formatDate(dateFormat: dateFormat);
                        }
                        return BarTooltipItem(
                          '${rod.toY.toCurrency} $currency\n$dateLabel',
                          Theme.of(context).textTheme.titleSmall!.copyWith(
                            color: context.appColors.onSurfaceHint,
                          ),
                          textDirection: textDirection,
                        );
                      },
                ),
                touchCallback: (FlTouchEvent event, BarTouchResponse? response) {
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
                mouseCursorResolver:
                    (FlTouchEvent event, BarTouchResponse? response) =>
                        response == null || response.spot == null
                        ? MouseCursor.defer
                        : SystemMouseCursors.click,
              ),
              barGroups: barGroups,
            ),
          ),
        ),
      );
    },
  );
}

/// Widget for the most purchasing specialists card list.
class _MostPurchasingSpecialistsCard extends StatelessWidget {
  final bool isForSpecialist;
  final String currency;
  const _MostPurchasingSpecialistsCard({
    required this.isForSpecialist,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return BlocBuilder<ReportsCubit, ReportsState>(
      buildWhen: (ReportsState previous, ReportsState current) =>
          previous.usersPurchasesStatus != current.usersPurchasesStatus ||
          previous.usersPurchases != current.usersPurchases ||
          previous.isUsersPurchasesUnauthorized !=
              current.isUsersPurchasesUnauthorized,
      builder: (BuildContext context, ReportsState state) {
        // Hide section if unauthorized or data is null after loading
        if (state.isUsersPurchasesUnauthorized ||
            (state.usersPurchasesStatus.isFailure &&
                state.usersPurchases == null)) {
          return const SizedBox.shrink();
        }
        final bool isShimmering =
            state.usersPurchasesStatus.isLoading &&
            state.usersPurchases == null;
        final List<FinancialReport>? actualUsersPurchases =
            state.usersPurchases;
        final List<FinancialReport> displayUsersPurchases =
            actualUsersPurchases ??
            (isShimmering
                ? List<FinancialReport>.filled(
                    isForSpecialist ? 1 : 5,
                    DummyData.financialReport,
                  )
                : <FinancialReport>[]);

        return InfoCard(
          titleBackgroundColor: context.appColors.infoCardHeader,
          backgroundColor: context.appColors.surface,
          title: Text(
            isForSpecialist
                ? LocaleKeys.purchases.tr()
                : LocaleKeys.most_purchasing.tr(),
          ),
          body: displayUsersPurchases.isEmpty && !isShimmering
              ? const EmptyDataWidget()
              : Column(
                  spacing: 16,
                  children: displayUsersPurchases.asMap().entries.map((
                    MapEntry<int, FinancialReport> entry,
                  ) {
                    final FinancialReport specialistReport = entry.value;
                    final FinancialReport? actualSpecialistReport =
                        actualUsersPurchases != null &&
                            entry.key < actualUsersPurchases.length
                        ? actualUsersPurchases[entry.key]
                        : null;
                    final User specialist = specialistReport.user ?? kNullUser;

                    // Build conditional rows for this specialist
                    final List<Widget> specialistRows = <Widget>[
                      // Row 1: Paid with Cards & Paid Cash
                      if (isShimmering ||
                          actualSpecialistReport?.paidWithCards != null ||
                          actualSpecialistReport?.paidCash != null)
                        SimpleTableRow(
                          expanded: true,
                          titleWidget:
                              (isShimmering ||
                                  actualSpecialistReport?.paidWithCards != null)
                              ? (_ReportsViewState().getItem)(
                                  context: context,
                                  textTheme: textTheme,
                                  title: LocaleKeys.paid_with_cards.tr(),
                                  amount: specialistReport.paidWithCards,
                                  currency: currency,
                                )
                              : const SizedBox.shrink(),
                          valueWidget:
                              (isShimmering ||
                                  actualSpecialistReport?.paidCash != null)
                              ? (_ReportsViewState().getItem)(
                                  context: context,
                                  textTheme: textTheme,
                                  title: LocaleKeys.paid_cash.tr(),
                                  amount: specialistReport.paidCash,
                                  currency: currency,
                                )
                              : const SizedBox.shrink(),
                        ),
                      // Total Purchases row
                      if (isShimmering ||
                          actualSpecialistReport?.totalPurchases !=
                              null) ...<Widget>[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: DashedLine(
                            path: Path()..lineTo(500, -1),
                            color: context.appColors.outline,
                          ),
                        ),
                        SimpleTableRow(
                          expanded: true,
                          titleWidget: Text(
                            LocaleKeys.total_purchases.tr(),
                            style: textTheme.titleMedium,
                          ),
                          valueWidget: MoneyText(
                            value: specialistReport.totalPurchases,
                            currency: currency,
                            valueStyle: textTheme.titleMedium,
                            currencyStyle: textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ];

                    return InfoCard(
                      isShimmering: isShimmering,
                      titleBackgroundColor: context.appColors.infoCardHeader,
                      backgroundColor: context.appColors.surface,
                      bodyPadding: EdgeInsets.zero,
                      titlePadding: const EdgeInsets.symmetric(horizontal: 12),
                      title: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: context.appColors.outline,
                          backgroundImage: specialist.imgUrl.isBlank
                              ? kPersonPlaceholder.image
                              : CachedNetworkImageProvider(specialist.imgUrl!),
                        ),
                        title: Text(
                          specialist.name,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: RoleChips(roles: specialist.roles),
                        ),
                      ),
                      body: Column(children: specialistRows),
                    );
                  }).toList(),
                ),
        );
      },
    );
  }
}
