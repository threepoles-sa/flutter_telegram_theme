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
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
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

class _ReservationManagementViewState extends State<ReservationManagementView> {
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

    if (GetIt.I.isRegistered<OnInitialized>()) {
      GetIt.I.get<OnInitialized>().call(context: context);

      // Unregister the OnInitialized callback after it is called.
      GetIt.I.unregister<OnInitialized>();
    }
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

  @override
  void dispose() {
    easyRefreshController.dispose();
    scrollController.dispose();
    selectedYear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.appRouter;

    return GradientBackground(
      color: kPrimaryColor.withAlpha(100),
      child: Scaffold(
        backgroundColor: kTransparent,
        appBar: AppBar(
          title: Text(LocaleKeys.the_reservations.tr()),
          backgroundColor: Colors.transparent,
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider>[
            BlocProvider<ReservationManagementCubit>(
              create: (BuildContext context) {
                final ReservationManagementCubit cubit =
                    ReservationManagementCubit(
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
          child: BlocSelector<UserSettingsCubit, UserSettingsState, Tuple2<UserPreferences, Currency?>>(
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

              return Column(
                children: <Widget>[
                  // Filter
                  BlocBuilder<
                    ReservationManagementCubit,
                    ReservationManagementState
                  >(
                    builder:
                        (
                          BuildContext context,
                          ReservationManagementState state,
                        ) => FilterSection(
                          state: state,
                          easyRefreshController: easyRefreshController,
                          scrollController: scrollController,
                          user: user,
                          isFunctionActionAccessible:
                              isFunctionActionAccessible,
                          currency: currency,
                          eventTag: _eventTags,
                          eventSender: _eventSender,
                        ),
                  ),

                  // Content
                  Expanded(
                    child: BlocBuilder<ReservationManagementCubit, ReservationManagementState>(
                      buildWhen:
                          (
                            ReservationManagementState previous,
                            ReservationManagementState current,
                          ) =>
                              previous.filterData != current.filterData ||
                              previous.reservations != current.reservations ||
                              previous.dailyReservations !=
                                  current.dailyReservations ||
                              previous.requestStatus != current.requestStatus,
                      builder: (BuildContext context, ReservationManagementState state) {
                        final Map<String, List<Reservation>> dailyReservations =
                            state.dailyReservations;

                        return EasyRefresh.builder(
                          controller: easyRefreshController,
                          refreshOnStart: true,
                          scrollController: scrollController,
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

                            if (isSuccess) {
                              return IndicatorResult.success;
                            } else {
                              return IndicatorResult.fail;
                            }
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
                          childBuilder: (BuildContext context, ScrollPhysics physics) => CustomScrollView(
                            physics: physics,
                            controller: scrollController,
                            slivers: <Widget>[
                              const HeaderLocator.sliver(clearExtent: false),
                              ...dailyReservations.isEmpty
                                  ? <Widget>[
                                      state.requestStatus.isLoading
                                          ? ResponsiveSliverGridList(
                                              minItemWidth: kMinItemWidthRGL,
                                              maxItemsPerRow:
                                                  kMaxItemsPerRowRGL,
                                              verticalGridMargin:
                                                  kVerticalGridMargin,
                                              verticalGridSpacing:
                                                  kVerticalGridSpacingRGL + 10,
                                              sliverChildBuilderDelegateOptions:
                                                  kSliverChildBuilderDelegateOptionsRGL,
                                              horizontalGridMargin:
                                                  kHorizontalGridSpacingRGL,
                                              children: List<Widget>.generate(
                                                10,
                                                (int i) =>
                                                    const ReservationPurchaseShimmerCard(),
                                              ),
                                            )
                                          : SliverPadding(
                                              padding: EdgeInsets.fromLTRB(
                                                40,
                                                size.height * .2,
                                                40,
                                                0,
                                              ),
                                              sliver: SliverToBoxAdapter(
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: <Widget>[
                                                    // Image
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            10.0,
                                                          ),
                                                      child: Image.asset(
                                                        AppStrings
                                                            .calenderImage,
                                                        width: 130,
                                                      ),
                                                    ),

                                                    // Title
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 6.0,
                                                          ),
                                                      child: Text(
                                                        LocaleKeys
                                                            .the_reservations
                                                            .tr(),
                                                        style: textTheme
                                                            .headlineLarge
                                                            ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                            ),
                                                      ),
                                                    ),

                                                    // Subtitle
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 4.0,
                                                          ),
                                                      child: Text(
                                                        LocaleKeys
                                                            .no_reservations_added_yet
                                                            .tr(),
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: textTheme
                                                            .bodyLarge
                                                            ?.copyWith(
                                                              color:
                                                                  kGrayColor500,
                                                            ),
                                                      ),
                                                    ),

                                                    // Button to move to [NewReservationView]
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 20.0,
                                                          ),
                                                      child: ElevatedButton(
                                                        onPressed: () async =>
                                                            isFunctionActionAccessible(
                                                              action: FunctionAction
                                                                  .addReservation,
                                                            )
                                                            ? appRouter.push(
                                                                NewReservationRoute(
                                                                  onReservationCreated:
                                                                      (
                                                                        Reservation
                                                                        value,
                                                                      ) =>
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
                                                          LocaleKeys
                                                              .adding_reservation
                                                              .tr(),
                                                          style: textTheme
                                                              .titleLarge
                                                              ?.copyWith(
                                                                color:
                                                                    kWhiteColor,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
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
                                      if (state
                                              .filterData
                                              .sortBy
                                              ?.ableToDateGroup ??
                                          true)
                                        ...dailyReservations.keys.map(
                                          (
                                            String dayIndex,
                                          ) => SliverStickyHeader.builder(
                                            builder:
                                                (
                                                  BuildContext context,
                                                  SliverStickyHeaderState state,
                                                ) {
                                                  final Reservation
                                                  firstReservation =
                                                      dailyReservations[dayIndex]!
                                                          .first;
                                                  return Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                        ),
                                                    child: BlurryContainer(
                                                      blur: 5,
                                                      elevation: 0,
                                                      width: double.infinity,
                                                      padding:
                                                          const EdgeInsets.all(
                                                            14,
                                                          ),
                                                      borderRadius:
                                                          const BorderRadius.all(
                                                            Radius.circular(
                                                              kRadius,
                                                            ),
                                                          ),
                                                      color: kWhiteColor
                                                          .withOpacity(0.60),

                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: <Widget>[
                                                          // Date
                                                          Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: <Widget>[
                                                              // Day name
                                                              Text(
                                                                firstReservation
                                                                    .startTime
                                                                    .getDayName(
                                                                      languageCode,
                                                                    ),
                                                                style: textTheme
                                                                    .titleMedium
                                                                    ?.copyWith(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                    ),
                                                              ),

                                                              // Date
                                                              RichText(
                                                                text: TextSpan(
                                                                  style: textTheme
                                                                      .bodyLarge
                                                                      ?.copyWith(
                                                                        color:
                                                                            kGrayColor500,
                                                                      ),
                                                                  children: <InlineSpan>[
                                                                    // Hijri date
                                                                    TextSpan(
                                                                      text: DateTimeUtils.toLatinDigits(
                                                                        '${firstReservation.startTime.getHijriDate(dateFormat: dateFormat, languageCode: languageCode)} ${LocaleKeys.hijri.tr()}',
                                                                      ),
                                                                    ),

                                                                    const TextSpan(
                                                                      text:
                                                                          ' - ',
                                                                    ),

                                                                    // Gregorian date
                                                                    WidgetSpan(
                                                                      child: Text(
                                                                        DateTimeUtils.toLatinDigits(
                                                                          firstReservation.startTime.formatDate(
                                                                            dateFormat:
                                                                                dateFormat,
                                                                          ),
                                                                        ),
                                                                        style: textTheme
                                                                            .bodyLarge
                                                                            ?.copyWith(
                                                                              color: kGrayColor500,
                                                                            ),
                                                                        textDirection:
                                                                            TextDirection.ltr,
                                                                      ),
                                                                    ),
                                                                    TextSpan(
                                                                      text:
                                                                          ' ${LocaleKeys.gregorian.tr()}',
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),

                                                          // Numbers of reservations in this day
                                                          Text(
                                                            '(${dailyReservations[dayIndex]!.length})',
                                                            style: textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                            sliver: ResponsiveSliverGridList(
                                              minItemWidth: kMinItemWidthRGL,
                                              maxItemsPerRow:
                                                  kMaxItemsPerRowRGL,
                                              verticalGridSpacing:
                                                  kVerticalGridSpacingRGL,
                                              sliverChildBuilderDelegateOptions:
                                                  kSliverChildBuilderDelegateOptionsRGL,
                                              verticalGridMargin:
                                                  kVerticalGridMargin,
                                              horizontalGridMargin:
                                                  kHorizontalGridSpacingRGL,
                                              children: List<Widget>.generate(
                                                dailyReservations[dayIndex]!
                                                    .length,
                                                (int i) {
                                                  final Reservation
                                                  reservation =
                                                      dailyReservations[dayIndex]![i];
                                                  final User specialist =
                                                      state.specialists
                                                          .firstWhereOrNull(
                                                            (User element) =>
                                                                element.id ==
                                                                reservation
                                                                    .specialistId,
                                                          ) ??
                                                      state
                                                          .specialists
                                                          .firstOrNull ??
                                                      kNullUser;
                                                  final List<Service> services =
                                                      reservation.services;
                                                  final List<ServicesPackage>
                                                  servicesPackages = reservation
                                                      .servicesPackage;
                                                  final User createdBy =
                                                      state.specialists
                                                          .firstWhereOrNull(
                                                            (User element) =>
                                                                element.id ==
                                                                reservation
                                                                    .createdBy,
                                                          ) ??
                                                      state
                                                          .specialists
                                                          .firstOrNull ??
                                                      kNullUser;

                                                  return ReservationCard(
                                                    currency: currency,
                                                    timeFormat: timeFormat,
                                                    dateFormat: dateFormat,
                                                    reservation: reservation,
                                                    specialist: specialist,
                                                    services: services,
                                                    servicesPackages:
                                                        servicesPackages,
                                                    onPress: () {
                                                      sendReservationCardClickEvent(
                                                        reservation.id ?? '',
                                                      );
                                                      return appRouter.push(
                                                        ReservationDetailsRoute(
                                                          id:
                                                              reservation.id ??
                                                              '',
                                                          reservation:
                                                              reservation,
                                                          specialist:
                                                              specialist,
                                                          createdBy: createdBy,
                                                          onReservationUpdated:
                                                              (
                                                                Reservation
                                                                value,
                                                              ) => context
                                                                  .read<
                                                                    ReservationManagementCubit
                                                                  >()
                                                                  .updateReservation(
                                                                    value,
                                                                  ),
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
                                          verticalGridSpacing:
                                              kVerticalGridSpacingRGL,
                                          sliverChildBuilderDelegateOptions:
                                              kSliverChildBuilderDelegateOptionsRGL,
                                          verticalGridMargin:
                                              kVerticalGridMargin,
                                          horizontalGridMargin:
                                              kHorizontalGridSpacingRGL,
                                          children: state.reservations.data.map((
                                            Reservation reservation,
                                          ) {
                                            final User specialist =
                                                state.specialists
                                                    .firstWhereOrNull(
                                                      (User element) =>
                                                          element.id ==
                                                          reservation
                                                              .specialistId,
                                                    ) ??
                                                state.specialists.firstOrNull ??
                                                kNullUser;
                                            final User createdBy =
                                                state.specialists
                                                    .firstWhereOrNull(
                                                      (User element) =>
                                                          element.id ==
                                                          reservation.createdBy,
                                                    ) ??
                                                state.specialists.firstOrNull ??
                                                kNullUser;
                                            final List<Service> services =
                                                reservation.services;
                                            final List<ServicesPackage>
                                            servicesPackages =
                                                reservation.servicesPackage;

                                            return ReservationCard(
                                              currency: currency,
                                              dateFormat: dateFormat,
                                              timeFormat: timeFormat,
                                              showDate: true,
                                              reservation: reservation,
                                              specialist: specialist,
                                              services: services,
                                              servicesPackages:
                                                  servicesPackages,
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
                                                    onReservationUpdated:
                                                        (
                                                          Reservation value,
                                                        ) => context
                                                            .read<
                                                              ReservationManagementCubit
                                                            >()
                                                            .updateReservation(
                                                              value,
                                                            ),
                                                  ),
                                                );
                                              },
                                            );
                                          }).toList(),
                                        ),
                                    ],
                              if (dailyReservations.isNotEmpty)
                                const FooterLocator.sliver(clearExtent: false),
                            ],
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
}
