part of '../reports_view.dart';

class GeneralReportsTab extends StatefulWidget {
  final bool isForSpecialist;
  final bool showSalonPurchases;
  final String dateFormat;
  final String currency;
  final ShareekEventTags eventTags;
  final EventSender? eventSender;

  const GeneralReportsTab({
    required this.isForSpecialist,
    required this.showSalonPurchases,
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
  late final bool showSalonPurchases = widget.showSalonPurchases;
  late String currency = widget.currency;
  late String dateFormat = widget.dateFormat;
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final ScrollController scrollController = ScrollController();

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
      spacing: 20,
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
                    textTheme.bodyLarge?.copyWith(
                      color: context.appColors.secondary,
                    ) ??
                    TextStyle(
                      color: context.appColors.secondary,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                child: Text(
                  (isForSpecialist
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
            childBuilder: (BuildContext context, ScrollPhysics physics) => CustomScrollView(
              physics: physics,
              controller: scrollController,
              slivers: <Widget>[
                const HeaderLocator.sliver(clearExtent: false),
                const SliverToBoxAdapter(child: kVerticalSpace),
                // Purchases summary
                SliverToBoxAdapter(
                  child: BlocBuilder<ReportsCubit, ReportsState>(
                    buildWhen: (ReportsState previous, ReportsState current) =>
                        previous.generalPurchaseTabReportStatus !=
                            current.generalPurchaseTabReportStatus ||
                        previous.generalPurchaseTabReport !=
                            current.generalPurchaseTabReport ||
                        previous.isGeneralPurchaseTabUnauthorized !=
                            current.isGeneralPurchaseTabUnauthorized,
                    builder: (BuildContext context, ReportsState state) {
                      // Hide section if unauthorized or data is null after loading
                      if (state.isGeneralPurchaseTabUnauthorized ||
                          (state.generalPurchaseTabReportStatus.isFailure &&
                              state.generalPurchaseTabReport == null)) {
                        return const SizedBox.shrink();
                      }
                      final bool isShimmering =
                          state.generalPurchaseTabReportStatus.isLoading &&
                          state.generalPurchaseTabReport == null;
                      final FinancialReport? actualReport =
                          state.generalPurchaseTabReport;
                      final FinancialReport displayReport =
                          actualReport ??
                          (isShimmering
                              ? DummyData.financialReport
                              : const FinancialReport());

                      // Build list of non-null rows based on actual data (not shimmer data)
                      final List<Widget> purchaseRows = <Widget>[
                        // Row 1: Total Purchases & Highest Buying Months
                        if (isShimmering ||
                            actualReport?.totalPurchases != null ||
                            (actualReport?.higherMonths != null &&
                                actualReport!.higherMonths!.isNotEmpty))
                          SimpleTableRow(
                            expanded: true,
                            titleWidget:
                                (isShimmering ||
                                    actualReport?.totalPurchases != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.purchases.tr()
                                        : LocaleKeys.total_purchases.tr(),
                                    amount: displayReport.totalPurchases,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                            valueWidget:
                                (isShimmering ||
                                    (actualReport?.higherMonths != null &&
                                        actualReport!.higherMonths!.isNotEmpty))
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: LocaleKeys.highest_buying_months
                                        .tr(),
                                    value:
                                        displayReport.higherMonths
                                            ?.map(
                                              (DateTime date) =>
                                                  date.formatDate(
                                                    dateFormat: kYYMM,
                                                  ),
                                            )
                                            .join(', ') ??
                                        '',
                                  )
                                : const SizedBox.shrink(),
                          ),
                        // Row 2: Invoices Number & Products Count
                        if (isShimmering ||
                            actualReport?.totalPurchasesCount != null ||
                            actualReport?.totalPurchasesProductsCount != null)
                          SimpleTableRow(
                            expanded: true,
                            isDark: true,
                            titleWidget:
                                (isShimmering ||
                                    actualReport?.totalPurchasesCount != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: LocaleKeys.invoices_number.tr(),
                                    value:
                                        '${displayReport.totalPurchasesCount ?? ''}',
                                  )
                                : const SizedBox.shrink(),
                            valueWidget:
                                (isShimmering ||
                                    actualReport?.totalPurchasesProductsCount !=
                                        null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: LocaleKeys.products_count.tr(),
                                    value:
                                        '${displayReport.totalPurchasesProductsCount ?? ''}',
                                  )
                                : const SizedBox.shrink(),
                          ),
                        // Row 3: Paid with Cards & Paid Cash
                        if (isShimmering ||
                            actualReport?.paidWithCards != null ||
                            actualReport?.paidCash != null)
                          SimpleTableRow(
                            expanded: true,
                            titleWidget:
                                (isShimmering ||
                                    actualReport?.paidWithCards != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: LocaleKeys.paid_with_cards.tr(),
                                    amount: displayReport.paidWithCards,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                            valueWidget:
                                (isShimmering || actualReport?.paidCash != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: LocaleKeys.paid_cash.tr(),
                                    amount: displayReport.paidCash,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                          ),
                      ];

                      // If no rows have data after loading, hide the card
                      if (purchaseRows.isEmpty && !isShimmering) {
                        return const SizedBox.shrink();
                      }

                      return InfoCard(
                        isShimmering: isShimmering,
                        titleBackgroundColor: context.appColors.infoCardHeader,
                        backgroundColor: context.appColors.surface,
                        bodyPadding: EdgeInsets.zero,
                        title: Text(
                          showSalonPurchases
                              ? LocaleKeys.salon_purchases.tr()
                              : LocaleKeys.my_purchases.tr(),
                          style: textTheme.titleMedium,
                        ),
                        body: Column(children: purchaseRows),
                      );
                    },
                  ),
                ),

                // Space
                const SliverToBoxAdapter(child: kVerticalSpace),

                // Financial management
                SliverToBoxAdapter(
                  child: BlocBuilder<ReportsCubit, ReportsState>(
                    buildWhen: (ReportsState previous, ReportsState current) =>
                        previous.generalTabReportStatus !=
                            current.generalTabReportStatus ||
                        previous.generalTabReport != current.generalTabReport ||
                        previous.isGeneralTabUnauthorized !=
                            current.isGeneralTabUnauthorized,
                    builder: (BuildContext context, ReportsState state) {
                      // Hide section if unauthorized or data is null after loading
                      if (state.isGeneralTabUnauthorized ||
                          (state.generalTabReportStatus.isFailure &&
                              state.generalTabReport == null)) {
                        return const SizedBox.shrink();
                      }
                      final bool isShimmering =
                          state.generalTabReportStatus.isLoading &&
                          state.generalTabReport == null;
                      final FinancialReport? actualReport =
                          state.generalTabReport;
                      final FinancialReport displayReport =
                          actualReport ??
                          (isShimmering
                              ? DummyData.financialReport
                              : const FinancialReport());

                      // Build list of non-null rows based on actual data
                      final List<Widget> financialRows = <Widget>[
                        // Row 1: Total Sales & Commission
                        if (isShimmering ||
                            actualReport?.totalIncome != null ||
                            actualReport?.totalPercentagesOfIncome != null)
                          SimpleTableRow(
                            expanded: true,
                            titleWidget:
                                (isShimmering ||
                                    actualReport?.totalIncome != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: LocaleKeys.total_sales.tr(),
                                    amount: displayReport.totalIncome,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                            valueWidget:
                                (isShimmering ||
                                    actualReport?.totalPercentagesOfIncome !=
                                        null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.commission.tr()
                                        : LocaleKeys.total_commissions.tr(),
                                    amount:
                                        displayReport.totalPercentagesOfIncome,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        // Row 2: Incentives & Deductions
                        if (isShimmering ||
                            actualReport?.totalIncentives != null ||
                            actualReport?.totalDeductions != null)
                          SimpleTableRow(
                            isDark: true,
                            expanded: true,
                            titleWidget:
                                (isShimmering ||
                                    actualReport?.totalIncentives != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.incentives.tr()
                                        : LocaleKeys.total_incentives.tr(),
                                    amount: displayReport.totalIncentives,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                            valueWidget:
                                (isShimmering ||
                                    actualReport?.totalDeductions != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.deductions.tr()
                                        : LocaleKeys.total_deductions.tr(),
                                    amount: displayReport.totalDeductions,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        // Row 3: Purchases & Salaries
                        if (isShimmering ||
                            actualReport?.totalPurchases != null ||
                            actualReport?.totalSalaries != null)
                          SimpleTableRow(
                            expanded: true,
                            titleWidget:
                                (isShimmering ||
                                    actualReport?.totalPurchases != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: showSalonPurchases
                                        ? LocaleKeys.salon_purchases.tr()
                                        : LocaleKeys.my_purchases.tr(),
                                    amount: displayReport.totalPurchases,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                            valueWidget:
                                (isShimmering ||
                                    actualReport?.totalSalaries != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: isForSpecialist
                                        ? LocaleKeys.salary.tr()
                                        : LocaleKeys.total_salaries.tr(),
                                    amount: displayReport.totalSalaries,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        // Row 4: Paid with Cards & Paid Cash
                        if (isShimmering ||
                            actualReport?.paidWithCards != null ||
                            actualReport?.paidCash != null)
                          SimpleTableRow(
                            isDark: true,
                            expanded: true,
                            titleWidget:
                                (isShimmering ||
                                    actualReport?.paidWithCards != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: LocaleKeys.paid_with_cards.tr(),
                                    amount: displayReport.paidWithCards,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                            valueWidget:
                                (isShimmering || actualReport?.paidCash != null)
                                ? (_ReportsViewState().getItem)(
                                    context: context,
                                    textTheme: textTheme,
                                    title: LocaleKeys.paid_cash.tr(),
                                    amount: displayReport.paidCash,
                                    currency: currency,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        // Row 5: Paid with Nearpay (only for non-specialist)
                        if (!isForSpecialist &&
                            (isShimmering ||
                                actualReport?.paidWithNearpay != null))
                          SimpleTableRow(
                            expanded: true,
                            titleWidget: (_ReportsViewState().getItem)(
                              context: context,
                              textTheme: textTheme,
                              title: LocaleKeys.paid_with_nearpay.tr(),
                              amount: displayReport.paidWithNearpay,
                              currency: currency,
                            ),
                            valueWidget: const SizedBox.shrink(),
                          ),
                        // Net Income row (always show if we have any data or shimmering)
                        if (isShimmering ||
                            actualReport?.netIncome != null) ...<Widget>[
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
                                  message: isForSpecialist
                                      ? LocaleKeys.specialist_net_income_tooltip
                                            .tr()
                                      : LocaleKeys.salon_net_income_tooltip
                                            .tr(),
                                  showDuration: const Duration(seconds: 10),
                                ),
                              ],
                            ),
                            valueWidget: MoneyText(
                              value: displayReport.netIncome,
                              currency: currency,
                              valueStyle: textTheme.titleMedium,
                              currencyStyle: textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ];

                      // If no rows have data after loading, hide the card
                      if (financialRows.isEmpty && !isShimmering) {
                        return const SizedBox.shrink();
                      }

                      return InfoCard(
                        isShimmering: isShimmering,
                        titleBackgroundColor: context.appColors.infoCardHeader,
                        backgroundColor: context.appColors.surface,
                        bodyPadding: EdgeInsets.zero,
                        title: Text(
                          LocaleKeys.financial_management.tr(),
                          style: textTheme.titleMedium,
                        ),
                        body: Column(children: financialRows),
                      );
                    },
                  ),
                ),

                const SliverGap(80),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
