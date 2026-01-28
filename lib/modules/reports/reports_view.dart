import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dashed_line/dashed_line.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/reports/cubit/reports_cubit.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/gradient_background.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/widgets/custom_tooltip.dart';
import 'package:sharik_app_core/widgets/empty_data_widget.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

part 'tabs/team_reports_tab.dart';
part 'tabs/financial_summary_tab.dart';
part 'tabs/general_reports_tab.dart';
part 'tabs/purchases_tab.dart';
part 'widgets/financial_stat_card.dart';
part 'widgets/financial_summary_view.dart';

// Tab identity enum (keeps stable identity even when other tabs hide)
// Order here matches the visual order used in _buildVisibleTabs
// (Summary first, then General, Purchases, Financial)
enum _ReportTab { summary, general, purchases, financial }

// Pure function for computing tab indicator border radii. Extracted for easier testing.
BorderRadius computeTabBarBorderRadius({
  required bool isRtl,
  required int passedIndex,
  required int lastTabIndex,
  required int controllerLength,
  required double controllerValue,
}) {
  final int safeLast = lastTabIndex < 0 ? 0 : lastTabIndex;
  final int visibleCount = safeLast + 1;

  // Derive an int controller index from the (possibly fractional) animation value.
  final int controllerIndex = controllerLength <= 0
      ? 0
      : controllerValue.isNaN
      ? 0
      : controllerValue.round().clamp(0, controllerLength - 1);

  final int selectedIndex = controllerLength == visibleCount
      ? (controllerIndex < 0
            ? 0
            : (controllerIndex > safeLast ? safeLast : controllerIndex))
      : (passedIndex < 0
            ? 0
            : (passedIndex > safeLast ? safeLast : passedIndex));

  final bool isFirst = selectedIndex == 0;
  final bool isLast = selectedIndex == safeLast;

  final Radius left = isRtl
      ? (isLast ? const Radius.circular(kRadius) : Radius.zero)
      : (isFirst ? const Radius.circular(kRadius) : Radius.zero);
  final Radius right = isRtl
      ? (isFirst ? const Radius.circular(kRadius) : Radius.zero)
      : (isLast ? const Radius.circular(kRadius) : Radius.zero);

  return BorderRadius.horizontal(left: left, right: right);
}

