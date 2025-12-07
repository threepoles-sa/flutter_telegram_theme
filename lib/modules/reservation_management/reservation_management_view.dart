import 'package:auto_route/auto_route.dart';
import 'package:blurrycontainer/blurrycontainer.dart';
import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/modules/reservation_management/calendar_day_detail_view.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_calendar_legend.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_calendar_view.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_three_days_view.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_week_view.dart';
import 'package:salon_template/modules/reservation_management/widgets/view_mode_tab_bar.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/gradient_background.dart';
import 'package:salon_template/widgets/reservation_card.dart';
import 'package:salon_template/widgets/reservation_purchase_shimmer_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/on_initialized.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';
import 'package:world_countries/world_countries.dart';

part 'widgets/filter_section.dart';

@RoutePage()
class ReservationManagementView extends StatefulWidget {
  const ReservationManagementView({super.key});

  @override
  State<ReservationManagementView> createState() =>
      _ReservationManagementViewState();
}

class _ReservationManagementViewState extends State<ReservationManagementView>
    with SingleTickerProviderStateMixin {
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
  bool _isTimelineExpanded = false;
  bool _hasAutoRefreshedList = false;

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

    if (GetIt.I.isRegistered<OnInitialized>()) {
      GetIt.I.get<OnInitialized>().call(context: context);

      // Unregister the OnInitialized callback after it is called.
      GetIt.I.unregister<OnInitialized>();
    }
  }

  DateTime? _lastExpandedDay;

  void _showDayDetailDialog(
    BuildContext context,
    ReservationManagementCubit cubit,
    String timeFormat,
    String dateFormat,
    String currency,
  ) {
    final ReservationManagementState state = cubit.state;
    if (state.expandedDay == null || state.expandedDayContext == null) return;
    // If a dialog is already open, don't push another. Day changes will
    // be handled by the cubit and the already-open dialog will rebuild.
    if (_lastExpandedDay != null) return;

    _lastExpandedDay = state.expandedDay;

    context.router
        .pushWidget(
          // Push a dialog that listens to the cubit so changing the selected
          // day only updates the existing view instead of opening a new one.
          BlocProvider<ReservationManagementCubit>.value(
            value: cubit,
            child:
                BlocBuilder<
                  ReservationManagementCubit,
                  ReservationManagementState
                >(
                  builder:
                      (
                        BuildContext context,
                        ReservationManagementState dlgState,
                      ) {
                        if (dlgState.expandedDay == null ||
                            dlgState.expandedDayContext == null) {
                          return const SizedBox.shrink();
                        }
                        return CalendarDayDetailView(
                          selectedDay: dlgState.expandedDay!,
                          contextDates: dlgState.expandedDayContext!,
                          allReservations: dlgState.reservations.data,
                          specialists: dlgState.specialists,
                          allServices: dlgState.allServices,
                          allServicesPackages: dlgState.allServicesPackages,
                          currency: currency,
                          timeFormat: timeFormat,
                          dateFormat: dateFormat,
                          onCollapse: () {
                            Navigator.of(context).pop();
                          },
                          onDayChanged: (DateTime day) => context
                              .read<ReservationManagementCubit>()
                              .navigateToExpandedDay(day),
                          onReservationUpdated: (Reservation value) => context
                              .read<ReservationManagementCubit>()
                              .updateReservation(value),
                        );
                      },
                ),
          ),
          fullscreenDialog: true,
          opaque: false,
          transitionDuration: kAnimationDuration,
          transitionBuilder:
              (
                BuildContext context,
                Animation<double> animation,
                Animation<double> secondaryAnimation,
                Widget child,
              ) => ClipRect(
                child: FadeTransition(
                  opacity: CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOut,
                  ),
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0.0, 0.05),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.fastOutSlowIn,
                          ),
                        ),
                    child: child,
                  ),
                ),
              ),
        )
        .then((_) {
          Future.delayed(kAnimationDuration, () {
            // Delay resetting
            _lastExpandedDay = null;
            // Ensure state is collapsed when dialog is dismissed
            if (context.mounted &&
                context.read<ReservationManagementCubit>().state.expandedDay !=
                    null) {
              context.read<ReservationManagementCubit>().collapseDayDetail();
            }
          });
        });
  }

  void sendReservationCardClickEvent(String reservationId) =>
      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.itemClicked,
          properties: <String, dynamic>{
            'item_name': 'reservation_card',
            'reservation_id': reservationId,
            'salon_id': salon.id,
          },
        ),
      );

  /// Get the start of the week (Monday) for a given date
  DateTime _getWeekStart(DateTime date) {
    final int weekday = date.weekday;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: weekday - 1));
  }

  @override
  void dispose() {
    easyRefreshController.dispose();
    scrollController.dispose();
    selectedYear.dispose();
    // _tabController removed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.appRouter;

    return MultiBlocProvider(
      providers: <BlocProvider>[
        BlocProvider<ReservationManagementCubit>(
          create: (BuildContext context) {
            final ReservationManagementCubit cubit = ReservationManagementCubit(
              ReservationRepository(
                apiBaseHelper: apiBaseHelper,
                salonId: salon.id,
                userId: user.id ?? '0',
              ),
              ServicesRepository(
                apiBaseHelper: apiBaseHelper,
                salonId: salon.id,
                userId: user.id ?? '0',
              ),
              UserRepository(
                apiBaseHelper: apiBaseHelper,
                salonId: salon.id,
                userId: user.id ?? '0',
              ),
              PosRepository(apiBaseHelper: apiBaseHelper),
              appServices,
              currentUser: user,
            );

            // Register the cubit with GetIt.
            // It is necessary to register the cubit with GetIt to be able to access it from navigation bar when adding a new reservation.
            if (!GetIt.I.isRegistered<ReservationManagementCubit>()) {
              GetIt.I.registerSingleton(cubit);
              GetIt.I.allReady();
            }
            cubit.init();

            return cubit;
          },
        ),
        BlocProvider<UserSettingsCubit>.value(
          value: GetIt.I<UserSettingsCubit>(),
        ),
      ],
      child: GradientBackground(
        color: kPrimaryColor.withAlpha(100),
        child: Scaffold(
          backgroundColor: kTransparent,
          appBar: AppBar(
            title: Text(LocaleKeys.the_reservations.tr()),
            backgroundColor: Colors.transparent,
          ),
          floatingActionButton:
              BlocBuilder<
                ReservationManagementCubit,
                ReservationManagementState
              >(
                buildWhen:
                    (
                      ReservationManagementState previous,
                      ReservationManagementState current,
                    ) => previous.viewMode != current.viewMode,
                builder:
                    (
                      BuildContext context,
                      ReservationManagementState state,
                    ) => AnimatedSwitcher(
                      duration: kAnimationDuration,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder:
                          (Widget child, Animation<double> anim) {
                            final Animation<Offset> offset = Tween<Offset>(
                              begin: const Offset(0, 0.2),
                              end: Offset.zero,
                            ).animate(anim);

                            return SlideTransition(
                              position: offset,
                              child: FadeTransition(
                                opacity: anim,
                                child: child,
                              ),
                            );
                          },
                      child:
                          (state.viewMode == ReservationViewMode.week ||
                              state.viewMode == ReservationViewMode.threeDays)
                          ? FloatingActionButton(
                              key: const ValueKey('fab_visible'),
                              mini: true,
                              onPressed: () {
                                setState(() {
                                  _isTimelineExpanded = !_isTimelineExpanded;
                                });
                              },
                              backgroundColor: kPrimaryColor,
                              child: AnimatedRotation(
                                turns: _isTimelineExpanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 400),
                                child: Icon(
                                  _isTimelineExpanded
                                      ? Icons.compress
                                      : Icons.expand,
                                  color: kWhiteColor,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(key: ValueKey('fab_hidden')),
                    ),
              ),
          body: BlocSelector<UserSettingsCubit, UserSettingsState, Tuple2<UserPreferences, Currency?>>(
            selector: (UserSettingsState state) =>
                Tuple2<UserPreferences, Currency?>(
                  state.userPreferences,
                  state.salonSettings?.currency,
                ),
            builder: (BuildContext context, Tuple2<UserPreferences, Currency?> settings) {
              final UserPreferences userPreferences = settings.value1;
              final String timeFormat = userPreferences.timeFormat;
              final String dateFormat = userPreferences.dateFormat;
              final String currency =
                  settings.value2?.code ?? settings.value2?.code ?? '';

              return BlocBuilder<
                ReservationManagementCubit,
                ReservationManagementState
              >(
                builder: (BuildContext context, ReservationManagementState state) {
                  // Sync TabController with viewMode
                  // TabController removed; UI driven directly from cubit viewMode

                  // Auto-refresh the list once the first time the list view appears.
                  // We use the controller to trigger refresh manually and disable
                  // the built-in `refreshOnStart` so switching views doesn't
                  // re-trigger refresh repeatedly.
                  if (state.viewMode == ReservationViewMode.list &&
                      !_hasAutoRefreshedList) {
                    _hasAutoRefreshedList = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        try {
                          easyRefreshController.callRefresh();
                        } catch (_) {
                          // ignore any errors if controller isn't ready
                        }
                      }
                    });
                  }

                  // Wrap with EasyRefresh only for list view
                  if (state.viewMode == ReservationViewMode.list) {
                    return EasyRefresh.builder(
                      key: const ValueKey('list_view_refresh'),
                      controller: easyRefreshController,
                      refreshOnStart: false,
                      resetAfterRefresh: true,
                      callRefreshOverOffset: 50,
                      scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                          const BouncingScrollBehavior(),
                      onRefresh: () async {
                        final bool isSuccess = await context
                            .read<ReservationManagementCubit>()
                            .updateReservationGroup(
                              userPreferences: userPreferences,
                              reloadAllData: true,
                            );
                        return isSuccess
                            ? IndicatorResult.success
                            : IndicatorResult.fail;
                      },
                      onLoad: () async {
                        final bool isSuccess = await context
                            .read<ReservationManagementCubit>()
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    text ?? '',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                  if (lastUpdated != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 5.0,
                                      ),
                                      child: Text(
                                        '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTime(timeFormat: timeFormat)}',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: kGrayColor500,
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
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
                                expandedHeight: 140,
                                automaticallyImplyLeading: false,
                                toolbarHeight: 0,
                                pinned: true,
                                floating: true,
                                snap: true,
                                stretchTriggerOffset: 100,
                                backgroundColor: kWhiteColor,
                                elevation: 0,
                                stretch: false,
                                flexibleSpace: FlexibleSpaceBar(
                                  background: Column(
                                    children: <Widget>[
                                      // FilterSection
                                      FilterSection(
                                        state: state,
                                        easyRefreshController:
                                            easyRefreshController,
                                        scrollController: scrollController,
                                        user: user,
                                        isFunctionActionAccessible:
                                            isFunctionActionAccessible,
                                        currency: currency,
                                        eventTag: _eventTags,
                                        eventSender: _eventSender,
                                      ),

                                      // TabBar
                                      ViewModeTabBar(
                                        currentIndex: state.viewMode.index,
                                        onTap: (int index) {
                                          final ReservationViewMode mode =
                                              ReservationViewMode.values[index];
                                          context
                                              .read<
                                                ReservationManagementCubit
                                              >()
                                              .setViewMode(mode);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const HeaderLocator.sliver(clearExtent: false),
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
                              ),
                              const FooterLocator.sliver(clearExtent: false),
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
                            expandedHeight: 140,
                            automaticallyImplyLeading: false,
                            toolbarHeight: 0,
                            pinned: true,
                            floating: false,
                            snap: false,
                            stretchTriggerOffset: 100,
                            backgroundColor: kWhiteColor,
                            elevation: 0,
                            stretch: false,
                            forceElevated: innerBoxIsScrolled,
                            flexibleSpace: FlexibleSpaceBar(
                              background: Column(
                                children: <Widget>[
                                  // FilterSection as Sliver
                                  FilterSection(
                                    state: state,
                                    easyRefreshController:
                                        easyRefreshController,
                                    scrollController: scrollController,
                                    user: user,
                                    isFunctionActionAccessible:
                                        isFunctionActionAccessible,
                                    currency: currency,
                                    eventTag: _eventTags,
                                    eventSender: _eventSender,
                                  ),

                                  // TabBar
                                  ViewModeTabBar(
                                    currentIndex: state.viewMode.index,
                                    onTap: (int index) {
                                      final ReservationViewMode mode =
                                          ReservationViewMode.values[index];
                                      context
                                          .read<ReservationManagementCubit>()
                                          .setViewMode(mode);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                    body: _buildViewContent(
                      context,
                      context.read<ReservationManagementCubit>(),
                      userPreferences,
                      timeFormat,
                      dateFormat,
                      currency,
                      appRouter,
                      textTheme,
                      size,
                      languageCode,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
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
  ) {
    final ReservationManagementState state = cubit.state;
    // Show dialog when day is expanded
    if (state.expandedDay != null && state.expandedDayContext != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          _showDayDetailDialog(
            context,
            cubit,
            timeFormat,
            dateFormat,
            currency,
          );
        }
      });
    }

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
  ) {
    // Common onDayTap handler for all calendar views
    void onDayTap(DateTime date, List<Reservation> dayReservations) {
      // Generate context dates based on current view mode
      final List<DateTime> contextDates;
      switch (state.viewMode) {
        case ReservationViewMode.week:
          // Week view: provide the current week
          final int weeksDiff = state.weekPageIndex - 52;
          final DateTime weekStart = _getWeekStart(
            DateTime.now(),
          ).add(Duration(days: weeksDiff * 7));
          contextDates = List.generate(
            7,
            (int index) => weekStart.add(Duration(days: index)),
          );
          break;
        case ReservationViewMode.threeDays:
          // 3-day view: provide the current 3-day block.
          // Pages represent 3-day blocks; adjust offset accordingly.
          final int pageOffset = state.threeDaysPageIndex - 365;
          final int daysDiff = pageOffset * 3;
          final DateTime startDate = DateTime(
            DateTime.now().year,
            DateTime.now().month,
            DateTime.now().day,
          ).add(Duration(days: daysDiff));
          contextDates = List.generate(
            3,
            (int index) => startDate.add(Duration(days: index)),
          );
          break;
        case ReservationViewMode.month:
          // Month view: provide all days in the month.
          // `state.monthPageIndex` is an index into a generated months list
          // that contains previous year, current year, and next year months
          // (indices 0..35). Map that index back to year/month.
          final int monthIndex = state.monthPageIndex;
          final int currentYear = DateTime.now().year;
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

      case ReservationViewMode.month:
        return GestureDetector(
          key: const ValueKey('month_view_gesture_detector'),
          onScaleStart: (ScaleStartDetails details) {
            _previousScale = 1.0;
          },
          onScaleUpdate: (ScaleUpdateDetails details) {
            // Zoom in to week view (pinch out)
            if (details.scale > _previousScale && details.scale > 1.3) {
              _previousScale = 1.0;
              context.read<ReservationManagementCubit>().setViewMode(
                ReservationViewMode.week,
              );
            }
          },
          onScaleEnd: (ScaleEndDetails details) {
            _previousScale = 1.0;
          },
          child: Column(
            key: const ValueKey('month_view'),
            children: <Widget>[
              if (state.isLegendVisible)
                ReservationCalendarLegend(
                  onDismiss: () {
                    context.read<ReservationManagementCubit>().setLegendVisible(
                      false,
                    );
                  },
                ),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification notification) => true,
                  child: ReservationCalendarView(
                    reservations: state.reservations.data,
                    specialists: state.specialists,
                    initialPage: state.monthPageIndex,
                    onPageChanged: (int index) => context
                        .read<ReservationManagementCubit>()
                        .setMonthPageIndex(index),
                    onDayTap: onDayTap,
                  ),
                ),
              ),
            ],
          ),
        );

      case ReservationViewMode.week:
        return GestureDetector(
          key: const ValueKey('week_view_gesture_detector'),
          onScaleStart: (ScaleStartDetails details) {
            _previousScale = 1.0;
          },
          onScaleUpdate: (ScaleUpdateDetails details) {
            // Zoom out to month view (pinch in)
            if (details.scale < _previousScale && details.scale < 0.7) {
              _previousScale = 1.0;
              context.read<ReservationManagementCubit>().setViewMode(
                ReservationViewMode.month,
              );
            }
          },
          onScaleEnd: (ScaleEndDetails details) {
            _previousScale = 1.0;
          },
          child: Column(
            key: const ValueKey('week_view'),
            children: <Widget>[
              if (state.isLegendVisible)
                ReservationCalendarLegend(
                  onDismiss: () {
                    context.read<ReservationManagementCubit>().setLegendVisible(
                      false,
                    );
                  },
                ),
              Expanded(
                child: ReservationWeekView(
                  reservations: state.reservations.data,
                  specialists: state.specialists,
                  initialPage: state.weekPageIndex,
                  onPageChanged: (int index) => context
                      .read<ReservationManagementCubit>()
                      .setWeekPageIndex(index),
                  onDayTap: onDayTap,
                  isExpanded: _isTimelineExpanded,
                  onExpandChanged: (bool isExpanded) {
                    setState(() {
                      _isTimelineExpanded = isExpanded;
                    });
                  },
                ),
              ),
            ],
          ),
        );

      case ReservationViewMode.threeDays:
        return Column(
          key: const ValueKey('three_days_view'),
          children: <Widget>[
            if (state.isLegendVisible)
              ReservationCalendarLegend(
                onDismiss: () {
                  context.read<ReservationManagementCubit>().setLegendVisible(
                    false,
                  );
                },
              ),
            Expanded(
              child: ReservationThreeDaysView(
                reservations: state.reservations.data,
                specialists: state.specialists,
                initialPage: state.threeDaysPageIndex,
                onPageChanged: (int index) => context
                    .read<ReservationManagementCubit>()
                    .setThreeDaysPageIndex(index),
                onDayTap: onDayTap,
                isExpanded: _isTimelineExpanded,
                onExpandChanged: (bool isExpanded) {
                  setState(() {
                    _isTimelineExpanded = isExpanded;
                  });
                },
              ),
            ),
          ],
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
  ) {
    final Map<String, List<Reservation>> dailyReservations =
        state.dailyReservations;

    return <Widget>[
      ...dailyReservations.isEmpty
          ? <Widget>[
              state.requestStatus.isLoading
                  ? ResponsiveSliverGridList(
                      minItemWidth: kMinItemWidthRGL,
                      maxItemsPerRow: kMaxItemsPerRowRGL,
                      verticalGridMargin: kVerticalGridMargin,
                      verticalGridSpacing: kVerticalGridSpacingRGL + 10,
                      sliverChildBuilderDelegateOptions:
                          kSliverChildBuilderDelegateOptionsRGL,
                      horizontalGridMargin: kHorizontalGridSpacingRGL,
                      children: List<Widget>.generate(
                        10,
                        (int i) => const ReservationPurchaseShimmerCard(),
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
                              child: Image.asset(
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
                                LocaleKeys.the_reservations.tr(),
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
                                  color: kGrayColor500,
                                ),
                              ),
                            ),

                            // Button to move to [NewReservationView]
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
                                          onReservationCreated: (Reservation value) =>
                                              context
                                                  .read<
                                                    ReservationManagementCubit
                                                  >()
                                                  .isClosed
                                              ? null
                                              : context
                                                    .read<
                                                      ReservationManagementCubit
                                                    >()
                                                    .updateReservationGroup(),
                                        ),
                                      )
                                    : null,
                                child: Text(
                                  LocaleKeys.adding_reservation.tr(),
                                  style: textTheme.titleLarge?.copyWith(
                                    color: kWhiteColor,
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
                              color: kWhiteColor.withOpacity(0.60),

                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  // Date
                                  Text(
                                    firstReservation.startTime
                                        .formatDateWithRelativeInfo(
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
                            onPress: () {
                              sendReservationCardClickEvent(
                                reservation.id ?? '',
                              );
                              return appRouter.push(
                                ReservationDetailsRoute(
                                  id: reservation.id ?? '',
                                  reservation: reservation,
                                  specialist: specialist,
                                  createdBy: createdBy,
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
                      onPress: () {
                        sendReservationCardClickEvent(reservation.id ?? '');

                        return appRouter.push(
                          ReservationDetailsRoute(
                            id: reservation.id ?? '',
                            reservation: reservation,
                            specialist: specialist,
                            createdBy: createdBy,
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
