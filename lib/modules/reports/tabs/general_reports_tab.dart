part of '../reports_view.dart';

class GeneralReportsTab extends StatefulWidget {
  final bool isForSpecialist;
  final String dateFormat;
  final String currency;
  final ShareekEventTags eventTags;
  final EventSender? eventSender;

  const GeneralReportsTab({
    required this.isForSpecialist,
    required this.dateFormat,
    required this.currency,
    required this.eventTags,
    this.eventSender,
    super.key,
  });

  @override
  State<GeneralReportsTab> createState() => _GeneralReportsTabState();
}

class _GeneralReportsTabState extends State<GeneralReportsTab>
    with AutomaticKeepAliveClientMixin {
  late final bool isForSpecialist = widget.isForSpecialist;
  late String currency = widget.currency;
  late String dateFormat = widget.dateFormat;
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Fetch the report data when the widget is first built
      final String? error = await context
          .read<ReportsCubit>()
          .fetchGeneralReport();

      if ((error?.isNotBlank ?? false) && context.mounted) {
        context.showErrorSnackBar(
          message: error ?? LocaleKeys.error_happened.tr(),
        );
      }
    });
  }

  @override
  void didUpdateWidget(covariant GeneralReportsTab oldWidget) {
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
              previous.generalTabFilterData != current.generalTabFilterData,
          builder: (BuildContext context, ReportsState state) {
            final FilterData filter = state.generalTabFilterData;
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
                LocaleKeys.general_report.tr(),
                style: textTheme.titleMedium,
              ),
              subtitle: DefaultTextStyle(
                style:
                    textTheme.bodyLarge?.copyWith(color: kDarkWhiteColor400) ??
                    const TextStyle(
                      color: kDarkWhiteColor400,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                child: Text(
                  (widget.isForSpecialist
                          ? LocaleKeys.overview_of_financial_and_purchases_data
                          : LocaleKeys
                                .overview_of_financial_and_purchases_data_salon)
                      .tr(),
                  softWrap: true,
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
                  onTap: () {
                    widget.eventSender?.addEvent(
                      AnalyticsEvent(
                        widget.eventTags.itemClicked,
                        properties: <String, dynamic>{
                          'item_type': 'report_filter',
                          'filter_type': 'general',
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
                      onConfirm:
                          (
                            DateTime? startDate,
                            DateTime? endDate,
                            PeriodFilter? periodFilter,
                            bool isDateFilterFixed,
                            bool isAllMonthsSelected,
                          ) {
                            widget.eventSender?.addEvent(
                              AnalyticsEvent(
                                widget.eventTags.itemClicked,
                                properties: <String, dynamic>{
                                  'item_type': 'report_filter',
                                  'filter_type': 'general',
                                  'action': 'confirm',
                                  'filter': filter.toString(),
                                  'start_date': startDate?.toIso8601String(),
                                  'end_date': endDate?.toIso8601String(),
                                  'period_filter': periodFilter?.toString(),
                                },
                              ),
                            );
                            context
                                .read<ReportsCubit>()
                                .setGeneralReportFilterData(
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
                    );
                  },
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
              widget.eventSender?.addEvent(
                AnalyticsEvent(
                  widget.eventTags.itemClicked,
                  properties: <String, dynamic>{
                    'item_type': 'report_tab',
                    'tab_type': 'general',
                    'action': 'refresh',
                  },
                ),
              );
              final String? error = await context
                  .read<ReportsCubit>()
                  .fetchGeneralReport();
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
            childBuilder: (BuildContext context, ScrollPhysics physics) =>
                CustomScrollView(
                  physics: physics,
                  controller: scrollController,
                  slivers: <Widget>[
                    const HeaderLocator.sliver(clearExtent: false),
                    const SliverToBoxAdapter(child: kVerticalSpace),
                    // Purchases summary
                    SliverToBoxAdapter(
                      child: BlocBuilder<ReportsCubit, ReportsState>(
                        buildWhen:
                            (ReportsState previous, ReportsState current) =>
                                previous.generalPurchaseTabReportStatus !=
                                    current.generalPurchaseTabReportStatus ||
                                previous.generalPurchaseTabReport !=
                                    current.generalPurchaseTabReport,
                        builder: (BuildContext context, ReportsState state) {
                          final bool isShimmering =
                              state.generalPurchaseTabReportStatus.isLoading &&
                              state.generalPurchaseTabReport == null;
                          final FinancialReport report =
                              state.generalPurchaseTabReport ??
                              (isShimmering
                                  ? DummyData.financialReport
                                  : const FinancialReport());

                          return InfoCard(
                            isShimmering: isShimmering,
                            bodyPadding: EdgeInsets.zero,
                            title: Text(
                              LocaleKeys.purchases.tr(),
                              style: textTheme.titleMedium,
                            ),
                            body: Column(
                              children: <Widget>[
                                SimpleTableRow(
                                  expanded: true,
                                  titleWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.purchases.tr()
                                        : LocaleKeys.total_purchases.tr(),
                                    amount: report.totalPurchases,
                                    currency: currency,
                                  ),
                                  valueWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: LocaleKeys.highest_buying_months
                                        .tr(),
                                    value: report.higherMonths
                                        .map(
                                          (DateTime date) => date.formatDate(
                                            dateFormat: kYYMM,
                                          ),
                                        )
                                        .join(', '),
                                  ),
                                ),
                                SimpleTableRow(
                                  expanded: true,
                                  isDark: true,
                                  titleWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: LocaleKeys.invoices_number.tr(),
                                    value: '${report.totalPurchasesCount}',
                                  ),
                                  valueWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: LocaleKeys.products_count.tr(),
                                    value:
                                        '${report.totalPurchasesProductsCount}',
                                  ),
                                ),
                                SimpleTableRow(
                                  expanded: true,
                                  titleWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: LocaleKeys.paid_with_cards.tr(),
                                    amount: report.paidWithCards,
                                    currency: currency,
                                  ),
                                  valueWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: LocaleKeys.paid_cash.tr(),
                                    amount: report.paidCash,
                                    currency: currency,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    // Space
                    const SliverToBoxAdapter(child: kVerticalSpace),

                    // Financial management
                    SliverToBoxAdapter(
                      child: BlocBuilder<ReportsCubit, ReportsState>(
                        buildWhen:
                            (ReportsState previous, ReportsState current) =>
                                previous.generalTabReportStatus !=
                                    current.generalTabReportStatus ||
                                previous.generalTabReport !=
                                    current.generalTabReport,
                        builder: (BuildContext context, ReportsState state) {
                          final bool isShimmering =
                              state.generalTabReportStatus.isLoading &&
                              state.generalTabReport == null;
                          final FinancialReport report =
                              state.generalTabReport ??
                              (isShimmering
                                  ? DummyData.financialReport
                                  : const FinancialReport());
                          return InfoCard(
                            isShimmering: isShimmering,
                            bodyPadding: EdgeInsets.zero,
                            title: Text(
                              LocaleKeys.financial_management.tr(),
                              style: textTheme.titleMedium,
                            ),
                            body: Column(
                              children: <Widget>[
                                SimpleTableRow(
                                  expanded: true,
                                  titleWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: LocaleKeys.total_sales.tr(),
                                    amount: report.totalIncome,
                                    currency: currency,
                                  ),
                                  valueWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.commission.tr()
                                        : LocaleKeys.total_commissions.tr(),
                                    amount: report.totalPercentagesOfIncome,
                                    currency: currency,
                                  ),
                                ),
                                SimpleTableRow(
                                  isDark: true,
                                  expanded: true,
                                  titleWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.incentives.tr()
                                        : LocaleKeys.total_incentives.tr(),
                                    amount: report.totalIncentives,
                                    currency: currency,
                                  ),
                                  valueWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.deductions.tr()
                                        : LocaleKeys.total_deductions.tr(),
                                    amount: report.totalDeductions,
                                    currency: currency,
                                  ),
                                ),
                                SimpleTableRow(
                                  expanded: true,
                                  titleWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.purchases.tr()
                                        : LocaleKeys.salon_purchases.tr(),
                                    amount: report.totalPurchases,
                                    currency: currency,
                                  ),
                                  valueWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.salary.tr()
                                        : LocaleKeys.total_salaries.tr(),
                                    amount: report.totalSalaries,
                                    currency: currency,
                                  ),
                                ),
                                SimpleTableRow(
                                  isDark: true,
                                  expanded: true,
                                  titleWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: LocaleKeys.paid_with_cards.tr(),
                                    amount: report.paidWithCards,
                                    currency: currency,
                                  ),
                                  valueWidget: (_ReportsViewState().getItem)(
                                    textTheme: textTheme,
                                    title: LocaleKeys.paid_cash.tr(),
                                    amount: report.paidCash,
                                    currency: currency,
                                  ),
                                ),
                                if (!isForSpecialist)
                                  SimpleTableRow(
                                    expanded: true,
                                    titleWidget: (_ReportsViewState().getItem)(
                                      textTheme: textTheme,
                                      title: LocaleKeys.paid_with_nearpay.tr(),
                                      amount: report.paidWithNearpay,
                                      currency: currency,
                                    ),
                                    valueWidget: const SizedBox.shrink(),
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
                                  expanded: true,
                                  titleWidget: Row(
                                    spacing: 6,
                                    children: <Widget>[
                                      // Title
                                      Text(
                                        LocaleKeys.net_income.tr(),
                                        style: textTheme.titleMedium,
                                      ),

                                      // Tooltip
                                      CustomTooltip(
                                        message: isForSpecialist
                                            ? LocaleKeys
                                                  .specialist_net_income_tooltip
                                                  .tr()
                                            : LocaleKeys
                                                  .salon_net_income_tooltip
                                                  .tr(),
                                        showDuration: const Duration(
                                          seconds: 10,
                                        ),
                                      ),
                                    ],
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
