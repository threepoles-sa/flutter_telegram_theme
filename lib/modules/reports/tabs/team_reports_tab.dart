part of '../reports_view.dart';

class FinancialManagementTab extends StatefulWidget {
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;
  final TabController tabController;
  final ShareekEventTags eventTags;
  final EventSender? eventSender;

  const FinancialManagementTab({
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
  State<FinancialManagementTab> createState() => _FinancialManagementTabState();
}

/// Main tab for financial management reports.
class _FinancialManagementTabState extends State<FinancialManagementTab>
    with AutomaticKeepAliveClientMixin {
  late String currency = widget.currency;
  late String dateFormat = widget.dateFormat;
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Fetch financial summary when tab loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsCubit>().fetchFinancialSummary();
    });
  }

  @override
  void didUpdateWidget(covariant FinancialManagementTab oldWidget) {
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
        _FinancialFilterHeader(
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
                    'tab_type': 'financial',
                    'action': 'refresh',
                  },
                ),
              );
              final String? error = await context
                  .read<ReportsCubit>()
                  .fetchFinancialReport();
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
                    // Financial Summary moved to its own tab
                    // Chart
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 100),
                        child: SizedBox(
                          height: 250,
                          child: _FinancialBarChart(
                            dateFormat: dateFormat,
                            currency: currency,
                            chartsTextStyle: widget.chartsTextStyle,
                            textDirection: widget.textDirection,
                          ),
                        ),
                      ),
                    ),
                    const SliverGap(40),
                    // Most revenue specialists
                    SliverToBoxAdapter(
                      child: _MostRevenueSpecialistsCard(currency: currency),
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

/// Header widget for the financial filter and title.
class _FinancialFilterHeader extends StatelessWidget {
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TabController tabController;
  final EasyRefreshController easyRefreshController;
  final ShareekEventTags eventTags;
  final EventSender? eventSender;

  const _FinancialFilterHeader({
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
          previous.financialTabFilterData != current.financialTabFilterData,
      builder: (BuildContext context, ReportsState state) {
        final FilterData filter = state.financialTabFilterData;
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
          title: Text(
            LocaleKeys.income_overview.tr(),
            style: textTheme.titleMedium,
          ),
          subtitle: Text(
            LocaleKeys.income_overview_salon.tr(),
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
                      'filter_type': 'financial',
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
                        final DateTime? startDateX = periodFilter != null
                            ? periodFilter.startDate
                            : startDate;
                        final DateTime? endDateX = periodFilter != null
                            ? periodFilter.endDate
                            : endDate;

                        final int difference = (endDateX ?? DateTime.now())
                            .difference(startDateX ?? DateTime.now())
                            .inDays;

                        context
                            .read<ReportsCubit>()
                            .setFinancialReportFilterData(
                              state.financialTabFilterData.copyWith(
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

                        // Call refresh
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

/// Widget for the financial bar chart.
class _FinancialBarChart extends StatelessWidget {
  final String dateFormat;
  final String currency;
  final TextStyle? chartsTextStyle;
  final TextDirection textDirection;

  const _FinancialBarChart({
    required this.dateFormat,
    required this.currency,
    required this.chartsTextStyle,
    required this.textDirection,
  });

  @override
  Widget build(BuildContext context) => BlocBuilder<ReportsCubit, ReportsState>(
    buildWhen: (ReportsState previous, ReportsState current) =>
        previous.showingProfitTooltip != current.showingProfitTooltip ||
        previous.financialTabFilterData != current.financialTabFilterData ||
        previous.revenueBarChartTabReportStatus !=
            current.revenueBarChartTabReportStatus ||
        previous.revenueBarChartTabReport != current.revenueBarChartTabReport ||
        previous.isRevenueBarChartTabUnauthorized !=
            current.isRevenueBarChartTabUnauthorized,
    builder: (BuildContext context, ReportsState state) {
      // Hide section if unauthorized or data is null after loading
      if (state.isRevenueBarChartTabUnauthorized ||
          (state.revenueBarChartTabReportStatus.isFailure &&
              state.revenueBarChartTabReport == null)) {
        return const SizedBox.shrink();
      }
      final int showingTooltip = state.showingProfitTooltip;
      final bool isShimmering =
          state.revenueBarChartTabReportStatus.isLoading &&
          state.revenueBarChartTabReport == null;
      final Map<DateTime, double>? report =
          state.revenueBarChartTabReport?.barChartData ??
          (isShimmering
              ? DummyData.financialReport.barChartData
              : <DateTime, double>{});
      final bool isGroupByDay =
          state.financialTabFilterData.groupBy?.isDay ?? true;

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
                touchCallback:
                    (FlTouchEvent event, BarTouchResponse? response) {
                      // ...existing code for touchCallback...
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

/// Widget for the most revenue specialists card list.
class _MostRevenueSpecialistsCard extends StatelessWidget {
  final String currency;
  const _MostRevenueSpecialistsCard({required this.currency});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return BlocBuilder<ReportsCubit, ReportsState>(
      buildWhen: (ReportsState previous, ReportsState current) =>
          previous.usersFinancialReportStatus !=
              current.usersFinancialReportStatus ||
          previous.usersFinancialReport != current.usersFinancialReport ||
          previous.isUsersFinancialReportUnauthorized !=
              current.isUsersFinancialReportUnauthorized,
      builder: (BuildContext context, ReportsState state) {
        // Hide section if unauthorized or data is null after loading
        if (state.isUsersFinancialReportUnauthorized ||
            (state.usersFinancialReportStatus.isFailure &&
                state.usersFinancialReport == null)) {
          return const SizedBox.shrink();
        }
        final bool isShimmering =
            state.usersFinancialReportStatus.isLoading &&
            state.usersFinancialReport == null;
        final List<FinancialReport>? actualUsersFinancialReport =
            state.usersFinancialReport;
        final List<FinancialReport> displayUsersFinancialReport =
            actualUsersFinancialReport ??
            (isShimmering
                ? List<FinancialReport>.filled(5, DummyData.financialReport)
                : <FinancialReport>[]);

        return InfoCard(
          titleBackgroundColor: context.appColors.infoCardHeader,
          backgroundColor: context.appColors.surface,
          title: Text(LocaleKeys.most_revenue_specialists.tr()),
          body: displayUsersFinancialReport.isEmpty && !isShimmering
              ? const EmptyDataWidget()
              : Column(
                  spacing: 16,
                  children: displayUsersFinancialReport.asMap().entries.map((
                    MapEntry<int, FinancialReport> entry,
                  ) {
                    final FinancialReport specialistReport = entry.value;
                    final FinancialReport? actualSpecialistReport =
                        actualUsersFinancialReport != null &&
                            entry.key < actualUsersFinancialReport.length
                        ? actualUsersFinancialReport[entry.key]
                        : null;
                    final User specialist = specialistReport.user ?? kNullUser;

                    // Build conditional rows for this specialist
                    final List<Widget> specialistRows = <Widget>[
                      // Row 1: Total Income & Commission
                      if (isShimmering ||
                          actualSpecialistReport?.totalIncome != null ||
                          actualSpecialistReport?.totalPercentagesOfIncome !=
                              null)
                        SimpleTableRow(
                          expanded: true,
                          titleWidget:
                              (isShimmering ||
                                  actualSpecialistReport?.totalIncome != null)
                              ? (_ReportsViewState().getItem)(
                                  context: context,
                                  textTheme: textTheme,
                                  title: LocaleKeys.total_income.tr(),
                                  amount: specialistReport.totalIncome,
                                  currency: currency,
                                )
                              : const SizedBox.shrink(),
                          valueWidget:
                              (isShimmering ||
                                  actualSpecialistReport
                                          ?.totalPercentagesOfIncome !=
                                      null)
                              ? (_ReportsViewState().getItem)(
                                  context: context,
                                  textTheme: textTheme,
                                  title: LocaleKeys.commission.tr(),
                                  amount:
                                      specialistReport.totalPercentagesOfIncome,
                                  currency: currency,
                                )
                              : const SizedBox.shrink(),
                        ),
                      // Row 2: Incentives & Deductions
                      if (isShimmering ||
                          actualSpecialistReport?.totalIncentives != null ||
                          actualSpecialistReport?.totalDeductions != null)
                        SimpleTableRow(
                          expanded: true,
                          isDark: true,
                          titleWidget:
                              (isShimmering ||
                                  actualSpecialistReport?.totalIncentives !=
                                      null)
                              ? (_ReportsViewState().getItem)(
                                  context: context,
                                  textTheme: textTheme,
                                  title: LocaleKeys.incentives.tr(),
                                  amount: specialistReport.totalIncentives,
                                  currency: currency,
                                )
                              : const SizedBox.shrink(),
                          valueWidget:
                              (isShimmering ||
                                  actualSpecialistReport?.totalDeductions !=
                                      null)
                              ? (_ReportsViewState().getItem)(
                                  context: context,
                                  textTheme: textTheme,
                                  title: LocaleKeys.deductions.tr(),
                                  amount: specialistReport.totalDeductions,
                                  currency: currency,
                                )
                              : const SizedBox.shrink(),
                        ),
                      // Row 3: Purchases & Salary
                      if (isShimmering ||
                          actualSpecialistReport?.totalPurchases != null ||
                          actualSpecialistReport?.totalSalaries != null)
                        SimpleTableRow(
                          expanded: true,
                          titleWidget:
                              (isShimmering ||
                                  actualSpecialistReport?.totalPurchases !=
                                      null)
                              ? (_ReportsViewState().getItem)(
                                  context: context,
                                  textTheme: textTheme,
                                  title: LocaleKeys.purchases.tr(),
                                  amount: specialistReport.totalPurchases,
                                  currency: currency,
                                )
                              : const SizedBox.shrink(),
                          valueWidget:
                              (isShimmering ||
                                  actualSpecialistReport?.totalSalaries != null)
                              ? (_ReportsViewState().getItem)(
                                  context: context,
                                  textTheme: textTheme,
                                  title: LocaleKeys.salary.tr(),
                                  amount: specialistReport.totalSalaries,
                                  currency: currency,
                                )
                              : const SizedBox.shrink(),
                        ),
                      // Row 4: Paid with Cards & Paid Cash
                      if (isShimmering ||
                          actualSpecialistReport?.paidWithCards != null ||
                          actualSpecialistReport?.paidCash != null)
                        SimpleTableRow(
                          expanded: true,
                          isDark: true,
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
                      // Row 5: Paid with Nearpay
                      if (isShimmering ||
                          actualSpecialistReport?.paidWithNearpay != null)
                        SimpleTableRow(
                          expanded: true,
                          titleWidget: (_ReportsViewState().getItem)(
                            context: context,
                            textTheme: textTheme,
                            title: LocaleKeys.paid_with_nearpay.tr(),
                            amount: specialistReport.paidWithNearpay,
                            currency: currency,
                          ),
                          valueWidget: const SizedBox.shrink(),
                        ),
                      // Net Income row
                      if (isShimmering ||
                          actualSpecialistReport?.netIncome !=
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
                          titleWidget: Row(
                            spacing: 6,
                            children: <Widget>[
                              Text(
                                LocaleKeys.net_income.tr(),
                                style: textTheme.titleMedium,
                              ),
                              CustomTooltip(
                                message: LocaleKeys
                                    .specialist_net_income_tooltip
                                    .tr(),
                                showDuration: const Duration(seconds: 10),
                              ),
                            ],
                          ),
                          valueWidget: MoneyText(
                            value: specialistReport.netIncome,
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
