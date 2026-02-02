import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/financial_history/cubit/financial_history_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/financial_history/widgets/financial_history_filter_button.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/underline_tab.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/contract_record.dart';
import 'package:sharik_app_core/widgets/incentive_card.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:world_countries/world_countries.dart';

part 'financial_history_contracts_page.dart';
part 'financial_history_incentives_page.dart';

@RoutePage()
class FinancialHistoryView extends StatefulWidget {
  final String? specialistId;
  final QueryList<Contract>? initQueryContracts;
  final QueryList<Incentive>? initQueryIncentives;
  final Function(Incentive incentive)? onIncentiveUpdated;

  const FinancialHistoryView({
    @PathParam('id') this.specialistId,
    this.initQueryContracts,
    this.initQueryIncentives,
    this.onIncentiveUpdated,
    super.key,
  });

  @override
  State<FinancialHistoryView> createState() => _FinancialHistoryViewState();
}

class _FinancialHistoryViewState extends State<FinancialHistoryView>
    with SingleTickerProviderStateMixin {
  final AppServices appServices = GetIt.I<AppServices>();
  late final User currentUser;
  late final bool isAdmin = PermissionHelper.hasAnyPermission(<Object?>[
    PermissionKey.viewTeamContracts,
    PermissionKey.viewTeamIncentivesDeductions,
  ]);
  final PageController pageController = PageController();
  late final TabController tabController = TabController(
    length: 2,
    vsync: this,
  );
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final EasyRefreshController incentivesRefreshController =
      EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    currentUser = appServices.user!;
  }

  @override
  void dispose() {
    super.dispose();
    pageController.dispose();
    tabController.dispose();
    easyRefreshController.dispose();
    incentivesRefreshController.dispose();
    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    const EdgeInsetsGeometry contractTextPadding = EdgeInsets.symmetric(
      vertical: 2.0,
    );

    final TextStyle? emptyListTextStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w500,
    );
    final TextStyle? emptyListDescriptionTextStyle = textTheme.titleMedium
        ?.copyWith(color: kGrayColor500, fontWeight: FontWeight.w400);

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.contracts_record.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<FinancialHistoryCubit>(
              create: (BuildContext context) =>
                  FinancialHistoryCubit(
                      UserRepository(
                        userId: currentUser.id,
                        salonId: appServices.salon!.id,
                        apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                      ),
                      widget.specialistId,
                      initialContracts: widget.initQueryContracts != null
                          ? QueryList<Contract>(
                              data:
                                  widget.initQueryContracts?.data.toList() ??
                                  const <Contract>[],
                              currentPage:
                                  widget.initQueryContracts?.currentPage ?? 0,
                              lastPage:
                                  widget.initQueryContracts?.lastPage ?? 0,
                            )
                          : null,
                      initialIncentives: widget.initQueryIncentives != null
                          ? QueryList<Incentive>(
                              data:
                                  widget.initQueryIncentives?.data.toList() ??
                                  const <Incentive>[],
                              currentPage:
                                  widget.initQueryIncentives?.currentPage ?? 0,
                              lastPage:
                                  widget.initQueryIncentives?.lastPage ?? 0,
                            )
                          : null,
                    )
                    ..initData().then(
                      (String? value) => value != null && context.mounted
                          ? CustomSnackBar.error(context, message: value)
                          : null,
                    ),
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child:
              BlocSelector<
                UserSettingsCubit,
                UserSettingsState,
                Tuple3<String, String, Currency?>
              >(
                selector: (UserSettingsState state) =>
                    Tuple3<String, String, Currency?>(
                      state.userPreferences.timeFormat,
                      state.userPreferences.dateFormat,
                      state.salonSettings?.currency,
                    ),
                builder:
                    (
                      BuildContext context,
                      Tuple3<String, String, Currency?> settings,
                    ) {
                      final String timeFormat = settings.value1;
                      final String dateFormat = settings.value2;
                      final String currency = settings.value3?.code ?? '';

                      Future<String?> applyFinancialHistoryFilters(
                        FinancialHistoryFilterResult r,
                      ) async {
                        final String? normalizedUserId =
                            r.selectedUserId == widget.specialistId
                            ? null
                            : r.selectedUserId;
                        context.read<FinancialHistoryCubit>().setSelectedUserId(
                          normalizedUserId,
                        );
                        context.read<FinancialHistoryCubit>().setDateRange(
                          r.dateRange,
                        );
                        final String? errorMessage = await context
                            .read<FinancialHistoryCubit>()
                            .initData();
                        if (errorMessage != null && context.mounted) {
                          CustomSnackBar.error(context, message: errorMessage);
                        }
                        return errorMessage;
                      }

                      return Column(
                        children: <Widget>[
                          // Filters
                          BlocBuilder<
                            FinancialHistoryCubit,
                            FinancialHistoryState
                          >(
                            buildWhen:
                                (
                                  FinancialHistoryState previous,
                                  FinancialHistoryState current,
                                ) =>
                                    previous.specialists !=
                                        current.specialists ||
                                    previous.selectedUserId !=
                                        current.selectedUserId ||
                                    previous.dateRange != current.dateRange ||
                                    previous.isAllMonthsSelected !=
                                        current.isAllMonthsSelected ||
                                    previous.isDateFilterFixed !=
                                        current.isDateFilterFixed,
                            builder:
                                (
                                  BuildContext context,
                                  FinancialHistoryState state,
                                ) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Column(
                                    spacing: 14,
                                    children: <Widget>[
                                      UnderlineTabs(
                                        tabs: <String>[
                                          LocaleKeys.contract_changes.tr(),
                                          LocaleKeys.incentives_and_deductions
                                              .tr(),
                                        ],
                                        controller: tabController,
                                        fillWidth: true,
                                        slim: true,
                                        backgroundColor: Colors.transparent,
                                        onTap: (int index) {
                                          pageController.animateToPage(
                                            index,
                                            duration: kThemeAnimationDuration,
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                      ),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: FinancialHistoryFilterButton(
                                          activeCount: () {
                                            int count = 0;
                                            if (state.dateRange?.startDate !=
                                                    null ||
                                                state.dateRange?.endDate !=
                                                    null) {
                                              count += 1;
                                            }
                                            if (state.selectedUserId != null) {
                                              count += 1;
                                            }
                                            return count;
                                          }(),
                                          onTap: () =>
                                              FinancialHistoryFiltersSheet.show(
                                                context: context,
                                                initialDateRange:
                                                    state.dateRange,
                                                initialUserId:
                                                    state.selectedUserId ??
                                                    widget.specialistId,
                                                specialists: state.specialists,
                                                showUsersFilter: isAdmin,
                                                onApply:
                                                    applyFinancialHistoryFilters,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          ),

                          // Records
                          Expanded(
                            child: PageView(
                              controller: pageController,
                              onPageChanged: (int index) {
                                try {
                                  tabController.animateTo(
                                    index,
                                    duration: kThemeAnimationDuration,
                                    curve: Curves.easeInOut,
                                  );
                                } catch (_) {
                                  // ignore if controller not ready
                                }
                              },
                              children: <Widget>[
                                // Contracts Page
                                FinancialHistoryContractsPage(
                                  dateFormat: dateFormat,
                                  timeFormat: timeFormat,
                                  currency: currency,
                                  emptyListTextStyle: emptyListTextStyle,
                                  emptyListDescriptionTextStyle:
                                      emptyListDescriptionTextStyle,
                                  contractTextPadding: contractTextPadding,
                                  easyRefreshController: easyRefreshController,
                                  scrollController: scrollController,
                                ),

                                // Incentives Page
                                FinancialHistoryIncentivesPage(
                                  currentUser: currentUser,
                                  onIncentiveUpdated: widget.onIncentiveUpdated,
                                  dateFormat: dateFormat,
                                  timeFormat: timeFormat,
                                  currency: currency,
                                  emptyListTextStyle: emptyListTextStyle,
                                  emptyListDescriptionTextStyle:
                                      emptyListDescriptionTextStyle,
                                  scrollController: scrollController,
                                  easyRefreshController:
                                      incentivesRefreshController,
                                  contractTextPadding: contractTextPadding,
                                ),
                              ],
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
}
