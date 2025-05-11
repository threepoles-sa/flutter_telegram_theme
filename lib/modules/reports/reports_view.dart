import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dashed_line/dashed_line.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/reports/cubit/reports_cubit.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/widgets/custom_tooltip.dart';
import 'package:sharik_app_core/widgets/empty_data_widget.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/date_time_utils.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

part 'tabs/financial_management_tab.dart';
part 'tabs/general_reports_tab.dart';
part 'tabs/purchases_tab.dart';

@RoutePage()
class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView>
    with TickerProviderStateMixin {
  final AppServices appServices = GetIt.I<AppServices>();
  late final bool isForSpecialist =
      appServices.user?.role.isSpecialist ?? false;

  late final TabController tabController =
      TabController(length: isForSpecialist ? 2 : 3, vsync: this);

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

  Widget getItem({
    required TextTheme textTheme,
    required String title,
    String? value,
    String? currency,
    double? amount,
  }) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Skeleton.keep(
            child: Text(
              title,
              style: textTheme.bodyMedium?.copyWith(
                color: kDarkWhiteColor400,
              ),
            ),
          ),
          if (amount != null && currency != null)
            MoneyText(
              currency: currency,
              value: amount,
              valueStyle: textTheme.bodyLarge,
            )
          else if (value != null)
            Text(
              value,
              style: textTheme.bodyLarge,
            ),
        ],
      );

  BorderRadius _tabBarBorderRadius(
    BuildContext context,
    int index,
    int lastTabIndex,
  ) {
    final bool isRtl = context.isRtl;
    return isRtl
        ? BorderRadius.horizontal(
            left: index == lastTabIndex
                ? const Radius.circular(kRadius)
                : Radius.zero,
            right: index == 0 ? const Radius.circular(kRadius) : Radius.zero,
          )
        : BorderRadius.horizontal(
            left: index == 0 ? const Radius.circular(kRadius) : Radius.zero,
            right: index == lastTabIndex
                ? const Radius.circular(kRadius)
                : Radius.zero,
          );
  }

  TabBar tabBar(BuildContext context, int index) {
    final int lastTabIndex = isForSpecialist ? 1 : 2;
    final List<Tab> tabs = <Tab>[
      Tab(text: LocaleKeys.general_reports.tr()),
      Tab(text: LocaleKeys.purchases.tr()),
      if (!isForSpecialist) Tab(text: LocaleKeys.financial_management.tr()),
    ];
    return TabBar(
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
        borderRadius: _tabBarBorderRadius(context, index, lastTabIndex),
      ),
      dividerColor: kPrimaryColor100,
      tabs: tabs,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const EdgeInsetsGeometry horizontalPadding =
        EdgeInsets.symmetric(horizontal: 12);
    final TextStyle? chartsTextStyle = textTheme.bodyMedium?.copyWith(
      color: kDarkWhiteColor500,
    );
    final TextDirection textDirection = context.direction;

    return Container(
      decoration: kLinearGradientDecoration,
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<ReportsCubit>(
            create: (_) {
              final ReportsCubit cubit = ReportsCubit(
                ReportRepository(
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  salonId: appServices.salon?.id ?? '',
                  userId: appServices.user?.id ?? '',
                ),
              );
              tabController.animation!.addListener(() {
                if (tabController.animation != null) {
                  cubit.onTabChanged((tabController.animation!.value).round());
                }
              });

              return cubit;
            },
          ),
          BlocProvider<UserSettingsCubit>.value(
            value: GetIt.I<UserSettingsCubit>(),
          ),
        ],
        child: Scaffold(
          appBar: AppBar(
            title: Text(LocaleKeys.the_reports.tr()),
            bottom: PreferredSize(
              preferredSize: tabBar(context, 0).preferredSize,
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
                  child: tabBar(context, state.tabIndex),
                ),
              ),
            ),
          ),
          body: BlocSelector<UserSettingsCubit, UserSettingsState,
              Tuple2<String, Currency?>>(
            selector: (UserSettingsState state) => Tuple2<String, Currency?>(
              state.userPreferences.dateFormat,
              state.salonSettings?.currency,
            ),
            builder: (BuildContext context, Tuple2<String, Currency?> state) {
              final String dateFormat = state.value1;
              final String currency =
                  state.value2?.symbol ?? state.value2?.code ?? '';

              return Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 0),
                child: TabBarView(
                  controller: tabController,
                  children: <Widget>[
                    Padding(
                      padding: horizontalPadding,
                      child: GeneralReportsTab(
                        isForSpecialist: isForSpecialist,
                        dateFormat: dateFormat,
                        currency: currency,
                      ),
                    ),
                    Padding(
                      padding: horizontalPadding,
                      child: PurchasesTab(
                        isForSpecialist: isForSpecialist,
                        dateFormat: dateFormat,
                        currency: currency,
                        chartsTextStyle: chartsTextStyle,
                        textDirection: textDirection,
                        tabController: tabController,
                      ),
                    ),
                    if (isForSpecialist == false)
                      Padding(
                        padding: horizontalPadding,
                        child: FinancialManagementTab(
                          dateFormat: dateFormat,
                          currency: currency,
                          chartsTextStyle: chartsTextStyle,
                          textDirection: textDirection,
                          tabController: tabController,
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
