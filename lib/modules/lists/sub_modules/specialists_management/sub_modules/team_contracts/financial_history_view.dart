import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/cubit/specialists_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/specialists_management_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/team_contracts/cubit/financial_history_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/team_contracts/widgets/financial_history_filter_button.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/core/refresh/refresh_on_visibility_extension.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:salon_template/widgets/specialists/contract_card.dart';
import 'package:salon_template/widgets/specialists/incentive_card.dart';
import 'package:salon_template/widgets/underline_tab.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/CustomListTile.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:world_countries/world_countries.dart';

part './pages/financial_history_contracts_page.dart';
part './pages/financial_history_incentives_page.dart';

@RoutePage()
class FinancialHistoryView extends StatefulWidget {
  final String? specialistId;
  final QueryList<Contract>? initQueryContracts;
  final QueryList<Incentive>? initQueryIncentives;
  final Function(Incentive incentive)? onIncentiveUpdated;
  final bool isSetup;
  final Function()? onSpecialistAdded;

  const FinancialHistoryView({
    @PathParam('id') this.specialistId,
    this.initQueryContracts,
    this.initQueryIncentives,
    this.onIncentiveUpdated,
    this.isSetup = false,
    this.onSpecialistAdded,
    super.key,
  });

  @override
  State<FinancialHistoryView> createState() => _FinancialHistoryViewState();
}

@RoutePage()
class FinancialHistoryContractsStandaloneView extends StatefulWidget {
  final User? user;
  final void Function(Contract contract)? onContractAdded;

  const FinancialHistoryContractsStandaloneView({
    this.user,
    this.onContractAdded,
    super.key,
  });

  @override
  State<FinancialHistoryContractsStandaloneView> createState() =>
      _FinancialHistoryContractsStandaloneViewState();
}

class _FinancialHistoryContractsStandaloneViewState
    extends State<FinancialHistoryContractsStandaloneView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  void _onRefresh() {
    if (mounted) {
      easyRefreshController.callRefresh();
    }
  }

  @override
  void dispose() {
    easyRefreshController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final User currentUser = appServices.user!;
    final TextTheme textTheme = context.textTheme;

    const EdgeInsetsGeometry contractTextPadding = EdgeInsets.symmetric(
      vertical: 2.0,
    );

    final TextStyle? emptyListTextStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w500,
    );
    final TextStyle? emptyListDescriptionTextStyle = textTheme.titleMedium
        ?.copyWith(
          color: context.appColors.onSurfaceVariant,
          fontWeight: FontWeight.w400,
        );

    return Container(
      decoration: linearGradientDecoration(context),
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<FinancialHistoryCubit>(
            create: (BuildContext context) =>
                FinancialHistoryCubit(
                    UserRepository(
                      userId: currentUser.id,
                      salonId: appServices.salon!.id,
                      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                    ),
                    widget.user?.id,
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
        child: Scaffold(
          appBar: AppBar(
            title: Text(LocaleKeys.contracts.tr()),
            leading: NavigationHelper.buildBackButton(context),
          ),
          body:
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

                      return FinancialHistoryContractsPage(
                        user: widget.user,
                        dateFormat: dateFormat,
                        timeFormat: timeFormat,
                        currency: currency,
                        emptyListTextStyle: emptyListTextStyle,
                        emptyListDescriptionTextStyle:
                            emptyListDescriptionTextStyle,
                        contractTextPadding: contractTextPadding,
                        easyRefreshController: easyRefreshController,
                        scrollController: scrollController,
                        isInFinancialHistoryView: true,
                        onContractAdded: widget.onContractAdded,
                      ).refreshOn(
                        key: StaleKey.contracts,
                        onRefresh: _onRefresh,
                      );
                    },
              ),
        ),
      ),
    );
  }
}

@RoutePage()
class FinancialHistoryIncentivesStandaloneView extends StatefulWidget {
  final User? user;
  final Function(Incentive incentive)? onIncentiveUpdated;

  const FinancialHistoryIncentivesStandaloneView({
    this.user,
    this.onIncentiveUpdated,
    super.key,
  });

  @override
  State<FinancialHistoryIncentivesStandaloneView> createState() =>
      _FinancialHistoryIncentivesStandaloneViewState();
}

