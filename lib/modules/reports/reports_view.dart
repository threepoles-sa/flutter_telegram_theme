import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dashed_line/dashed_line.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/financial_report.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reports/cubit/reports_cubit.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/simple_table_row.dart';

@RoutePage()
class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView>
    with TickerProviderStateMixin {
  late TabController tabController = TabController(length: 3, vsync: this);

  BarChartGroupData generateGroupData(
    int x,
    int y,
    int currentShowingTooltip,
  ) =>
      BarChartGroupData(
        x: x,
        showingTooltipIndicators:
            currentShowingTooltip == x ? <int>[0] : <int>[],
        barRods: <BarChartRodData>[
          BarChartRodData(
            toY: y.toDouble(),
            color: kPrimaryColor,
            width: 28,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = MediaQuery.of(context).size;
    final PageController pageController = PageController(initialPage: 0);
    final String languageCode = context.languageCode;
    final bool isRtl = context.isRtl;

    const EdgeInsets cardPadding =
        EdgeInsets.symmetric(vertical: 8, horizontal: 12);
    const EdgeInsetsGeometry horizontalPadding =
        EdgeInsets.symmetric(horizontal: 12);
    final TextStyle? chartsTextStyle = textTheme.bodyMedium?.copyWith(
      color: kDarkWhiteColor500,
    );
    final TextDirection textDirection = context.direction;

    void animatedJumpToPage(int page) => pageController.animateToPage(
          page,
          duration: kThemeAnimationDuration,
          curve: Curves.easeInOut,
        );

    Widget getItem({
      required String title,
      required String value,
      required bool isLeft,
    }) =>
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              isLeft ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: textTheme.bodyMedium?.copyWith(
                color: kDarkWhiteColor400,
              ),
            ),
            Text(value, style: textTheme.bodyLarge),
          ],
        );

    TabBar tabBar(int index) => TabBar(
          isScrollable: false,
          controller: tabController,
          indicatorSize: TabBarIndicatorSize.tab,
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStateProperty.all<Color>(kPrimaryColor100),
          labelStyle: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          unselectedLabelColor: kGrayColor,
          indicatorColor: kGrayColor,
          labelColor: kWhiteColor,
          indicator: kContainerDecoration.copyWith(
            color: kPrimaryColor,
            borderRadius: isRtl
                ? BorderRadius.horizontal(
                    left: index == 2
                        ? const Radius.circular(kRadius)
                        : Radius.zero,
                    right: index == 0
                        ? const Radius.circular(kRadius)
                        : Radius.zero,
                  )
                : BorderRadius.horizontal(
                    left: index == 0
                        ? const Radius.circular(kRadius)
                        : Radius.zero,
                    right: index == 2
                        ? const Radius.circular(kRadius)
                        : Radius.zero,
                  ),
          ),
          dividerColor: kPrimaryColor100,
          tabs: <Widget>[
            Tab(text: LocaleKeys.general_reports.tr()),
            Tab(text: LocaleKeys.purchases.tr()),
            Tab(text: LocaleKeys.financial_management.tr()),
          ],
        );

    return Container(
      decoration: kLinearGradientDecoration,
      child: BlocProvider<ReportsCubit>(
        create: (_) {
          final ReportsCubit cubit = ReportsCubit();
          tabController.animation!.addListener(() {
            if (tabController.animation != null) {
              cubit.onTabChanged((tabController.animation!.value).round());
            }
          });

          return cubit;
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(LocaleKeys.the_reports.tr()),
            bottom: PreferredSize(
              preferredSize: tabBar(0).preferredSize,
              child: true
                  ? kEmptyWidget
                  : BlocBuilder<ReportsCubit, ReportsState>(
                      buildWhen: (
                        ReportsState previous,
                        ReportsState current,
                      ) =>
                          previous.tabIndex != current.tabIndex,
                      builder: (BuildContext context, ReportsState state) =>
                          Container(
                        margin: horizontalPadding,
                        decoration: kContainerDecoration.copyWith(
                          color: kWhiteColor,
                        ),
                        child: tabBar(state.tabIndex),
                      ),
                    ),
            ),
          ),
          body: true
              ? Padding(
                  padding: kScaffoldPadding,
                  child: Center(
                    child: Text(
                      LocaleKeys.coming_soon.tr(),
                      style: textTheme.headlineLarge?.copyWith(
                        color: kDarkWhiteColor500,
                      ),
                    ),
                  ),
                )
              : BlocBuilder<ReportsCubit, ReportsState>(
                  buildWhen: (ReportsState previous, ReportsState current) =>
                      previous.modelStatus != current.modelStatus,
                  builder: (BuildContext context, ReportsState state) {
                    final FinancialReport report = state.financialReport;

                    return state.modelStatus.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: TabBarView(
                              controller: tabController,
                              children: <Widget>[
                                // Global reports
                                ListView(
                                  padding: horizontalPadding,
                                  children: <Widget>[
                                    // Purchases summary
                                    InfoCard(
                                      bodyPadding: EdgeInsets.zero,
                                      title: Text(
                                        LocaleKeys.purchases.tr(),
                                        style: textTheme.titleMedium,
                                      ),
                                      body: Column(
                                        children: <Widget>[
                                          // Purchases summary
                                          SimpleTableRow(
                                            titleWidget: getItem(
                                              isLeft: false,
                                              title: LocaleKeys.total_purchases
                                                  .tr(),
                                              value:
                                                  '${report.totalPurchases.toCurrency} ${LocaleKeys.sar.tr()}',
                                            ),
                                            valueWidget: getItem(
                                              isLeft: true,
                                              title: LocaleKeys
                                                  .highest_buying_months
                                                  .tr(),
                                              value: report.higherMonths
                                                  .join(', '),
                                            ),
                                          ),
                                          SimpleTableRow(
                                            isDark: true,
                                            titleWidget: getItem(
                                              isLeft: false,
                                              title: LocaleKeys.invoices_number
                                                  .tr(),
                                              value:
                                                  '${report.totalReservations}',
                                            ),
                                            valueWidget: getItem(
                                              isLeft: true,
                                              title: LocaleKeys.services_number
                                                  .tr(),
                                              value: '${report.totalServices}',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    kVerticalSpace,

                                    // Financial management
                                    InfoCard(
                                      bodyPadding: EdgeInsets.zero,
                                      title: Text(
                                        LocaleKeys.financial_management.tr(),
                                        style: textTheme.titleMedium,
                                      ),
                                      body: Column(
                                        children: <Widget>[
                                          SimpleTableRow(
                                            titleWidget: getItem(
                                              isLeft: false,
                                              title:
                                                  LocaleKeys.total_income.tr(),
                                              value:
                                                  '${report.totalIncome.toCurrency} ${LocaleKeys.sar.tr()}',
                                            ),
                                            valueWidget: getItem(
                                              isLeft: true,
                                              title: LocaleKeys
                                                  .total_percentages
                                                  .tr(),
                                              value:
                                                  '${report.totalPercentagesOfIncome.toCurrency} ${LocaleKeys.sar.tr()}',
                                            ),
                                          ),
                                          SimpleTableRow(
                                            isDark: true,
                                            titleWidget: getItem(
                                              isLeft: false,
                                              title: LocaleKeys.total_incentives
                                                  .tr(),
                                              value:
                                                  '${report.totalIncentives.toCurrency} ${LocaleKeys.sar.tr()}',
                                            ),
                                            valueWidget: getItem(
                                              isLeft: true,
                                              title: LocaleKeys.total_deductions
                                                  .tr(),
                                              value:
                                                  '${report.totalIncentives.toCurrency} ${LocaleKeys.sar.tr()}',
                                            ),
                                          ),
                                          SimpleTableRow(
                                            titleWidget: getItem(
                                              isLeft: false,
                                              title: LocaleKeys.total_purchases
                                                  .tr(),
                                              value:
                                                  '${report.totalPurchases.toCurrency} ${LocaleKeys.sar.tr()}',
                                            ),
                                            valueWidget: getItem(
                                              isLeft: true,
                                              title: LocaleKeys.total_salaries
                                                  .tr(),
                                              value:
                                                  '${report.totalSalaries.toCurrency} ${LocaleKeys.sar.tr()}',
                                            ),
                                          ),

                                          // Horizontal divider dashed line
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8.0,
                                            ),
                                            child: DashedLine(
                                              path: Path()..lineTo(500, -1),
                                              color: kWhiteColor200,
                                            ),
                                          ),

                                          // Net income
                                          SimpleTableRow(
                                            titleWidget: Text(
                                              LocaleKeys.net_income.tr(),
                                              style: textTheme.titleMedium,
                                            ),
                                            valueWidget: Text(
                                              '${report.netIncome.toCurrency} ${LocaleKeys.sar.tr()}',
                                              style: textTheme.titleMedium,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                // Purchases
                                Column(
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
                                        LocaleKeys
                                            .months_with_highest_highest_purchase_rate
                                            .tr(),
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kDarkWhiteColor400,
                                        ),
                                      ),
                                      trailing: FilterBox(
                                        title: LocaleKeys.date.tr(),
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
                                            child: BlocBuilder<ReportsCubit,
                                                ReportsState>(
                                              buildWhen: (
                                                ReportsState previous,
                                                ReportsState current,
                                              ) =>
                                                  previous
                                                      .showingPurchaseTooltip !=
                                                  current
                                                      .showingPurchaseTooltip,
                                              builder: (
                                                BuildContext context,
                                                ReportsState state,
                                              ) {
                                                final int showingTooltip = state
                                                    .showingPurchaseTooltip;

                                                return BarChart(
                                                  BarChartData(
                                                    maxY: 400,
                                                    extraLinesData:
                                                        ExtraLinesData(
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
                                                      getDrawingHorizontalLine:
                                                          (double value) =>
                                                              const FlLine(
                                                        color: kWhiteColor200,
                                                        strokeWidth: 1,
                                                      ),
                                                    ),
                                                    titlesData: FlTitlesData(
                                                      topTitles:
                                                          kEmptyAxisTitles,
                                                      leftTitles:
                                                          kEmptyAxisTitles,
                                                      rightTitles: AxisTitles(
                                                        sideTitles: SideTitles(
                                                          showTitles: true,
                                                          reservedSize: 28,
                                                          getTitlesWidget: (
                                                            double value,
                                                            TitleMeta meta,
                                                          ) =>
                                                              Text(
                                                            value
                                                                .round()
                                                                .toString(),
                                                            style:
                                                                chartsTextStyle,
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
                                                            DateTimeUtils
                                                                    .getMonthNameFromIndex(
                                                                  month: value
                                                                      .round(),
                                                                  languageCode:
                                                                      languageCode,
                                                                ) ??
                                                                '',
                                                            style:
                                                                chartsTextStyle,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    barGroups: <BarChartGroupData>[
                                                      generateGroupData(
                                                        0,
                                                        100,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        1,
                                                        180,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        2,
                                                        180,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        3,
                                                        280,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        4,
                                                        400,
                                                        showingTooltip,
                                                      ),
                                                    ],
                                                    barTouchData: BarTouchData(
                                                      enabled: true,
                                                      touchTooltipData:
                                                          BarTouchTooltipData(
                                                        getTooltipColor: (
                                                          BarChartGroupData
                                                              group,
                                                        ) =>
                                                            kPrimaryColor200,
                                                        tooltipPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          vertical: 8,
                                                          horizontal: 20,
                                                        ),
                                                        getTooltipItem: (
                                                          BarChartGroupData
                                                              group,
                                                          int groupIndex,
                                                          BarChartRodData rod,
                                                          int rodIndex,
                                                        ) =>
                                                            BarTooltipItem(
                                                          '${rod.toY.toCurrency} ${LocaleKeys.sar.tr()}',
                                                          textTheme.titleSmall!
                                                              .copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                          textDirection:
                                                              textDirection,
                                                        ),
                                                      ),
                                                      touchCallback: (
                                                        FlTouchEvent event,
                                                        BarTouchResponse?
                                                            response,
                                                      ) {
                                                        if (response != null &&
                                                            response.spot !=
                                                                null &&
                                                            event
                                                                is FlTapUpEvent) {
                                                          final int x = response
                                                              .spot!
                                                              .touchedBarGroup
                                                              .x;

                                                          context
                                                              .read<
                                                                  ReportsCubit>()
                                                              .updateShowingPurchaseTooltip(
                                                                showingTooltip ==
                                                                        x
                                                                    ? -1
                                                                    : x,
                                                              );
                                                        }
                                                      },
                                                      mouseCursorResolver: (
                                                        FlTouchEvent event,
                                                        BarTouchResponse?
                                                            response,
                                                      ) =>
                                                          response == null ||
                                                                  response.spot ==
                                                                      null
                                                              ? MouseCursor
                                                                  .defer
                                                              : SystemMouseCursors
                                                                  .click,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),

                                          // Most purchasing specialists
                                          InfoCard(
                                            title: Text(
                                              LocaleKeys
                                                  .most_purchasing_specialists
                                                  .tr(),
                                            ),
                                            body: Column(
                                              children: state
                                                  .mostSpecialistsPurchases
                                                  .map(
                                                    (User specialist) =>
                                                        Padding(
                                                      padding: EdgeInsets.only(
                                                        top: state.mostSpecialistsPurchases
                                                                    .first ==
                                                                specialist
                                                            ? 0
                                                            : 12.0,
                                                      ),
                                                      child: InfoCard(
                                                        bodyPadding:
                                                            EdgeInsets.zero,
                                                        titlePadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                        ),
                                                        title: ListTile(
                                                          contentPadding:
                                                              EdgeInsets.zero,
                                                          leading: CircleAvatar(
                                                            backgroundColor:
                                                                kWhiteColor200,
                                                            backgroundImage: specialist
                                                                    .imgUrl
                                                                    .isBlank
                                                                ? kPersonPlaceholder
                                                                    .image
                                                                : CachedNetworkImageProvider(
                                                                    specialist
                                                                        .imgUrl!,
                                                                  ),
                                                          ),
                                                          title: Text(
                                                            specialist.name,
                                                            style: textTheme
                                                                .bodyLarge
                                                                ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                          ),
                                                          subtitle: Text(
                                                            specialist.role
                                                                    .isSupervisor
                                                                ? LocaleKeys
                                                                    .supervisor
                                                                    .tr()
                                                                : LocaleKeys
                                                                    .specialist
                                                                    .tr(),
                                                            style: textTheme
                                                                .bodyLarge
                                                                ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor400,
                                                            ),
                                                          ),
                                                        ),
                                                        body: Column(
                                                          children: <Widget>[
                                                            SimpleTableRow(
                                                              titleWidget:
                                                                  getItem(
                                                                isLeft: false,
                                                                title: LocaleKeys
                                                                    .total_income
                                                                    .tr(),
                                                                value:
                                                                    '${report.totalIncome.toCurrency} ${LocaleKeys.sar.tr()}',
                                                              ),
                                                              valueWidget:
                                                                  getItem(
                                                                isLeft: true,
                                                                title: LocaleKeys
                                                                    .total_percentages
                                                                    .tr(),
                                                                value:
                                                                    '${report.totalPercentagesOfIncome.toCurrency} ${LocaleKeys.sar.tr()}',
                                                              ),
                                                            ),
                                                            SimpleTableRow(
                                                              isDark: true,
                                                              titleWidget:
                                                                  getItem(
                                                                isLeft: false,
                                                                title: LocaleKeys
                                                                    .total_incentives
                                                                    .tr(),
                                                                value:
                                                                    '${report.totalIncentives.toCurrency} ${LocaleKeys.sar.tr()}',
                                                              ),
                                                              valueWidget:
                                                                  getItem(
                                                                isLeft: true,
                                                                title: LocaleKeys
                                                                    .total_deductions
                                                                    .tr(),
                                                                value:
                                                                    '${report.totalIncentives.toCurrency} ${LocaleKeys.sar.tr()}',
                                                              ),
                                                            ),
                                                            SimpleTableRow(
                                                              titleWidget:
                                                                  getItem(
                                                                isLeft: false,
                                                                title: LocaleKeys
                                                                    .total_purchases
                                                                    .tr(),
                                                                value:
                                                                    '${report.totalPurchases.toCurrency} ${LocaleKeys.sar.tr()}',
                                                              ),
                                                              valueWidget:
                                                                  getItem(
                                                                isLeft: true,
                                                                title: LocaleKeys
                                                                    .total_salaries
                                                                    .tr(),
                                                                value:
                                                                    '${report.totalSalaries.toCurrency} ${LocaleKeys.sar.tr()}',
                                                              ),
                                                            ),

                                                            // Horizontal divider dashed line
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                vertical: 8.0,
                                                              ),
                                                              child: DashedLine(
                                                                path: Path()
                                                                  ..lineTo(
                                                                    500,
                                                                    -1,
                                                                  ),
                                                                color:
                                                                    kWhiteColor200,
                                                              ),
                                                            ),

                                                            // Net income
                                                            SimpleTableRow(
                                                              titleWidget: Text(
                                                                LocaleKeys
                                                                    .net_income
                                                                    .tr(),
                                                                style: textTheme
                                                                    .titleMedium,
                                                              ),
                                                              valueWidget: Text(
                                                                '${report.netIncome.toCurrency} ${LocaleKeys.sar.tr()}',
                                                                style: textTheme
                                                                    .titleMedium,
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
                                ),

                                // Financial management
                                Column(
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
                                        LocaleKeys
                                            .months_with_highest_highest_purchase_rate
                                            .tr(),
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: kDarkWhiteColor400,
                                        ),
                                      ),
                                      trailing: FilterBox(
                                        title: LocaleKeys.date.tr(),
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
                                            child: BlocBuilder<ReportsCubit,
                                                ReportsState>(
                                              buildWhen: (
                                                ReportsState previous,
                                                ReportsState current,
                                              ) =>
                                                  previous
                                                      .showingProfitTooltip !=
                                                  current.showingProfitTooltip,
                                              builder: (
                                                BuildContext context,
                                                ReportsState state,
                                              ) {
                                                final int showingTooltip =
                                                    state.showingProfitTooltip;

                                                return BarChart(
                                                  BarChartData(
                                                    maxY: 500,
                                                    extraLinesData:
                                                        ExtraLinesData(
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
                                                      getDrawingHorizontalLine:
                                                          (double value) =>
                                                              const FlLine(
                                                        color: kWhiteColor200,
                                                        strokeWidth: 1,
                                                      ),
                                                    ),
                                                    titlesData: FlTitlesData(
                                                      topTitles:
                                                          kEmptyAxisTitles,
                                                      leftTitles:
                                                          kEmptyAxisTitles,
                                                      rightTitles: AxisTitles(
                                                        sideTitles: SideTitles(
                                                          showTitles: true,
                                                          reservedSize: 28,
                                                          getTitlesWidget: (
                                                            double value,
                                                            TitleMeta meta,
                                                          ) =>
                                                              Text(
                                                            value
                                                                .round()
                                                                .toString(),
                                                            style:
                                                                chartsTextStyle,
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
                                                            DateTimeUtils
                                                                    .getWeekDayNameFromIndex(
                                                                  weekDay: value
                                                                      .round(),
                                                                  languageCode:
                                                                      languageCode,
                                                                ) ??
                                                                '',
                                                            style:
                                                                chartsTextStyle,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    barGroups:
                                                        <BarChartGroupData>[
                                                      generateGroupData(
                                                        0,
                                                        100,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        1,
                                                        180,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        2,
                                                        180,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        3,
                                                        280,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        4,
                                                        400,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        5,
                                                        430,
                                                        showingTooltip,
                                                      ),
                                                      generateGroupData(
                                                        6,
                                                        480,
                                                        showingTooltip,
                                                      ),
                                                    ].reversed.toList(),
                                                    barTouchData: BarTouchData(
                                                      enabled: true,
                                                      touchTooltipData:
                                                          BarTouchTooltipData(
                                                        getTooltipColor: (
                                                          BarChartGroupData
                                                              group,
                                                        ) =>
                                                            kPrimaryColor200,
                                                        tooltipPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          vertical: 8,
                                                          horizontal: 20,
                                                        ),
                                                        getTooltipItem: (
                                                          BarChartGroupData
                                                              group,
                                                          int groupIndex,
                                                          BarChartRodData rod,
                                                          int rodIndex,
                                                        ) =>
                                                            BarTooltipItem(
                                                          '${rod.toY.toCurrency} ${LocaleKeys.sar.tr()}',
                                                          textTheme.titleSmall!
                                                              .copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                          textDirection:
                                                              textDirection,
                                                        ),
                                                      ),
                                                      touchCallback: (
                                                        FlTouchEvent event,
                                                        BarTouchResponse?
                                                            response,
                                                      ) {
                                                        if (response != null &&
                                                            response.spot !=
                                                                null &&
                                                            event
                                                                is FlTapUpEvent) {
                                                          final int x = response
                                                              .spot!
                                                              .touchedBarGroup
                                                              .x;

                                                          context
                                                              .read<
                                                                  ReportsCubit>()
                                                              .updateShowingProfitTooltip(
                                                                showingTooltip ==
                                                                        x
                                                                    ? -1
                                                                    : x,
                                                              );
                                                        }
                                                      },
                                                      mouseCursorResolver: (
                                                        FlTouchEvent event,
                                                        BarTouchResponse?
                                                            response,
                                                      ) =>
                                                          response == null ||
                                                                  response.spot ==
                                                                      null
                                                              ? MouseCursor
                                                                  .defer
                                                              : SystemMouseCursors
                                                                  .click,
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
                                ),
                              ],
                            ),
                          );
                  },
                ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }
}
