import 'package:auto_route/auto_route.dart';
import 'package:blurrycontainer/blurrycontainer.dart';
import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/refresh_on_visibility_extension.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/reservation_management/calendar_day_detail_view.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/modules/reservation_management/widgets/global_filter_button.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_calendar_legend.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_calendar_view.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_floating_toolbar.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_three_days_view.dart';
import 'package:salon_template/modules/reservation_management/widgets/view_mode_tab_bar.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/gradient_background.dart';
import 'package:salon_template/widgets/reservation_card.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/on_initialized.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class ReservationManagementView extends StatefulWidget {
  /// Optional ID of the currently selected reservation (for highlighting).
  /// When provided, the matching reservation card will be highlighted.
  final String? selectedReservationId;

  const ReservationManagementView({this.selectedReservationId, super.key});

  @override
  State<ReservationManagementView> createState() =>
      _ReservationManagementViewState();
}

class _ReservationManagementViewState extends State<ReservationManagementView>
    with SingleTickerProviderStateMixin {
  void _triggerRefresh() {
    if (!mounted) {
      return;
    }
    final ReservationManagementCubit cubit = context
        .read<ReservationManagementCubit>();
    if (cubit.state.viewMode == ReservationViewMode.list) {
      easyRefreshController.callRefresh();
    } else {
      cubit.updateReservationGroup(reloadAllData: true);
    }
  }

  final AppServices appServices = GetIt.I<AppServices>();
  final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
  late final Salon salon = appServices.salon ?? kNullSalon;
  late final User user = appServices.user ?? kNullUser;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final ScrollController scrollController = ScrollController();
  final TextEditingController selectedYear = TextEditingController();

  // TabController removed; view mode is driven by cubit state
  double _previousScale = 1.0;
  bool _hasAutoRefreshedList = false;

  // Preserve FAB across toolbar rebuilds so it doesn't reanimate unnecessarily
  final GlobalKey _fabKey = GlobalKey();
  // Preserve ViewModeTabBar across view switches to keep animations stable
  final GlobalKey _viewModeTabBarKey = GlobalKey();

  bool isFunctionActionAccessible({
    FunctionAction action = FunctionAction.other,
  }) => appServices.isFunctionAccessible(
    action: action,
    showSheet: true,
    context: context,
  );

  @override
  void initState() {
    super.initState();
    // _tabController removed
    if (GetIt.I.isRegistered<RefreshManager>()) {
      final RefreshManager refreshManager = GetIt.I<RefreshManager>();
      refreshManager.registerCallback(
        StaleKey.reservationManagement,
        _triggerRefresh,
      );
    }

    if (kIsWeb) {
      final ReservationManagementCubit cubit = context
          .read<ReservationManagementCubit>();
      _updateContextMenu(cubit.state.viewMode);
    }

    if (GetIt.I.isRegistered<OnInitialized>()) {
      GetIt.I.get<OnInitialized>().call(context: context);

      // Unregister the OnInitialized callback after it is called.
      GetIt.I.unregister<OnInitialized>();
    }
  }

  void _updateContextMenu(ReservationViewMode viewMode) {
    if (!kIsWeb) return;
    if (viewMode == ReservationViewMode.threeDays ||
        viewMode == ReservationViewMode.month) {
      BrowserContextMenu.disableContextMenu();
    } else {
      BrowserContextMenu.enableContextMenu();
    }
  }

  /// Build the day detail content widget.
  /// Returns null if no day is expanded.
  Widget? _buildDayDetailContent(
    BuildContext context,
    ReservationManagementCubit cubit,
    ReservationManagementState state,
    String timeFormat,
    String dateFormat,
    String currency,
  ) {
    if (state.expandedDay == null || state.expandedDayContext == null) {
      return null;
    }

    return CalendarDayDetailView(
      selectedDay: state.expandedDay!,
      contextDates: state.expandedDayContext!,
      isLoading: state.calendarRequestStatus.isLoading,
      allReservations: state.viewMode == ReservationViewMode.list
          ? state.reservations.data
          : state.calendarReservations.data,
      reservationsByDay: state.viewMode == ReservationViewMode.list
          ? state.dailyReservations
          : state.calendarDailyReservations,
      specialists: state.specialists,
      allServices: state.allServices,
      allServicesPackages: state.allServicesPackages,
      currency: currency,
      timeFormat: timeFormat,
      dateFormat: dateFormat,
      onCollapse: () => cubit.collapseDayDetail(),
      onDayChanged: cubit.navigateToExpandedDay,
      onReservationUpdated: cubit.updateReservation,
      selectedReservationId: widget.selectedReservationId,
    );
  }

  void sendReservationCardClickEvent(Reservation reservation, User specialist) {
    final String dayName = DateFormat('EEEE').format(reservation.startTime);

    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.appointmentClicked,
        properties: <String, dynamic>{
          'id': int.tryParse(reservation.id ?? '') ?? (reservation.id ?? ''),
          'number':
              int.tryParse(reservation.id ?? '') ?? (reservation.id ?? ''),
          'date': DateFormat('yyyy-MM-dd').format(reservation.startTime),
          'time': DateFormat('HH:mm').format(reservation.startTime),
          'day_name': dayName,
          'status': reservation.status.name,
          'amount': reservation.totalPrice.toString(),
          'specialist_name': specialist.name,
          'services': reservation.services.map((Service s) => s.name).toList(),
        },
      ),
    );
  }

  void _dismissLegend(UserPreferences userPreferences) {
    // because this callback may be invoked from contexts where the
    // BlocProvider isn't available (e.g. after navigation/overlay changes).
    final ReservationManagementCubit? cubit = GetIt.I
        .getSafe<ReservationManagementCubit>();
    if (cubit != null) {
      cubit.setLegendVisible(false);
    } else {
      try {
        context.read<ReservationManagementCubit>().setLegendVisible(false);
      } catch (_) {
        // If still not available, ignore — we only want to persist the preference below.
      }
    }

    // Persist preference so legend is not shown again
    try {
      final UserPreferences updatedPreferences = userPreferences.copyWith(
        showReservationCalendarLegend: false,
      );
      final AppServices? appServices = GetIt.I.getSafe<AppServices>();
      if (appServices != null) {
        appServices.updateUserPreferences(updatedPreferences);
      }
    } catch (_) {
      // Ignore errors
    }
  }

  int _activeFiltersCount(FilterData filterData, ReservationViewMode viewMode) {
    int count = 0;
    // Sort should be counted only when it actually applies to the
    // current view. Some sort modes don't apply to calendar date grouping.
    final bool isCalendarView =
        viewMode == ReservationViewMode.month ||
        viewMode == ReservationViewMode.threeDays ||
        viewMode == ReservationViewMode.currentDay;
    if (filterData.sortBy != null && filterData.sortBy != SortBy.newest) {
      final bool sortApplies =
          !isCalendarView || (filterData.sortBy?.ableToDateGroup ?? true);
      if (sortApplies) count += 1;
    }

    // In calendar-like views, explicit start/end date filters are ignored
    // by the cubit (they're applied only in list view). Only count the
    // date filter when the current view uses it.
    if (!isCalendarView &&
        (filterData.startDate != null || filterData.endDate != null)) {
      count += 1;
    }

    count += filterData.statuses.length;
    count += filterData.paymentMethods.length;
    count += filterData.specialistsIds.length;
    count += filterData.servicesIds.length;
    count += filterData.servicesPackageIds.length;
    return count;
  }

  /// Show confirmation dialog for creating a reservation at selected time
  void _showCreateReservationConfirmation(
    DateTime selectedDateTime,
    bool hasTime,
  ) {
    final Locale locale = Localizations.localeOf(context);
    final String formattedDate = selectedDateTime.formatWithLatinDigits(
      'yMMMMd',
      locale.languageCode,
    );
    final String formattedTime = hasTime
        ? selectedDateTime.formatLocalizedTimeWithLatin(locale: locale)
        : '';

    CustomBottomSheet.show(
      context,
      title: LocaleKeys.add_reservation.tr(),
      height: 400,
      useRootNavigator: true,
      widget: (BuildContext ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Spacer(),
          FaIcon(
            FontAwesomeIcons.solidCalendarPlus,
            size: 60,
            color: context.appColors.primary,
          ),

          const Gap(20),
          Text(
            formattedDate,
            style: context.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (hasTime) ...<Widget>[
            const Gap(6),
            Text(formattedTime, style: context.textTheme.bodyMedium),
          ],
          const Gap(12),
          Text(
            LocaleKeys.create_reservation_confirmation.tr(),
            style: context.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const Gap(18),
          const Spacer(),

          Row(
            spacing: 12,
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => ctx.router.pop(),
                  child: Text(LocaleKeys.cancel.tr()),
                ),
              ),

              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ctx.router.pop();
                    ctx.router.push(
                      NewReservationRoute(
                        initialDateTime: selectedDateTime,
                        isQuickTimeMode: !hasTime,
                        onReservationCreated: (Reservation value) {
                          final ReservationManagementCubit cubit = context
                              .read<ReservationManagementCubit>();
                          if (cubit.isClosed) {
                            return;
                          }
                          cubit.upsertReservation(value, refreshAfter: true);
                        },
                      ),
                    );
                  },
                  child: Text(LocaleKeys.create_reservation.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    if (GetIt.I.isRegistered<RefreshManager>()) {
      final RefreshManager refreshManager = GetIt.I<RefreshManager>();
      refreshManager.unregisterCallback(StaleKey.reservationManagement);
    }
    easyRefreshController.dispose();
    scrollController.dispose();
    selectedYear.dispose();
    // _tabController removed
    if (kIsWeb) {
      BrowserContextMenu.enableContextMenu();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.appRouter;

    final bool showBottomButton =
        PermissionHelper.hasPermission(PermissionKey.viewAppointments) &&
        !PermissionHelper.hasPermission(PermissionKey.viewPurchases) &&
        PermissionHelper.hasPermission(PermissionKey.createAppointment);

    return BlocProvider<UserSettingsCubit>.value(
      value: GetIt.I<UserSettingsCubit>(),
      child: GradientBackground(
        color: context.appColors.primary.withAlpha(100),
        child: BlocConsumer<ReservationManagementCubit, ReservationManagementState>(
          listenWhen:
              (
                ReservationManagementState previous,
                ReservationManagementState current,
              ) => previous.viewMode != current.viewMode,
          listener: (BuildContext context, ReservationManagementState state) =>
              _updateContextMenu(state.viewMode),
          builder: (BuildContext context, ReservationManagementState state) => Stack(
            children: <Widget>[
              Scaffold(
                backgroundColor: kTransparent,
                body: Stack(
                  children: <Widget>[
                    BlocSelector<
                      UserSettingsCubit,
                      UserSettingsState,
                      Tuple2<UserPreferences, Currency?>
                    >(
                      selector: (UserSettingsState state) =>
                          Tuple2<UserPreferences, Currency?>(
                            state.userPreferences,
                            state.salonSettings?.currency,
                          ),
                      builder:
                          (
                            BuildContext context,
                            Tuple2<UserPreferences, Currency?> settings,
                          ) {
                            final UserPreferences userPreferences =
                                settings.value1;
                            final String timeFormat =
                                userPreferences.timeFormat;
                            final String dateFormat =
                                userPreferences.dateFormat;
                            final String currency =
                                settings.value2?.code ??
                                settings.value2?.code ??
                                '';

                            return BlocBuilder<
                              ReservationManagementCubit,
                              ReservationManagementState
                            >(
                              builder:
                                  (
                                    BuildContext context,
                                    ReservationManagementState state,
                                  ) {
                                    // Sync TabController with viewMode`
                                    // TabController removed; UI driven directly from cubit viewMode

                                    // Auto-refresh the list once the first time the list view appears.
                                    // We use the controller to trigger refresh manually and disable
                                    // the built-in `refreshOnStart` so switching views doesn't
                                    // re-trigger refresh repeatedly.
                                    if (state.viewMode ==
                                            ReservationViewMode.list &&
                                        !_hasAutoRefreshedList &&
                                        state.reservations.data.isEmpty) {
                                      _hasAutoRefreshedList = true;
                                      WidgetsBinding.instance.addPostFrameCallback((
                                        _,
                                      ) {
                                        if (mounted) {
                                          try {
                                            easyRefreshController.callRefresh();
                                          } catch (_) {
                                            // ignore any errors if controller isn't ready
                                          }
                                        }
                                      });
                                    } else if (state
                                        .reservations
                                        .data
                                        .isNotEmpty) {
                                      // If we already have data, mark as refreshed so we don't trigger it later
                                      _hasAutoRefreshedList = true;
                                    }

                                    // Wrap with EasyRefresh only for list view
                                    if (state.viewMode ==
                                        ReservationViewMode.list) {
                                      return EasyRefresh.builder(
                                        key: const ValueKey(
                                          'list_view_refresh',
                                        ),
                                        controller: easyRefreshController,
                                        refreshOnStart: false,
                                        resetAfterRefresh: true,
                                        callRefreshOverOffset: 50,
                                        scrollBehaviorBuilder:
                                            (ScrollPhysics? physics) =>
                                                const BouncingScrollBehavior(),
                                        onRefresh: () async {
                                          final bool isSuccess = await context
                                              .read<
                                                ReservationManagementCubit
                                              >()
                                              .updateReservationGroup(
                                                reloadAllData: true,
                                              );
                                          return isSuccess
                                              ? IndicatorResult.success
                                              : IndicatorResult.fail;
                                        },
                                        onLoad: () async {
                                          final bool isSuccess = await context
                                              .read<
                                                ReservationManagementCubit
                                              >()
                                              .loadMoreReservations();
                                          return isSuccess
                                              ? IndicatorResult.success
                                              : IndicatorResult.noMore;
                                        },
                                        header: ClassicHeader(
                                          position: IndicatorPosition.locator,
                                          showMessage: false,
                                          safeArea: true,
                                          clamping: false,
                                          spacing: 0,
                                          triggerOffset: 24,
                                          textBuilder:
                                              (
                                                BuildContext context,
                                                IndicatorState state,
                                                String text,
                                              ) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                    ),
                                                child: Text(
                                                  text,
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                        color: context
                                                            .appColors
                                                            .onSurfaceTertiary,
                                                      ),
                                                ),
                                              ),
                                          dragText: LocaleKeys.pull_to_refresh
                                              .tr(),
                                          armedText: LocaleKeys.drop_to_refresh
                                              .tr(),
                                          readyText: LocaleKeys.refreshing.tr(),
                                          processingText: LocaleKeys.refreshing
                                              .tr(),
                                          processedText: LocaleKeys
                                              .refreshed_successfully
                                              .tr(),
                                          failedText: LocaleKeys
                                              .failed_refreshed
                                              .tr(),
                                          noMoreText: LocaleKeys.no_more_data
                                              .tr(),
                                          messageText: LocaleKeys.loading.tr(),
                                        ),
                                        footer: ClassicFooter(
                                          position: IndicatorPosition.locator,
                                          triggerOffset: 50,
                                          messageBuilder:
                                              (
                                                BuildContext context,
                                                IndicatorState state,
                                                String? text,
                                                DateTime? lastUpdated,
                                              ) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                    ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: <Widget>[
                                                    Text(
                                                      text ?? '',
                                                      style: textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                            color: context
                                                                .appColors
                                                                .onSurfaceTertiary,
                                                          ),
                                                    ),
                                                    if (lastUpdated != null)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              bottom: 5.0,
                                                            ),
                                                        child: Text(
                                                          '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTimeWithLatinDigits(timeFormat: timeFormat, languageCode: languageCode)}',
                                                          style: textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                                color: context
                                                                    .appColors
                                                                    .onSurfaceTertiary,
                                                              ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                          textBuilder:
                                              (
                                                BuildContext context,
                                                IndicatorState state,
                                                String text,
                                              ) => Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                    ),
                                                child: Text(
                                                  text,
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                        color: context
                                                            .appColors
                                                            .onSurfaceTertiary,
                                                      ),
                                                ),
                                              ),
                                          dragText: LocaleKeys.pull_to_refresh
                                              .tr(),
                                          armedText: LocaleKeys.drop_to_refresh
                                              .tr(),
                                          readyText: LocaleKeys.refreshing.tr(),
                                          processingText: LocaleKeys.refreshing
                                              .tr(),
                                          processedText: LocaleKeys
                                              .refreshed_successfully
                                              .tr(),
                                          failedText: LocaleKeys
                                              .failed_refreshed
                                              .tr(),
                                          noMoreText: LocaleKeys.no_more_data
                                              .tr(),
                                          showMessage: false,
                                        ),
                                        childBuilder:
                                            (
                                              BuildContext context,
                                              ScrollPhysics physics,
                                            ) => CustomScrollView(
                                              physics: physics,
                                              controller: scrollController,
                                              slivers: <Widget>[
                                                SliverAppBar(
                                                  expandedHeight: 1,
                                                  stretchTriggerOffset: 1,
                                                  toolbarHeight: 50,
                                                  automaticallyImplyLeading:
                                                      false,
                                                  pinned: false,
                                                  floating: true,
                                                  snap: true,
                                                  backgroundColor:
                                                      context.appColors.surface,
                                                  elevation: 0,
                                                  stretch: false,
                                                  flexibleSpace: FlexibleSpaceBar(
                                                    background: Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 16,
                                                          ),
                                                      child: Row(
                                                        spacing: 8,
                                                        children: <Widget>[
                                                          Expanded(
                                                            child: ViewModeTabBar(
                                                              key:
                                                                  _viewModeTabBarKey,
                                                              currentIndex:
                                                                  state
                                                                      .viewMode
                                                                      .index,
                                                              groupId:
                                                                  'reservation_management_view',
                                                              onTap: (int index) {
                                                                final ReservationViewMode
                                                                mode = ReservationViewMode
                                                                    .values[index];
                                                                context
                                                                    .read<
                                                                      ReservationManagementCubit
                                                                    >()
                                                                    .setViewMode(
                                                                      mode,
                                                                    );
                                                              },
                                                            ),
                                                          ),
                                                          GlobalFilterButton(
                                                            activeCount:
                                                                _activeFiltersCount(
                                                                  state
                                                                      .filterData,
                                                                  state
                                                                      .viewMode,
                                                                ),
                                                            onTap: () {
                                                              final ReservationManagementCubit
                                                              cubit = context
                                                                  .read<
                                                                    ReservationManagementCubit
                                                                  >();
                                                              cubit.eventSender?.addEvent(
                                                                AnalyticsEvent(
                                                                  cubit
                                                                      .shareekEventTags
                                                                      .appointmentsFilterClicked,
                                                                  properties:
                                                                      <
                                                                        String,
                                                                        dynamic
                                                                      >{
                                                                        'action':
                                                                            'open',
                                                                      },
                                                                ),
                                                              );
                                                              GlobalFiltersSheet.show(
                                                                context:
                                                                    context,
                                                                state: state,
                                                                userPreferences:
                                                                    userPreferences,
                                                                timeFormat:
                                                                    timeFormat,
                                                                dateFormat:
                                                                    dateFormat,
                                                                currency:
                                                                    currency,
                                                                easyRefreshController:
                                                                    easyRefreshController,
                                                                scrollController:
                                                                    scrollController,
                                                                user: user,
                                                                isFunctionActionAccessible:
                                                                    isFunctionActionAccessible,
                                                              );
                                                            },
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const HeaderLocator.sliver(),
                                                const SliverGap(20),
                                                ..._buildListViewSlivers(
                                                  context,
                                                  state,
                                                  timeFormat,
                                                  dateFormat,
                                                  currency,
                                                  appRouter,
                                                  textTheme,
                                                  size,
                                                  languageCode,
                                                  showBottomButton,
                                                ),
                                                const FooterLocator.sliver(
                                                  clearExtent: false,
                                                ),
                                              ],
                                            ),
                                      );
                                    }

                                    // For non-list views, use NestedScrollView to coordinate SliverAppBar with nested scrolling
                                    return NestedScrollView(
                                      controller: scrollController,
                                      floatHeaderSlivers: true,
                                      headerSliverBuilder:
                                          (
                                            BuildContext context,
                                            bool innerBoxIsScrolled,
                                          ) => <Widget>[
                                            SliverAppBar(
                                              expandedHeight: 1,
                                              stretchTriggerOffset: 1,
                                              toolbarHeight: 50,
                                              automaticallyImplyLeading: false,
                                              pinned: false,
                                              floating: true,
                                              snap: true,
                                              backgroundColor:
                                                  context.appColors.surface,
                                              elevation: 0,
                                              stretch: false,
                                              forceElevated: innerBoxIsScrolled,
                                              flexibleSpace: FlexibleSpaceBar(
                                                background: Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                      ),
                                                  child: Row(
                                                    spacing: 8,
                                                    children: <Widget>[
                                                      Expanded(
                                                        child: ViewModeTabBar(
                                                          key:
                                                              _viewModeTabBarKey,
                                                          currentIndex: state
                                                              .viewMode
                                                              .index,
                                                          groupId:
                                                              'reservation_management_view',
                                                          onTap: (int index) {
                                                            final ReservationViewMode
                                                            mode = ReservationViewMode
                                                                .values[index];
                                                            context
                                                                .read<
                                                                  ReservationManagementCubit
                                                                >()
                                                                .setViewMode(
                                                                  mode,
                                                                );
                                                          },
                                                        ),
                                                      ),
                                                      GlobalFilterButton(
                                                        activeCount:
                                                            _activeFiltersCount(
                                                              state.filterData,
                                                              state.viewMode,
                                                            ),
                                                        onTap: () => GlobalFiltersSheet.show(
                                                          context: context,
                                                          state: state,
                                                          userPreferences:
                                                              userPreferences,
                                                          timeFormat:
                                                              timeFormat,
                                                          dateFormat:
                                                              dateFormat,
                                                          currency: currency,
                                                          easyRefreshController:
                                                              easyRefreshController,
                                                          scrollController:
                                                              scrollController,
                                                          user: user,
                                                          isFunctionActionAccessible:
                                                              isFunctionActionAccessible,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                      body: _buildViewContent(
                                        context,
                                        context
                                            .read<ReservationManagementCubit>(),
                                        userPreferences,
                                        timeFormat,
                                        dateFormat,
                                        currency,
                                        appRouter,
                                        textTheme,
                                        size,
                                        languageCode,
                                        showBottomButton,
                                      ),
                                    );
                                  },
                            );
                          },
                    ),

                    // Refactored: use `ReservationFloatingToolbar` so toolbar is consistent across views
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 16,
                      child:
                          BlocSelector<
                            ReservationManagementCubit,
                            ReservationManagementState,
                            ReservationViewMode
                          >(
                            selector: (ReservationManagementState s) =>
                                s.viewMode,
                            builder:
                                (
                                  BuildContext context,
                                  ReservationViewMode viewMode,
                                ) => ReservationFloatingToolbar(
                                  fabKey: _fabKey,
                                  easyRefreshController: easyRefreshController,
                                  appRouter: appRouter,
                                  isFunctionActionAccessible:
                                      isFunctionActionAccessible,
                                  isPrimaryActionVisible: showBottomButton,
                                  isNavBarVisible:
                                      viewMode == ReservationViewMode.list,
                                ),
                          ),
                    ),
                  ],
                ),
              ),

              // Day detail overlay - shown when a day is expanded
              BlocSelector<
                UserSettingsCubit,
                UserSettingsState,
                Tuple2<UserPreferences, Currency?>
              >(
                selector: (UserSettingsState userState) =>
                    Tuple2<UserPreferences, Currency?>(
                      userState.userPreferences,
                      userState.salonSettings?.currency,
                    ),
                builder:
                    (
                      BuildContext context,
                      Tuple2<UserPreferences, Currency?> settings,
                    ) {
                      final String timeFormat = settings.value1.timeFormat;
                      final String dateFormat = settings.value1.dateFormat;
                      final String currency = settings.value2?.code ?? '';
                      final ReservationManagementCubit cubit = context
                          .read<ReservationManagementCubit>();
                      final bool isExpanded =
                          state.expandedDay != null &&
                          state.expandedDayContext != null;

                      return Positioned.fill(
                        child: IgnorePointer(
                          ignoring: !isExpanded,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder:
                                (Widget child, Animation<double> animation) =>
                                    SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 1),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                            child: isExpanded
                                ? _buildDayDetailContent(
                                    context,
                                    cubit,
                                    state,
                                    timeFormat,
                                    dateFormat,
                                    currency,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      );
                    },
              ),
            ],
          ),
        ),
      ),
    ).refreshOn(
      key: StaleKey.reservationManagement,
      onRefresh: _triggerRefresh,
    );
  }

  /// Build view content based on selected view mode
  Widget _buildViewContent(
    BuildContext context,
    ReservationManagementCubit cubit,
    UserPreferences userPreferences,
    String timeFormat,
    String dateFormat,
    String currency,
    StackRouter appRouter,
    TextTheme textTheme,
    Size size,
    String languageCode,
    bool showBottomButton,
  ) {
    final ReservationManagementState state = cubit.state;

    return _buildCalendarViews(
      context,
      state,
      userPreferences,
      timeFormat,
      dateFormat,
      currency,
      appRouter,
      textTheme,
      size,
      languageCode,
      showBottomButton,
    );
  }

  /// Build calendar views based on view mode
  Widget _buildCalendarViews(
    BuildContext context,
    ReservationManagementState state,
    UserPreferences userPreferences,
    String timeFormat,
    String dateFormat,
    String currency,
    StackRouter appRouter,
    TextTheme textTheme,
    Size size,
    String languageCode,
    bool showBottomButton,
  ) {
    final bool showLegendPref =
        (userPreferences.toJson()['showReservationCalendarLegend'] as bool?) ??
        true;
    // Common onDayTap handler for all calendar views
    void onDayTap(DateTime date, List<Reservation> dayReservations) {
      // Generate context dates based on current view mode
      final List<DateTime> contextDates;
      switch (state.viewMode) {
        case ReservationViewMode.threeDays:
          // threeDays: provide a 30-day context window centered on the tapped day.
          // Use an even window of 30 days with the tapped date near the center.
          const int windowSize = 30;
          final int half = windowSize ~/ 2; // 15
          contextDates = List.generate(
            windowSize,
            (int index) => date.add(Duration(days: index - half)),
          );
          break;
        case ReservationViewMode.month:
          // Month view: provide all days in the month.
          // `state.monthPageIndex` is an index into a generated months list
          // that contains previous year, current year, and next year months
          // (indices 0..35). Map that index back to year/month.
          final int monthIndex = state.monthPageIndex;
          final int currentYear =
              DateTimeUtils.getCurrentTimeInSalonTimezone().year;
          final int year = currentYear + (monthIndex ~/ 12) - 1;
          final int month = (monthIndex % 12) + 1;
          final DateTime monthDate = DateTime(year, month, 1);
          final int daysInMonth = DateTime(
            monthDate.year,
            monthDate.month + 1,
            0,
          ).day;
          contextDates = List.generate(
            daysInMonth,
            (int index) => DateTime(monthDate.year, monthDate.month, index + 1),
          );
          break;
        default:
          contextDates = <DateTime>[date];
      }

      // Expand the day detail inline
      context.read<ReservationManagementCubit>().expandDay(date, contextDates);
    }

    switch (state.viewMode) {
      case ReservationViewMode.list:
        // List view is now handled at root level with EasyRefresh
        // Return empty container as placeholder
        return Container(
          key: const ValueKey('list_view_placeholder'),
          child: const SizedBox.shrink(),
        );

      case ReservationViewMode.currentDay:
        return PopScope(
          canPop: false,
          onPopInvoked: (bool didPop) {
            context.read<ReservationManagementCubit>().setViewMode(
              ReservationViewMode.list,
            );
          },
          child: CalendarDayDetailView(
            selectedDay: state.currentDayDate,
            contextDates: const <DateTime>[],
            isLoading: state.calendarRequestStatus.isLoading,
            removeTopBar: true,
            allReservations: state.calendarReservations.data,
            reservationsByDay: state.calendarDailyReservations,
            specialists: state.specialists,
            allServices: state.allServices,
            allServicesPackages: state.allServicesPackages,
            currency: currency,
            timeFormat: timeFormat,
            dateFormat: dateFormat,
            onRefresh: () async {
              context.read<ReservationManagementCubit>().setCurrentDayDate(
                state.currentDayDate,
                refreshImmediately: true,
              );
              return IndicatorResult.success;
            },
            onDayChanged: (DateTime day) => context
                .read<ReservationManagementCubit>()
                .setCurrentDayDate(day, refreshImmediately: true),
            onReservationUpdated: (Reservation value) => context
                .read<ReservationManagementCubit>()
                .updateReservation(value),
          ),
        );

      case ReservationViewMode.month:
        return PopScope(
          canPop: false,
          onPopInvoked: (bool didPop) {
            final bool isExpanded =
                state.expandedDay != null && state.expandedDayContext != null;
            if (isExpanded) {
              // If day detail is expanded, collapse it first
              context.read<ReservationManagementCubit>().collapseDayDetail();
              return;
            }
            context.read<ReservationManagementCubit>().setViewMode(
              ReservationViewMode.list,
            );
          },
          child: GestureDetector(
            key: const ValueKey('month_view_gesture_detector'),
            onScaleStart: (ScaleStartDetails details) {
              _previousScale = 1.0;
            },
            onScaleUpdate: (ScaleUpdateDetails details) {
              // Zoom in to three-days view (pinch out)
              if (details.scale > _previousScale && details.scale > 1.3) {
                _previousScale = 1.0;
                context.read<ReservationManagementCubit>().setViewMode(
                  ReservationViewMode.threeDays,
                );
              }
            },
            onScaleEnd: (ScaleEndDetails details) {
              _previousScale = 1.0;
            },
            child: Column(
              key: const ValueKey('month_view'),
              children: <Widget>[
                if (state.isLegendVisible && showLegendPref)
                  ReservationCalendarLegend(
                    onDismiss: () => _dismissLegend(userPreferences),
                  ),
                Expanded(
                  child: Stack(
                    children: <Widget>[
                      NotificationListener<ScrollNotification>(
                        onNotification: (ScrollNotification notification) =>
                            true,
                        child: Builder(
                          builder: (BuildContext context) {
                            // Generate combined reservations with shimmer dummies when loading
                            final List<Reservation> displayReservations =
                                state.calendarReservations.data;

                            return ReservationCalendarView(
                              reservations: displayReservations,
                              specialists: state.specialists,
                              initialPage: state.monthPageIndex,
                              onPageChanged: (int index) => context
                                  .read<ReservationManagementCubit>()
                                  .setMonthPageIndex(index),
                              onDayTap: onDayTap,
                              onTimeLongPress:
                                  _showCreateReservationConfirmation,
                              enableShimmer:
                                  state.calendarRequestStatus.isLoading,
                              bottomPadding: 88,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );

      case ReservationViewMode.threeDays:
        return PopScope(
          canPop: false,
          onPopInvoked: (bool didPop) {
            final bool isExpanded =
                state.expandedDay != null && state.expandedDayContext != null;
            if (isExpanded) {
              // If day detail is expanded, collapse it first
              context.read<ReservationManagementCubit>().collapseDayDetail();
              return;
            }
            context.read<ReservationManagementCubit>().setViewMode(
              ReservationViewMode.list,
            );
          },
          child: Column(
            key: const ValueKey('three_days_view'),
            children: <Widget>[
              if (state.isLegendVisible && showLegendPref)
                ReservationCalendarLegend(
                  onDismiss: () => _dismissLegend(userPreferences),
                ),
              Expanded(
                child: Stack(
                  children: <Widget>[
                    Builder(
                      builder: (BuildContext context) {
                        // Generate combined reservations with shimmer dummies when loading
                        final List<Reservation> displayReservations =
                            state.calendarReservations.data;

                        return ReservationThreeDaysView(
                          reservations: displayReservations,
                          specialists: state.specialists,
                          initialPage: state.threeDaysPageIndex,
                          onPageChanged: (int index) => context
                              .read<ReservationManagementCubit>()
                              .setThreeDaysPageIndex(index),
                          onDayTap: onDayTap,
                          isExpanded: state.isTimelineExpanded,
                          onTimeLongPress: _showCreateReservationConfirmation,
                          enableShimmer: state.calendarRequestStatus.isLoading,
                          bottomPadding: 88,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }

  /// Build list view slivers for integration into root CustomScrollView
  List<Widget> _buildListViewSlivers(
    BuildContext context,
    ReservationManagementState state,
    String timeFormat,
    String dateFormat,
    String currency,
    StackRouter appRouter,
    TextTheme textTheme,
    Size size,
    String languageCode,
    bool showBottomButton,
  ) {
    final Map<String, List<Reservation>> dailyReservations =
        state.dailyReservations;

    return <Widget>[
      ...dailyReservations.isEmpty
          ? <Widget>[
              state.requestStatus.isLoading
                  ? Skeletonizer.sliver(
                      enabled: true,
                      child: ResponsiveSliverGridList(
                        minItemWidth: kMinItemWidthRGL,
                        maxItemsPerRow: kMaxItemsPerRowRGL,
                        verticalGridMargin: kVerticalGridMargin,
                        verticalGridSpacing: kVerticalGridSpacingRGL + 10,
                        sliverChildBuilderDelegateOptions:
                            kSliverChildBuilderDelegateOptionsRGL,
                        horizontalGridMargin: kHorizontalGridSpacingRGL,
                        children: List<Widget>.generate(
                          10,
                          (int i) => ReservationCard(
                            reservation: DummyData.reservations.first,
                            specialist: DummyData.users.first,
                            services: DummyData.services,
                            servicesPackages: DummyData.servicesPackages,
                            currency: currency,
                            timeFormat: timeFormat,
                            dateFormat: dateFormat,
                          ),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: EdgeInsets.fromLTRB(40, size.height * .2, 40, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            // Image
                            Padding(
                              padding: const EdgeInsets.all(10.0),
                              child: SvgPicture.asset(
                                AppStrings.calenderImage,
                                width: 130,
                              ),
                            ),

                            // Title
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6.0,
                              ),
                              child: Text(
                                LocaleKeys.reservations.tr(),
                                style: textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            // Subtitle
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: Text(
                                LocaleKeys.no_reservations_added_yet.tr(),
                                textAlign: TextAlign.center,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: context.appColors.onSurfaceTertiary,
                                ),
                              ),
                            ),

                            // Button to move to [NewReservationView]
                            if (!showBottomButton &&
                                PermissionHelper.hasPermission(
                                  PermissionKey.createAppointment,
                                ))
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 20.0,
                                ),
                                child: ElevatedButton(
                                  onPressed: () async =>
                                      isFunctionActionAccessible(
                                        action: FunctionAction.addReservation,
                                      )
                                      ? appRouter.push(
                                          NewReservationRoute(
                                            onReservationCreated:
                                                (Reservation value) {
                                                  final ReservationManagementCubit
                                                  cubit = context
                                                      .read<
                                                        ReservationManagementCubit
                                                      >();
                                                  if (cubit.isClosed) {
                                                    return;
                                                  }
                                                  cubit.upsertReservation(
                                                    value,
                                                    refreshAfter: true,
                                                  );
                                                },
                                          ),
                                        )
                                      : null,
                                  child: Text(
                                    LocaleKeys.adding_reservation.tr(),
                                    style: textTheme.titleLarge?.copyWith(
                                      color: context.appColors.onPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
            ]
          : <Widget>[
              if (state.filterData.sortBy?.ableToDateGroup ?? true)
                ...dailyReservations.keys.map(
                  (String dayIndex) => SliverStickyHeader.builder(
                    builder:
                        (BuildContext context, SliverStickyHeaderState state) {
                          final Reservation firstReservation =
                              dailyReservations[dayIndex]!.first;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: BlurryContainer(
                              blur: 5,
                              elevation: 0,
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              borderRadius: const BorderRadius.all(
                                Radius.circular(kRadius),
                              ),
                              color: context.appColors.surface.withOpacity(
                                0.60,
                              ),

                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  // Date
                                  Text(
                                    firstReservation.startTime
                                        .formatDateWithRelativeInfoLatin(
                                          dateFormat: dateFormat,
                                          languageCode: languageCode,
                                        ),
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),

                                  // Numbers of reservations in this day
                                  Text(
                                    '(${dailyReservations[dayIndex]!.length})',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                    sliver: ResponsiveSliverGridList(
                      minItemWidth: kMinItemWidthRGL,
                      maxItemsPerRow: kMaxItemsPerRowRGL,
                      verticalGridSpacing: kVerticalGridSpacingRGL,
                      sliverChildBuilderDelegateOptions:
                          kSliverChildBuilderDelegateOptionsRGL,
                      verticalGridMargin: kVerticalGridMargin,
                      horizontalGridMargin: kHorizontalGridSpacingRGL,
                      children: List<Widget>.generate(
                        dailyReservations[dayIndex]!.length,
                        (int i) {
                          final Reservation reservation =
                              dailyReservations[dayIndex]![i];
                          final User specialist =
                              state.specialists.firstWhereOrNull(
                                (User element) =>
                                    element.id == reservation.specialistId,
                              ) ??
                              state.specialists.firstOrNull ??
                              kNullUser;
                          final List<Service> services = reservation.services;
                          final List<ServicesPackage> servicesPackages =
                              reservation.servicesPackage;
                          final User createdBy =
                              state.specialists.firstWhereOrNull(
                                (User element) =>
                                    element.id == reservation.createdBy,
                              ) ??
                              state.specialists.firstOrNull ??
                              kNullUser;

                          return ReservationCard(
                            currency: currency,
                            timeFormat: timeFormat,
                            dateFormat: dateFormat,
                            reservation: reservation,
                            specialist: specialist,
                            services: services,
                            servicesPackages: servicesPackages,
                            isSelected:
                                widget.selectedReservationId == reservation.id,
                            onPress: () {
                              sendReservationCardClickEvent(
                                reservation,
                                specialist,
                              );
                              // Always navigate using the router - URL is the source of truth
                              context.router.navigate(
                                ReservationDetailsRoute(
                                  id: reservation.id ?? '',
                                  reservation: reservation,
                                  specialist: specialist.copyWith(),
                                  createdBy: createdBy.copyWith(),
                                  onReservationUpdated: (Reservation value) =>
                                      context
                                          .read<ReservationManagementCubit>()
                                          .updateReservation(value),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                )
              else
                ResponsiveSliverGridList(
                  minItemWidth: kMinItemWidthRGL,
                  maxItemsPerRow: kMaxItemsPerRowRGL,
                  verticalGridSpacing: kVerticalGridSpacingRGL,
                  sliverChildBuilderDelegateOptions:
                      kSliverChildBuilderDelegateOptionsRGL,
                  verticalGridMargin: kVerticalGridMargin,
                  horizontalGridMargin: kHorizontalGridSpacingRGL,
                  children: state.reservations.data.map((
                    Reservation reservation,
                  ) {
                    final User specialist =
                        state.specialists.firstWhereOrNull(
                          (User element) =>
                              element.id == reservation.specialistId,
                        ) ??
                        state.specialists.firstOrNull ??
                        kNullUser;
                    final User createdBy =
                        state.specialists.firstWhereOrNull(
                          (User element) => element.id == reservation.createdBy,
                        ) ??
                        state.specialists.firstOrNull ??
                        kNullUser;
                    final List<Service> services = reservation.services;
                    final List<ServicesPackage> servicesPackages =
                        reservation.servicesPackage;

                    return ReservationCard(
                      currency: currency,
                      dateFormat: dateFormat,
                      timeFormat: timeFormat,
                      showDate: true,
                      reservation: reservation,
                      specialist: specialist,
                      services: services,
                      servicesPackages: servicesPackages,
                      isSelected:
                          widget.selectedReservationId == reservation.id,
                      onPress: () {
                        sendReservationCardClickEvent(reservation, specialist);
                        // Always navigate using the router - URL is the source of truth
                        context.router.navigate(
                          ReservationDetailsRoute(
                            id: reservation.id ?? '',
                            reservation: reservation,
                            specialist: specialist.copyWith(),
                            createdBy: createdBy.copyWith(),
                            onReservationUpdated: (Reservation value) => context
                                .read<ReservationManagementCubit>()
                                .updateReservation(value),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
            ],
    ];
  }
}