class _FinancialHistoryIncentivesStandaloneViewState
    extends State<FinancialHistoryIncentivesStandaloneView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  void _onRefresh() {
    if (mounted) {
      easyRefreshController.callRefresh();
    }
  }

  @override
  void dispose() {
    easyRefreshController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final User currentUser = appServices.user!;
    final TextTheme textTheme = context.textTheme;

    const EdgeInsetsGeometry contractTextPadding = EdgeInsets.symmetric(
      vertical: 2.0,
    );

    final TextStyle? emptyListTextStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w500,
    );
    final TextStyle? emptyListDescriptionTextStyle = textTheme.titleMedium
        ?.copyWith(
          color: context.appColors.onSurfaceVariant,
          fontWeight: FontWeight.w400,
        );

    return Container(
      decoration: linearGradientDecoration(context),
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<FinancialHistoryCubit>(
            create: (BuildContext context) =>
                FinancialHistoryCubit(
                    UserRepository(
                      userId: currentUser.id,
                      salonId: appServices.salon!.id,
                      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                    ),
                    widget.user?.id,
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
        child: Scaffold(
          appBar: AppBar(
            title: Text(LocaleKeys.bonuses_or_deductions.tr()),
            leading: NavigationHelper.buildBackButton(context),
          ),
          body:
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

                      return FinancialHistoryIncentivesPage(
                        user: widget.user,
                        currentUser: currentUser,
                        onIncentiveUpdated: widget.onIncentiveUpdated,
                        dateFormat: dateFormat,
                        timeFormat: timeFormat,
                        currency: currency,
                        emptyListTextStyle: emptyListTextStyle,
                        emptyListDescriptionTextStyle:
                            emptyListDescriptionTextStyle,
                        scrollController: scrollController,
                        easyRefreshController: easyRefreshController,
                        contractTextPadding: contractTextPadding,
                      ).refreshOn(
                        key: StaleKey.incentives,
                        onRefresh: _onRefresh,
                      );
                    },
              ),
        ),
      ),
    );
  }
}

