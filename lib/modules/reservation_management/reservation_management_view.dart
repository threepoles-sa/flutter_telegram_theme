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
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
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
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/modules/reservation_management/calendar_day_detail_view.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/modules/reservation_management/widgets/calendar_loading_overlay.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_calendar_legend.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_calendar_view.dart';
import 'package:salon_template/modules/reservation_management/widgets/reservation_three_days_view.dart';
import 'package:salon_template/modules/reservation_management/widgets/view_mode_tab_bar.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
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
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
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

  void _dismissLegend(UserPreferences userPreferences) {
    // Hide the legend in state. Prefer the cubit registered in GetIt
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
          const FaIcon(
            FontAwesomeIcons.solidCalendarPlus,
            size: 60,
            color: kPrimaryColor,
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
    final bool showBottomButton =
        PermissionHelper.hasPermission(PermissionKey.viewAppointments) &&
        !PermissionHelper.hasPermission(PermissionKey.viewPurchases) &&
        PermissionHelper.hasPermission(PermissionKey.createAppointment);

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
        child: BlocBuilder<ReservationManagementCubit, ReservationManagementState>(
          buildWhen:
              (
                ReservationManagementState previous,
                ReservationManagementState current,
              ) => previous.viewMode != current.viewMode,
          builder: (BuildContext context, ReservationManagementState state) => Scaffold(
            backgroundColor: kTransparent,
            appBar: AppBar(
              title: Text(LocaleKeys.the_reservations.tr()),
              backgroundColor: Colors.transparent,
            ),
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
                        // Sync TabController with viewMode`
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
                              processedText: LocaleKeys.refreshed_successfully
                                  .tr(),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          text ?? '',
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                        ),
                                        if (lastUpdated != null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 5.0,
                                            ),
                                            child: Text(
                                              '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTimeWithLatinDigits(timeFormat: timeFormat, languageCode: languageCode)}',
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(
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
                              processedText: LocaleKeys.refreshed_successfully
                                  .tr(),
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
                                              scrollController:
                                                  scrollController,
                                              user: user,
                                              isFunctionActionAccessible:
                                                  isFunctionActionAccessible,
                                              currency: currency,
                                              eventTag: _eventTags,
                                              eventSender: _eventSender,
                                            ),

                                            // TabBar
                                            ViewModeTabBar(
                                              currentIndex:
                                                  state.viewMode.index,
                                              onTap: (int index) {
                                                final ReservationViewMode mode =
                                                    ReservationViewMode
                                                        .values[index];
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
                                    const HeaderLocator.sliver(
                                      clearExtent: false,
                                    ),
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
                                                ReservationViewMode
                                                    .values[index];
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

                // Action buttons positioned at bottom with smooth transitions
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 16,
                  child: BlocBuilder<ReservationManagementCubit, ReservationManagementState>(
                    buildWhen:
                        (
                          ReservationManagementState previous,
                          ReservationManagementState current,
                        ) =>
                            previous.viewMode != current.viewMode ||
                            previous.isTimelineExpanded !=
                                current.isTimelineExpanded ||
                            previous.calendarRequestStatus !=
                                current.calendarRequestStatus ||
                            previous.showCalendarSuccess !=
                                current.showCalendarSuccess,
                    builder: (BuildContext context, ReservationManagementState state) => AnimatedSwitcher(
                      duration: kAnimationDuration,
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder:
                          (Widget child, Animation<double> animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.2),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          spacing: 12,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            // Loading indicator for calendar views
                            AnimatedSlidingSwitcher(
                              duration: kAnimationDuration,
                              slideDirection: AxisDirection.up,
                              child:
                                  state.viewMode != ReservationViewMode.list &&
                                          state
                                              .calendarRequestStatus
                                              .isLoading ||
                                      state.showCalendarSuccess
                                  ? Container(
                                      key: const ValueKey(
                                        'calendar_loading_indicator_container',
                                      ),
                                      margin: const EdgeInsetsDirectional.only(
                                        end: 16,
                                      ),
                                      alignment: Alignment.center,
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: kWhiteColor,
                                        borderRadius: kDefaultRadius,
                                        border: Border.all(
                                          color: kBlackColor600,
                                        ),
                                      ),
                                      child: state
                                          .calendarRequestStatus
                                          .isLoading
                                      ? LoadingAnimationWidget.discreteCircle(
                                          key: const ValueKey<String>(
                                            'calendar_loading_indicator',
                                          ),
                                          color: kPrimaryColor,
                                          secondRingColor: kBlueColor,
                                          thirdRingColor: kOrangeColor,
                                          size: 30,
                                        )
                                      : state.showCalendarSuccess
                                      ? Lottie.asset(
                                          AppStrings.successV2Lottie,
                                          key: ValueKey<String>(
                                            'calendar_loading_success',
                                          ),
                                          repeat: false,
                                          frameRate: FrameRate.max,
                                          width: 30,
                                          height: 30,
                                        )
                                      : const SizedBox.shrink(
                                          key: ValueKey<String>(
                                            'calendar_loading_indicator_empty',
                                          ),
                                        ),
                                    )
                                  : const SizedBox.shrink(
                                      key: ValueKey(
                                        'calendar_loading_indicator_empty',
                                      ),
                                    ),
                            ),

                            // Expand/Collapse button for 3-days view
                            // Create Reservation button
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                if (!showBottomButton) const Spacer(),

                                if (state.viewMode ==
                                    ReservationViewMode.threeDays) ...<Widget>[
                                  FloatingActionButton(
                                    heroTag: 'list_expand_fab',
                                    key: const ValueKey('list_expand_fab'),
                                    mini: true,
                                    onPressed: () => context
                                        .read<ReservationManagementCubit>()
                                        .toggleTimelineExpanded(),
                                    child: AnimatedRotation(
                                      turns: state.isTimelineExpanded ? 0.5 : 0,
                                      duration: kFastAnimationDuration,
                                      child: Icon(
                                        state.isTimelineExpanded
                                            ? Icons.compress
                                            : Icons.expand,
                                      ),
                                    ),
                                  ),
                                  kGap15,
                                ],

                                if (showBottomButton)
                                  Flexible(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: ElevatedButton(
                                        key: const ValueKey(
                                          'create_reservation_button',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        onPressed:
                                            isFunctionActionAccessible(
                                              action:
                                                  FunctionAction.addReservation,
                                            )
                                            ? () {
                                                appRouter.push(
                                                  NewReservationRoute(
                                                    onReservationCreated:
                                                        (Reservation value) =>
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
                                                );
                                              }
                                            : null,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            const Icon(Icons.add),
                                            const SizedBox(width: 8),
                                            Text(
                                              LocaleKeys.adding_reservation
                                                  .tr(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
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

      case ReservationViewMode.month:
        return PopScope(
          canPop: false,
          onPopInvoked: (bool didPop) {
            if (didPop) {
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
                                state.calendarRequestStatus.isLoading
                                ? <Reservation>[
                                    ...state.reservations.data,
                                    ...CalendarLoadingHelper.generateDummyReservationsForDays(
                                      _getVisibleMonthDays(
                                        state.monthPageIndex,
                                      ),
                                      state.reservations.data,
                                      state.specialists,
                                    ),
                                  ]
                                : state.reservations.data;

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
            if (didPop) {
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
                            state.calendarRequestStatus.isLoading
                            ? <Reservation>[
                                ...state.reservations.data,
                                ...CalendarLoadingHelper.generateDummyReservationsForDays(
                                  _getVisibleThreeDays(
                                    state.threeDaysPageIndex,
                                  ),
                                  state.reservations.data,
                                  state.specialists,
                                ),
                              ]
                            : state.reservations.data;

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
                            onPress: () {
                              sendReservationCardClickEvent(
                                reservation.id ?? '',
                              );
                              return appRouter.push(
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
                      onPress: () {
                        sendReservationCardClickEvent(reservation.id ?? '');

                        return appRouter.push(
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

  /// Get visible days for the current month view
  List<DateTime> _getVisibleMonthDays(int monthPageIndex) {
    final DateTime today = DateTimeUtils.getCurrentTimeInSalonTimezone();
    final int currentYear = today.year;
    final int year = currentYear + (monthPageIndex ~/ 12) - 1;
    final int month = (monthPageIndex % 12) + 1;
    final DateTime monthDate = DateTime(year, month, 1);
    final int daysInMonth = DateTime(
      monthDate.year,
      monthDate.month + 1,
      0,
    ).day;

    return List<DateTime>.generate(
      daysInMonth,
      (int index) => DateTime(monthDate.year, monthDate.month, index + 1),
    );
  }

  /// Get visible days for the current three-days view
  List<DateTime> _getVisibleThreeDays(int threeDaysPageIndex) {
    final DateTime today = DateTimeUtils.getCurrentTimeInSalonTimezone();
    const int centerPageIndex = 365;
    final int daysDiff = threeDaysPageIndex - centerPageIndex;
    final DateTime centerDate = DateTime(
      today.year,
      today.month,
      today.day,
    ).add(Duration(days: daysDiff));

    return <DateTime>[
      centerDate.subtract(const Duration(days: 1)),
      centerDate,
      centerDate.add(const Duration(days: 1)),
    ];
  }
}
