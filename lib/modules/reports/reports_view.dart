import 'package:auto_route/auto_route.dart';
import 'package:dashed_line/dashed_line.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/double_x.dart';
import 'package:salon_template/data/models/financial_report.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/reports/cubit/reports_cubit.dart';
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
          overlayColor: MaterialStateProperty.all<Color>(kTransparent),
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
                    left: index == 2
                        ? Radius.zero
                        : const Radius.circular(kRadius),
                    right: index == 0
                        ? Radius.zero
                        : const Radius.circular(kRadius),
                  ),
          ),
          dividerColor: kTransparent,
          tabs: <Widget>[
            Tab(text: LocaleKeys.general_reports.tr()),
            Tab(text: LocaleKeys.purchases.tr()),
            Tab(text: LocaleKeys.financial_management.tr()),
          ],
        );

    return Container(
      decoration: kLinearGradientDecorationBrighter,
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
              child: BlocBuilder<ReportsCubit, ReportsState>(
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
          body: BlocBuilder<ReportsCubit, ReportsState>(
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
                      child: Column(
                        children: <Widget>[
                          Expanded(
                            child: TabBarView(
                              controller: tabController,
                              children: <Widget>[
                                // Global reports
                                ListView(
                                  padding: horizontalPadding,
                                  children: <Widget>[
                                    // Purchases summary
                                    InfoCard(
                                      contentPadding: EdgeInsets.zero,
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
                                      contentPadding: EdgeInsets.zero,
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
                                ListView(
                                  padding: horizontalPadding,
                                  children: <Widget>[
                                    // Purchases summary
                                    InfoCard(
                                      contentPadding: EdgeInsets.zero,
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
                                      contentPadding: EdgeInsets.zero,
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

                                // Financial management
                                ListView(
                                  padding: horizontalPadding,
                                  children: <Widget>[
                                    // Purchases summary
                                    InfoCard(
                                      contentPadding: EdgeInsets.zero,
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
                                      contentPadding: EdgeInsets.zero,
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
                              ],
                            ),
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