class _FinancialHistoryViewState extends State<FinancialHistoryView>
    with SingleTickerProviderStateMixin {
  final AppServices appServices = GetIt.I<AppServices>();
  late final User currentUser;
  late final bool isAdmin = PermissionHelper.hasAnyPermission(<Object?>[
    PermissionKey.viewTeamContracts,
    PermissionKey.viewTeamIncentivesDeductions,
  ]);
  late final TabController tabController = TabController(
    length: 3,
    vsync: this,
  );
  // Tab index is managed by FinancialHistoryCubit; no local state needed here.
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final EasyRefreshController incentivesRefreshController =
      EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    currentUser = appServices.user!;
    // TabController is attached to the cubit in its constructor (see FinancialHistoryCubit).
  }

  void _onRefreshContracts() {
    if (mounted) {
      easyRefreshController.callRefresh();
    }
  }

  void _onRefreshIncentives() {
    if (mounted) {
      incentivesRefreshController.callRefresh();
    }
  }

  @override
  void dispose() {
    // TabController listener is managed by the cubit; just dispose locally.
    tabController.dispose();
    easyRefreshController.dispose();
    incentivesRefreshController.dispose();
    scrollController.dispose();
    super.dispose();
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
        ?.copyWith(
          color: context.appColors.onSurfaceVariant,
          fontWeight: FontWeight.w400,
        );

    return Container(
      decoration: linearGradientDecoration(context),
      child: MultiBlocProvider(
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
                    tabController: tabController,
                    initialContracts: widget.initQueryContracts != null
                        ? QueryList<Contract>(
                            data:
                                widget.initQueryContracts?.data.toList() ??
                                const <Contract>[],
                            currentPage:
                                widget.initQueryContracts?.currentPage ?? 0,
                            lastPage: widget.initQueryContracts?.lastPage ?? 0,
                          )
                        : null,
                    initialIncentives: widget.initQueryIncentives != null
                        ? QueryList<Incentive>(
                            data:
                                widget.initQueryIncentives?.data.toList() ??
                                const <Incentive>[],
                            currentPage:
                                widget.initQueryIncentives?.currentPage ?? 0,
                            lastPage: widget.initQueryIncentives?.lastPage ?? 0,
                          )
                        : null,
                  )
                  ..initData().then(
                    (String? value) => value != null && context.mounted
                        ? CustomSnackBar.error(context, message: value)
                        : null,
                  ),
          ),

          // Provide SpecialistsManagementCubit at the FinancialHistoryView level so it survives tab switches
          BlocProvider<SpecialistsManagementCubit>(
            create: (BuildContext context) => SpecialistsManagementCubit(
              UserRepository(
                salonId: appServices.salon!.id,
                userId: currentUser.id,
                apiBaseHelper: GetIt.I.get<ApiBaseHelper>(),
              ),
              isSetup: widget.isSetup,
            )..getAllSpecialists(),
          ),

          BlocProvider<UserSettingsCubit>.value(
            value: GetIt.I<UserSettingsCubit>(),
          ),
        ],
        child: BlocBuilder<FinancialHistoryCubit, FinancialHistoryState>(
          buildWhen:
              (FinancialHistoryState previous, FinancialHistoryState current) =>
                  previous.canPop != current.canPop ||
                  previous.currentTabIndex != current.currentTabIndex,
          builder: (BuildContext context, FinancialHistoryState fhState) {
            // Derive canPop from the actual current tab + active filters.
            // This avoids stale cubit `canPop` values from blocking back nav.
            final bool canPop = fhState.currentTabIndex == 0;

            return PopScope(
              // Allow pop only when we're on the first tab and no filters/selected user are active.
              canPop: canPop,
              onPopInvokedWithResult: (bool didPop, Object? result) {
                if (!didPop && tabController.index != 0) {
                  // User pressed back while not on first tab -> switch to first tab instead of popping.
                  tabController.animateTo(0);
                }
              },
              child: Scaffold(
                appBar: AppBar(
                  title: Text(LocaleKeys.team_and_contracts.tr()),
                  leading: NavigationHelper.buildBackButton(context),
                ),
                bottomNavigationBar:
                    BlocSelector<
                      FinancialHistoryCubit,
                      FinancialHistoryState,
                      int
                    >(
                      selector: (FinancialHistoryState state) =>
                          state.currentTabIndex,
                      builder: (BuildContext context, int tabIndex) {
                        final Widget? w = _buildBottomAction(context, tabIndex);
                        return w ?? const SizedBox.shrink();
                      },
                    ),
                body:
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
                              context
                                  .read<FinancialHistoryCubit>()
                                  .setSelectedUserId(normalizedUserId);
                              context
                                  .read<FinancialHistoryCubit>()
                                  .setDateRange(r.dateRange);
                              final String? errorMessage = await context
                                  .read<FinancialHistoryCubit>()
                                  .initData();
                              if (errorMessage != null && context.mounted) {
                                CustomSnackBar.error(
                                  context,
                                  message: errorMessage,
                                );
                              }
                              return errorMessage;
                            }

                            return Column(
                              children: <Widget>[
                                // Tabs
                                UnderlineTabs(
                                  tabs: <String>[
                                    LocaleKeys.team,
                                    LocaleKeys.contracts,
                                    LocaleKeys.incentives,
                                  ],
                                  controller: tabController,
                                  backgroundColor: kTransparent,
                                  fillWidth: true,
                                  slim: true,
                                  onTap: (int index) {
                                    tabController.animateTo(
                                      index,
                                      duration: kThemeAnimationDuration,
                                      curve: Curves.easeInOut,
                                    );
                                  },
                                ),

                                // Records
                                Expanded(
                                  child: TabBarView(
                                    controller: tabController,
                                    children: <Widget>[
                                      // Specialists Page (provide cubit here to avoid recreation on tab switches)
                                      BlocProvider<SpecialistsManagementCubit>(
                                        create: (BuildContext context) =>
                                            SpecialistsManagementCubit(
                                              UserRepository(
                                                salonId: appServices.salon!.id,
                                                userId: currentUser.id,
                                                apiBaseHelper: GetIt.I
                                                    .get<ApiBaseHelper>(),
                                              ),
                                              isSetup: widget.isSetup,
                                            )..getAllSpecialists(),
                                        child: SpecialistsManagementView(
                                          key: Key(
                                            'financial_history_specialists_management_view_${widget.specialistId ?? "all"}',
                                          ),
                                          isSetup: widget.isSetup,
                                          onSpecialistAdded:
                                              widget.onSpecialistAdded,
                                          isSubModule: true,
                                          hideBottomAction: true,
                                        ),
                                      ),

                                      // Contracts Page
                                      FinancialHistoryContractsPage(
                                        dateFormat: dateFormat,
                                        timeFormat: timeFormat,
                                        currency: currency,
                                        emptyListTextStyle: emptyListTextStyle,
                                        emptyListDescriptionTextStyle:
                                            emptyListDescriptionTextStyle,
                                        contractTextPadding:
                                            contractTextPadding,
                                        easyRefreshController:
                                            easyRefreshController,
                                        scrollController: scrollController,
                                        isInFinancialHistoryView: false,
                                        hideBottomAction: true,
                                      ).refreshOn(
                                        key: StaleKey.contracts,
                                        onRefresh: _onRefreshContracts,
                                      ),

                                      // Incentives Page with filter
                                      Column(
                                        children: <Widget>[
                                          BlocBuilder<
                                            FinancialHistoryCubit,
                                            FinancialHistoryState
                                          >(
                                            buildWhen:
                                                (
                                                  FinancialHistoryState
                                                  previous,
                                                  FinancialHistoryState current,
                                                ) =>
                                                    previous.specialists !=
                                                        current.specialists ||
                                                    previous.selectedUserId !=
                                                        current
                                                            .selectedUserId ||
                                                    previous.dateRange !=
                                                        current.dateRange,
                                            builder:
                                                (
                                                  BuildContext context,
                                                  FinancialHistoryState state,
                                                ) => Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                        14,
                                                        14,
                                                        14,
                                                        0,
                                                      ),
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: FinancialHistoryFilterButton(
                                                      activeCount: () {
                                                        int count = 0;
                                                        if (state
                                                                    .dateRange
                                                                    ?.startDate !=
                                                                null ||
                                                            state
                                                                    .dateRange
                                                                    ?.endDate !=
                                                                null) {
                                                          count += 1;
                                                        }
                                                        if (state
                                                                .selectedUserId !=
                                                            null) {
                                                          count += 1;
                                                        }
                                                        return count;
                                                      }(),
                                                      onTap: () => PremiumHelper.wrapMethodWithPremium(
                                                        context: context,
                                                        () => FinancialHistoryFiltersSheet.show(
                                                            context: context,
                                                            initialDateRange:
                                                                state.dateRange,
                                                            initialUserId:
                                                                state
                                                                    .selectedUserId ??
                                                                widget
                                                                    .specialistId,
                                                            specialists: state
                                                                .specialists,
                                                            showUsersFilter:
                                                                isAdmin,
                                                            onApply:
                                                                applyFinancialHistoryFilters,
                                                          ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                          ),
                                          Expanded(
                                            child:
                                                FinancialHistoryIncentivesPage(
                                                  currentUser: currentUser,
                                                  onIncentiveUpdated:
                                                      widget.onIncentiveUpdated,
                                                  dateFormat: dateFormat,
                                                  timeFormat: timeFormat,
                                                  currency: currency,
                                                  emptyListTextStyle:
                                                      emptyListTextStyle,
                                                  emptyListDescriptionTextStyle:
                                                      emptyListDescriptionTextStyle,
                                                  scrollController:
                                                      scrollController,
                                                  easyRefreshController:
                                                      incentivesRefreshController,
                                                  contractTextPadding:
                                                      contractTextPadding,
                                                  hideBottomAction: true,
                                                ).refreshOn(
                                                  key: StaleKey.incentives,
                                                  onRefresh:
                                                      _onRefreshIncentives,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                    ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget? _buildBottomAction(BuildContext context, int currentTabIndex) {
    final AppServices appServices = GetIt.I<AppServices>();
    final StackRouter appRouter = context.appRouter;

    bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
      action: FunctionAction.other,
      showSheet: true,
      context: context,
    );

    switch (currentTabIndex) {
      // Team tab - Add new team member button
      case 0:
        if (!PermissionHelper.hasPermission(PermissionKey.addTeamMember)) {
          return null;
        }
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child:
                BlocBuilder<
                  SpecialistsManagementCubit,
                  SpecialistsManagementState
                >(
                  builder:
                      (
                        BuildContext context,
                        SpecialistsManagementState state,
                      ) => ElevatedButton(
                        onPressed: () async {
                          if (!isFunctionActionAccessible()) {
                            return;
                          }
                          await appRouter.push(SpecialistEditingRoute());
                        },
                        child: Text(LocaleKeys.add_new_team_member.tr()),
                      ),
                ),
          ),
        );

      // Contracts tab - Add contract button
      case 1:
        if (!PermissionHelper.hasPermission(
          PermissionKey.manageTeamContracts,
        )) {
          return null;
        }
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: BlocBuilder<FinancialHistoryCubit, FinancialHistoryState>(
              builder: (BuildContext context, FinancialHistoryState state) =>
                  ElevatedButton(
                    onPressed: () async {
                      PremiumHelper.wrapMethodWithPremium(
                        context: context,
                        () async {
                          if (!isFunctionActionAccessible()) {
                            return;
                          }

                          // If we have a selected user ID, use that specialist
                          final String? selectedUserId = state.selectedUserId;
                          if (selectedUserId != null) {
                            final User? selectedUser = state.specialists
                                .where((User u) => u.id == selectedUserId)
                                .firstOrNull;
                            if (selectedUser != null) {
                              await appRouter.push(
                                NewContractRoute(
                                  specialistId: selectedUser.id ?? '',
                                  user: selectedUser,
                                ),
                              );
                              return;
                            }
                          }

                          // Otherwise show specialist selection sheet
                          _showSpecialistSelectionSheet(context, state);
                        },
                      );
                    },
                    child: Text(LocaleKeys.add_contract.tr()),
                  ),
            ),
          ),
        );

      // Incentives tab - Add incentive/deduction button
      case 2:
        if (!PermissionHelper.hasPermission(
          PermissionKey.manageTeamIncentivesDeductions,
        )) {
          return null;
        }
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: BlocBuilder<FinancialHistoryCubit, FinancialHistoryState>(
              builder: (BuildContext context, FinancialHistoryState state) {
                final String? specialistId =
                    state.selectedUserId ?? currentUser.id;
                final User? selectedUser = state.specialists
                    .where((User u) => u.id == specialistId)
                    .firstOrNull;

                // If the selected specialist is not active, don't show the button
                if (selectedUser != null && !selectedUser.isActivated) {
                  return const SizedBox.shrink();
                }

                return ElevatedButton(
                  onPressed: () async {
                    PremiumHelper.wrapMethodWithPremium(
                      context: context,
                      () async {
                        if (!isFunctionActionAccessible()) {
                          return;
                        }

                        await appRouter.push(NewIncentiveRoute());
                      },
                    );
                  },
                  child: Text(LocaleKeys.add_incentive_or_deduction.tr()),
                );
              },
            ),
          ),
        );

      default:
        return null;
    }
  }

  void _showSpecialistSelectionSheet(
    BuildContext context,
    FinancialHistoryState state,
  ) {
    final AppServices appServices = GetIt.I<AppServices>();
    final List<User> activeSpecialists = state.specialists
        .where((User u) => u.isActivated)
        .toList();

    if (activeSpecialists.isEmpty) {
      CustomSnackBar.error(
        context,
        message: LocaleKeys.you_have_no_active_team_members.tr(),
      );
      return;
    }

    CustomBottomSheet.show(
      context,
      height: 500,
      title: LocaleKeys.select_specialist.tr(),
      widget: (BuildContext sheetContext) => ListView.builder(
        itemCount: activeSpecialists.length,
        itemBuilder: (BuildContext context, int index) {
          final User specialist = activeSpecialists[index];
          return CustomListTile(
            backgroundColor: AppPalette.transparent,
            leadingHeight: 80,
            selectable: false,
            margin: const EdgeInsets.symmetric(vertical: 6),
            image: (specialist.imgUrl?.trim().isEmpty ?? true)
                ? kPersonPlaceholder.image
                : CachedNetworkImageProvider(specialist.imgUrl!),
            title: Text(specialist.name, style: context.textTheme.titleMedium),
            subTitle1: RoleChips(roles: specialist.roles),
            onPress: () async {
              Navigator.of(sheetContext).pop();

              if (!appServices.isFunctionAccessible(
                action: FunctionAction.other,
                showSheet: true,
                context: context,
              )) {
                return;
              }

              await context.appRouter.push(
                NewContractRoute(
                  specialistId: specialist.id ?? '',
                  user: specialist,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