@RoutePage()
class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView>
    with TickerProviderStateMixin {
  final AppServices appServices = GetIt.I<AppServices>();
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  // User can only view own reports if they don't have viewAllAppointments permission
  late final bool isForSpecialist = !PermissionHelper.hasAnyPermission([
    PermissionKey.viewSalonRevenue,
    PermissionKey.viewTeamReports,
  ]);
  late final bool showSalonPurchases =
      appServices.user?.roles.any(
        (UserRole role) =>
            role.isPurchasesManager || role.isAdmin || role.isSupervisor,
      ) ??
      false;

  late TabController tabController;
  int _lastVisibleTabCount = 4;

  // Track animation listener so we can remove/re-attach it when TabController changes
  TabController? _attachedController;
  VoidCallback? _tabAnimationListener;
  ReportsCubit? _reportsCubit;

  // Track last visible tab keys to preserve selection identity across visibility changes
  List<_ReportTab> _lastVisibleTabs = <_ReportTab>[];

  @override
  void initState() {
    super.initState();
    // Initialize with 4 tabs, will be recreated when data loads
    tabController = TabController(length: 4, vsync: this);
  }

  List<_ReportTab> _visibleTabKeys(ReportsState state) {
    final List<_ReportTab> keys = <_ReportTab>[];
    final bool isFinancialSummaryVisible =
        state.financialSummaryStatus == RequestStatus.initial ||
        state.financialSummaryStatus.isLoading ||
        (!state.isFinancialSummaryUnauthorized &&
            !(state.financialSummaryStatus.isFailure &&
                state.financialSummary == null));
    if (isFinancialSummaryVisible) keys.add(_ReportTab.summary);
    if (state.isGeneralTabVisible) keys.add(_ReportTab.general);
    if (state.isPurchasesTabVisible) keys.add(_ReportTab.purchases);
    if (state.isFinancialTabVisible) keys.add(_ReportTab.financial);
    return keys;
  }

  bool _listEquals(List<_ReportTab> a, List<_ReportTab> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _updateTabControllerIfNeeded(ReportsState state) {
    final int visibleCount = _getVisibleTabCount(state);

    // Compute new visible keys and attempt to preserve selected tab identity
    final List<_ReportTab> newKeys = _visibleTabKeys(state);

    // Rebuild controller if count changed OR composition/order changed
    final bool shouldRebuild =
        visibleCount != _lastVisibleTabCount ||
        !_listEquals(newKeys, _lastVisibleTabs) && newKeys.isNotEmpty;

    if (shouldRebuild && visibleCount > 0) {
      // Determine previously selected tab key if available
      _ReportTab? previousSelectedKey;
      if (_lastVisibleTabs.isNotEmpty && tabController.length > 0) {
        final int prevIndex = tabController.index;
        if (prevIndex >= 0 && prevIndex < _lastVisibleTabs.length) {
          previousSelectedKey = _lastVisibleTabs[prevIndex];
        }
      }

      int initialIndex = tabController.index.clamp(0, visibleCount - 1);

      if (previousSelectedKey != null) {
        final int newIndex = newKeys.indexOf(previousSelectedKey);
        if (newIndex != -1) {
          initialIndex = newIndex;
        } else {
          // If previous tab no longer exists, keep same numeric index clamped
          initialIndex = tabController.index.clamp(0, visibleCount - 1);
        }
      }

      // Remove listener from old controller before disposing
      if (_attachedController != null && _tabAnimationListener != null) {
        final Animation<double>? prevAnim = _attachedController!.animation;
        if (prevAnim != null) prevAnim.removeListener(_tabAnimationListener!);
      }

      tabController.dispose();
      tabController = TabController(
        length: visibleCount,
        vsync: this,
        initialIndex: initialIndex,
      );

      // Re-attach listener to the new controller (if cubit exists)
      if (_reportsCubit != null) _attachTabControllerListener(_reportsCubit!);

      _lastVisibleTabCount = visibleCount;
      _lastVisibleTabs = newKeys;
    }
  }

  int _getVisibleTabCount(ReportsState state) {
    int count = 0;
    if (state.isGeneralTabVisible) {
      count++;
    }
    if (state.isPurchasesTabVisible) {
      count++;
    }
    if (state.isFinancialTabVisible) {
      count++;
    }

    // Financial Summary tab visibility
    bool isFinancialSummaryVisible() {
      if (state.financialSummaryStatus == RequestStatus.initial ||
          state.financialSummaryStatus.isLoading)
        return true;
      if (state.isFinancialSummaryUnauthorized) {
        return false;
      }
      if (state.financialSummaryStatus.isFailure &&
          state.financialSummary == null)
        return false;
      return true;
    }

    if (isFinancialSummaryVisible()) {
      count++;
    }
    return count;
  }

  List<Tab> _buildVisibleTabs(ReportsState state) {
    final List<Tab> tabs = <Tab>[];

    // Financial Summary tab first
    final bool isFinancialSummaryVisible =
        state.financialSummaryStatus == RequestStatus.initial ||
        state.financialSummaryStatus.isLoading ||
        (!state.isFinancialSummaryUnauthorized &&
            !(state.financialSummaryStatus.isFailure &&
                state.financialSummary == null));

    if (isFinancialSummaryVisible) {
      tabs.add(
        Tab(
          child: Center(
            child: Text(
              LocaleKeys.summary.tr(),
              overflow: TextOverflow.ellipsis,
              softWrap: true,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    // Other tabs
    if (state.isGeneralTabVisible) {
      tabs.add(
        Tab(
          child: Center(
            child: Text(
              LocaleKeys.general.tr(),
              overflow: TextOverflow.ellipsis,
              softWrap: true,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (state.isPurchasesTabVisible) {
      tabs.add(
        Tab(
          child: Center(
            child: Text(
              LocaleKeys.purchases.tr(),
              overflow: TextOverflow.ellipsis,
              softWrap: true,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (state.isFinancialTabVisible) {
      tabs.add(
        Tab(
          child: Center(
            child: Text(
              LocaleKeys.team.tr(),
              overflow: TextOverflow.ellipsis,
              softWrap: true,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return tabs;
  }

  List<Widget> _buildVisibleTabViews(
    ReportsState state,
    EdgeInsetsGeometry horizontalPadding,
    String dateFormat,
    String currency,
    TextStyle? chartsTextStyle,
    TextDirection textDirection,
  ) {
    final List<Widget> views = <Widget>[];

    // Financial Summary view first if visible
    final bool isFinancialSummaryVisible =
        state.financialSummaryStatus == RequestStatus.initial ||
        state.financialSummaryStatus.isLoading ||
        (!state.isFinancialSummaryUnauthorized &&
            !(state.financialSummaryStatus.isFailure &&
                state.financialSummary == null));

    if (isFinancialSummaryVisible) {
      views.add(
        Padding(
          padding: horizontalPadding,
          child: FinancialSummaryTab(
            dateFormat: dateFormat,
            currency: currency,
            chartsTextStyle: chartsTextStyle,
            textDirection: textDirection,
            eventTags: _eventTags,
            eventSender: _eventSender,
          ),
        ),
      );
    }

    if (state.isGeneralTabVisible) {
      views.add(
        Padding(
          padding: horizontalPadding,
          child: GeneralReportsTab(
            isForSpecialist: isForSpecialist,
            showSalonPurchases: showSalonPurchases,
            dateFormat: dateFormat,
            currency: currency,
            eventTags: _eventTags,
            eventSender: _eventSender,
          ),
        ),
      );
    }

    if (state.isPurchasesTabVisible) {
      views.add(
        Padding(
          padding: horizontalPadding,
          child: PurchasesTab(
            isForSpecialist: isForSpecialist,
            dateFormat: dateFormat,
            currency: currency,
            chartsTextStyle: chartsTextStyle,
            textDirection: textDirection,
            tabController: tabController,
            eventTags: _eventTags,
            eventSender: _eventSender,
          ),
        ),
      );
    }

    if (state.isFinancialTabVisible) {
      views.add(
        Padding(
          padding: horizontalPadding,
          child: FinancialManagementTab(
            dateFormat: dateFormat,
            currency: currency,
            chartsTextStyle: chartsTextStyle,
            textDirection: textDirection,
            tabController: tabController,
            eventTags: _eventTags,
            eventSender: _eventSender,
          ),
        ),
      );
    }

    return views;
  }

  BarChartGroupData generateGroupData({
    required int x,
    required List<double> yValues,
    required int currentShowingTooltip,
    double? barWidth,
  }) => BarChartGroupData(
    x: x,
    groupVertically: false,
    barsSpace: 3,
    showingTooltipIndicators: currentShowingTooltip == x ? <int>[0] : <int>[],
    barRods: yValues
        .map(
          (double y) => BarChartRodData(
            toY: y,
            color: kPrimaryColor,
            width: barWidth,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          ),
        )
        .toList(),
  );

  List<BarChartGroupData> buildBarGroups({
    required Map<DateTime, double>? report,
    required int showingTooltip,
  }) {
    final int reportLength = report?.length ?? 0;
    final List<BarChartGroupData> barGroups = <BarChartGroupData>[];

    if (reportLength > 18) {
      final List<DateTime> sortedKeys = report!.keys.toList()..sort();
      const int groupSize = 7;
      for (int i = 0; i < sortedKeys.length; i += groupSize) {
        final List<double> yValues = sortedKeys
            .sublist(i, (i + groupSize).clamp(0, sortedKeys.length))
            .map((DateTime d) => report[d])
            .whereType<double>()
            .toList();
        barGroups.add(
          (_ReportsViewState().generateGroupData)(
            x: (i ~/ groupSize) + 1,
            yValues: yValues,
            currentShowingTooltip: showingTooltip,
          ),
        );
      }
    } else {
      (report ?? DummyData.financialReport.barChartData)?.forEach((
        DateTime key,
        double value,
      ) {
        barGroups.add(
          (_ReportsViewState().generateGroupData)(
            x: (report?.keys.toList().indexOf(key) ?? 0) + 1,
            yValues: <double>[value],
            currentShowingTooltip: showingTooltip,
            barWidth: reportLength < 14 ? 28 : null,
          ),
        );
      });
    }
    return barGroups;
  }

  /// Returns both the bar groups and a mapping from group.x to the list of dates it represents.
  Tuple2<List<BarChartGroupData>, Map<int, List<DateTime>>>
  buildBarGroupsWithDates({
    required Map<DateTime, double>? report,
    required int showingTooltip,
  }) {
    final int reportLength = report?.length ?? 0;
    final List<BarChartGroupData> barGroups = <BarChartGroupData>[];
    final Map<int, List<DateTime>> groupToDates = <int, List<DateTime>>{};

    if (reportLength > 18) {
      final List<DateTime> sortedKeys = report!.keys.toList()..sort();
      const int groupSize = 7;
      for (int i = 0; i < sortedKeys.length; i += groupSize) {
        final List<DateTime> groupDates = sortedKeys.sublist(
          i,
          (i + groupSize).clamp(0, sortedKeys.length),
        );
        final List<double> yValues = groupDates
            .map((DateTime d) => report[d])
            .whereType<double>()
            .toList();
        final int x = (i ~/ groupSize) + 1;
        barGroups.add(
          generateGroupData(
            x: x,
            yValues: yValues,
            currentShowingTooltip: showingTooltip,
          ),
        );
        groupToDates[x] = groupDates;
      }
    } else {
      final List<DateTime> keys =
          (report ?? DummyData.financialReport.barChartData)?.keys.toList() ??
          <DateTime>[];
      for (int i = 0; i < keys.length; i++) {
        final DateTime key = keys[i];
        final double value =
            (report != null
                ? report[key]
                : DummyData.financialReport.barChartData?[key]) ??
            0;
        barGroups.add(
          generateGroupData(
            x: i + 1,
            yValues: <double>[value],
            currentShowingTooltip: showingTooltip,
            barWidth: reportLength < 14 ? 28 : null,
          ),
        );
        groupToDates[i + 1] = <DateTime>[key];
      }
    }
    return Tuple2(barGroups, groupToDates);
  }

  Widget getItem({
    required TextTheme textTheme,
    required String title,
    String? value,
    String? currency,
    double? amount,
  }) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Skeleton.keep(
        child: Text(
          title,
          style: textTheme.bodyMedium?.copyWith(color: kDarkWhiteColor400),
        ),
      ),
      if (amount != null && currency != null)
        MoneyText(
          currency: currency,
          value: amount,
          valueStyle: textTheme.bodyLarge,
        )
      else if (value != null)
        Text(value, style: textTheme.bodyLarge),
    ],
  );

  BorderRadius _tabBarBorderRadius(
    BuildContext context,
    int index,
    int lastTabIndex,
  ) => computeTabBarBorderRadius(
    isRtl: context.isRtl,
    passedIndex: index,
    lastTabIndex: lastTabIndex,
    controllerLength: tabController.length,
    controllerValue:
        tabController.animation?.value ?? tabController.index.toDouble(),
  );

  void _attachTabControllerListener(ReportsCubit cubit) {
    // Remove from previously attached controller
    if (_attachedController != null && _tabAnimationListener != null) {
      final Animation<double>? prevAnim = _attachedController!.animation;
      if (prevAnim != null) prevAnim.removeListener(_tabAnimationListener!);
    }

    _attachedController = tabController;

    _tabAnimationListener ??= () {
      // Use the TabController animation value if available and round it to
      // determine the selected tab as soon as the animation starts moving.
      // This allows the UI (radius) to update at animation start rather than
      // waiting for the integer index to update when the animation completes.
      int idx = 0;
      if (tabController.length > 0) {
        final Animation<double>? anim = tabController.animation;
        if (anim != null && !anim.value.isNaN) {
          idx = anim.value.round().clamp(0, tabController.length - 1);
        } else {
          final int tcIndex = tabController.index;
          if (tcIndex < 0) {
            idx = 0;
          } else if (tcIndex > tabController.length - 1) {
            idx = tabController.length - 1;
          } else {
            idx = tcIndex;
          }
        }
      }

      cubit.onTabChanged(idx);
    };

    final Animation<double>? anim = tabController.animation;
    if (anim != null) {
      anim.addListener(_tabAnimationListener!);
      // Notify cubit of current index immediately so state is in-sync
      cubit.onTabChanged(tabController.index);
    } else {
      // Notify cubit now with current index even if animation isn't available
      cubit.onTabChanged(tabController.index);

      // Try to attach on next frame if animation becomes available after build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final Animation<double>? a2 = tabController.animation;
        if (a2 != null && _tabAnimationListener != null) {
          a2.addListener(_tabAnimationListener!);
        }
      });
    }
  }

  TabBar tabBar(BuildContext context, int index, ReportsState state) {
    final List<Tab> visibleTabs = _buildVisibleTabs(state);

    // Defensive: ensure listener is attached if controller and cubit are ready
    if (_reportsCubit != null && _tabAnimationListener == null) {
      _attachTabControllerListener(_reportsCubit!);
    }

    // Show empty state if no tabs visible
    if (visibleTabs.isEmpty) {
      return TabBar(
        isScrollable: false,
        controller: tabController,
        tabs: const <Tab>[Tab(child: SizedBox.shrink())],
      );
    }

    final int lastTabIndex = visibleTabs.length - 1;

    return TabBar(
      isScrollable: false,
      controller: tabController,
      labelPadding: const EdgeInsets.symmetric(vertical: 8),
      indicatorSize: TabBarIndicatorSize.tab,
      splashFactory: NoSplash.splashFactory,
      overlayColor: WidgetStateProperty.all<Color>(kPrimaryColor100),
      labelStyle: context.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w400,
      ),
      unselectedLabelColor: kBlackColor900,
      indicatorColor: kBlackColor900,
      labelColor: kBlackColor,
      indicator: kContainerDecoration.copyWith(
        color: kPrimaryColor,
        borderRadius: _tabBarBorderRadius(context, index, lastTabIndex),
      ),
      dividerColor: kPrimaryColor100,
      tabs: visibleTabs,
    );
  }

  /// Returns the label for a bar group in a bar chart.
  /// If the group contains multiple values, returns a range (start - end).
  /// Otherwise, returns a single date label.
  String getBarLabel({
    required int barIndex,
    required List<BarChartGroupData> barGroups,
    required Map<DateTime, double>? report,
    required bool isGroupByDay,
  }) {
    if (barGroups.isEmpty || barIndex < 0 || barIndex >= barGroups.length) {
      return '';
    }

    final BarChartGroupData group = barGroups[barIndex];
    if (group.barRods.length > 1 && report != null && report.isNotEmpty) {
      final List<DateTime> sortedKeys = report.keys.toList()..sort();
      final int groupSize = (sortedKeys.length / barGroups.length).ceil();
      final int startIdx = barIndex * groupSize;
      final int endIdx =
          ((barIndex + 1) * groupSize).clamp(0, sortedKeys.length) - 1;
      if (startIdx < sortedKeys.length &&
          endIdx < sortedKeys.length &&
          startIdx <= endIdx) {
        final DateTime s = sortedKeys[startIdx];
        final DateTime e = sortedKeys[endIdx];
        return '${s.month}/${s.day}\n↓\n${e.month}/${e.day}';
      }
    } else if (report != null && barIndex < report.keys.length) {
      final DateTime date = report.keys.elementAt(barIndex);
      return isGroupByDay
          ? '${date.month}/${date.day}'
          : '${date.year}/${date.month}';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const EdgeInsetsGeometry horizontalPadding = EdgeInsets.symmetric(
      horizontal: 12,
    );
    final TextStyle? chartsTextStyle = textTheme.bodyMedium?.copyWith(
      color: kDarkWhiteColor500,
    );
    final TextDirection textDirection = context.direction;

    return GradientBackground(
      color: kBlue100,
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

              // Keep a reference to the cubit so we can re-attach listeners when
              // the TabController is rebuilt.
              _reportsCubit = cubit;
              _attachTabControllerListener(cubit);

              // Fetch all reports upfront to determine tab visibility
              cubit.fetchAllReportsForVisibility();

              return cubit;
            },
          ),
          BlocProvider<UserSettingsCubit>.value(
            value: GetIt.I<UserSettingsCubit>(),
          ),
        ],
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(LocaleKeys.the_reports.tr()),
            backgroundColor: Colors.transparent,
          ),
          body: BlocConsumer<ReportsCubit, ReportsState>(
            listenWhen: (ReportsState previous, ReportsState current) =>
                previous.isGeneralTabVisible != current.isGeneralTabVisible ||
                previous.isPurchasesTabVisible !=
                    current.isPurchasesTabVisible ||
                previous.isFinancialTabVisible != current.isFinancialTabVisible,
            listener: (BuildContext context, ReportsState state) {
              _updateTabControllerIfNeeded(state);
            },
            buildWhen: (ReportsState previous, ReportsState current) =>
                previous.tabIndex != current.tabIndex ||
                previous.isGeneralTabVisible != current.isGeneralTabVisible ||
                previous.isPurchasesTabVisible !=
                    current.isPurchasesTabVisible ||
                previous.isFinancialTabVisible != current.isFinancialTabVisible,
            builder: (BuildContext context, ReportsState reportsState) {
              final int visibleTabCount = _getVisibleTabCount(reportsState);

              // Show empty state if no tabs are visible
              if (visibleTabCount == 0) {
                return Center(
                  child: EmptyDataWidget(
                    title: LocaleKeys.no_results_found.tr(),
                  ),
                );
              }

              return Column(
                children: <Widget>[
                  Container(
                    margin: horizontalPadding,
                    decoration: kContainerDecoration.copyWith(
                      color: kWhiteColor,
                    ),
                    child: tabBar(context, reportsState.tabIndex, reportsState),
                  ),
                  Expanded(
                    child:
                        BlocSelector<
                          UserSettingsCubit,
                          UserSettingsState,
                          Tuple2<String, Currency?>
                        >(
                          selector: (UserSettingsState state) =>
                              Tuple2<String, Currency?>(
                                state.userPreferences.dateFormat,
                                state.salonSettings?.currency,
                              ),
                          builder:
                              (
                                BuildContext context,
                                Tuple2<String, Currency?> state,
                              ) {
                                final String dateFormat = state.value1;
                                final String currency =
                                    state.value2?.code ?? '';
                                final List<Widget> tabViews =
                                    _buildVisibleTabViews(
                                      reportsState,
                                      horizontalPadding,
                                      dateFormat,
                                      currency,
                                      chartsTextStyle,
                                      textDirection,
                                    );

                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    0,
                                    16,
                                    0,
                                    0,
                                  ),
                                  child: TabBarView(
                                    controller: tabController,
                                    children: tabViews,
                                  ),
                                );
                              },
                        ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Clean up animation listener if attached
    if (_attachedController != null && _tabAnimationListener != null) {
      final Animation<double>? anim = _attachedController!.animation;
      if (anim != null) anim.removeListener(_tabAnimationListener!);
    }

    tabController.dispose();
    super.dispose();
  }
}
