import 'package:auto_route/auto_route.dart';
import 'package:blurrycontainer/blurrycontainer.dart';
import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:flutter_svg/svg.dart';
// gap not required after replacing with AnimatedSize/SizedBox
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/cubit/purchases_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/widgets/purchases_filter_button.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/purchase_card.dart';
import 'package:salon_template/widgets/reservation_purchase_shimmer_card.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/purchase_data_filter.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class PurchasesManagementView extends StatefulWidget {
  /// The ID of the currently selected purchase (for desktop highlighting).
  final String? selectedPurchaseId;

  const PurchasesManagementView({this.selectedPurchaseId, super.key});

  @override
  State<PurchasesManagementView> createState() =>
      _PurchasesManagementViewState();
}

class _PurchasesManagementViewState extends State<PurchasesManagementView> {
  final AppServices appServices = GetIt.I<AppServices>();
  final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  late Salon salon;
  late User user;

  final ScrollController scrollController = ScrollController();
  final EasyRefreshController easyRefreshController = EasyRefreshController();

  // --- Analytics event helpers ---
  void sendPurchaseCardClickEvent(String purchaseId) => _eventSender?.addEvent(
    AnalyticsEvent(
      _eventTags.itemClicked,
      properties: <String, dynamic>{
        'item_name': 'purchase_card',
        'purchase_id': purchaseId,
        'salon_id': salon.id,
      },
    ),
  );

  void sendAddPurchaseButtonClickEvent() => _eventSender?.addEvent(
    AnalyticsEvent(
      _eventTags.itemClicked,
      properties: <String, dynamic>{
        'item_name': 'add_purchase_button',
        'salon_id': salon.id,
      },
    ),
  );

  @override
  void initState() {
    super.initState();
    salon = appServices.salon!;
    user = appServices.user!;
  }

  @override
  void dispose() {
    easyRefreshController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  bool isFunctionActionAccessible({
    FunctionAction action = FunctionAction.other,
  }) => appServices.isFunctionAccessible(
    action: action,
    showSheet: true,
    context: context,
  );

  int _activeFiltersCount(PurchaseDataFilter filterData) {
    int count = 0;
    if (filterData.sortBy != null && filterData.sortBy != SortBy.newest) {
      count += 1;
    }
    if (filterData.startDate != null || filterData.endDate != null) {
      count += 1;
    }
    count += filterData.categories.length;
    count += filterData.paymentMethods.length;
    count += filterData.specialistsIds.length;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.router;

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: <Color>[
            kPrimaryColor.withAlpha(100),
            // kOrangeColor.withAlpha(1),
            // Colors.yellow.shade100.withOpacity(0.4),
            kWhiteColor,
          ],
          stops: const <double>[0.0, 0.3],
          center: const Alignment(0, -1),
          radius: 1.2,
        ),
      ),
      child: BlocProvider<UserSettingsCubit>.value(
        value: GetIt.I<UserSettingsCubit>(),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: BlocSelector<UserSettingsCubit, UserSettingsState, Tuple3<String, String, Currency?>>(
            selector: (UserSettingsState state) =>
                Tuple3<String, String, Currency?>(
                  state.userPreferences.timeFormat,
                  state.userPreferences.dateFormat,
                  state.salonSettings?.currency,
                ),
            builder: (BuildContext context, Tuple3<String, String, Currency?> settings) {
              final String timeFormat = settings.value1;
              final String dateFormat = settings.value2;
              final String currency = settings.value3?.code ?? '';

              return Column(
                children: <Widget>[
                  // List of purchases
                  Expanded(
                    child: BlocBuilder<PurchasesManagementCubit, PurchasesManagementState>(
                      buildWhen:
                          (
                            PurchasesManagementState previous,
                            PurchasesManagementState current,
                          ) =>
                              previous.requestStatus != current.requestStatus ||
                              previous.specialists != current.specialists ||
                              previous.filterData != current.filterData ||
                              previous.purchases != current.purchases ||
                              previous.dailyPurchases != current.dailyPurchases,
                      builder: (BuildContext context, PurchasesManagementState state) {
                        final Map<String, List<Purchase>> dailyPurchases =
                            state.dailyPurchases;
                        return EasyRefresh.builder(
                          controller: easyRefreshController,
                          refreshOnStart: state.purchases.data.isEmpty,
                          scrollController: scrollController,
                          resetAfterRefresh: true,
                          callRefreshOverOffset: 100,
                          scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                              const BouncingScrollBehavior(),
                          onRefresh: () async => context
                              .read<PurchasesManagementCubit>()
                              .updatePurchases(reloadAllData: true)
                              .then(
                                (Either<String, void> value) => value.fold((
                                  String message,
                                ) {
                                  context.showErrorSnackBar(message: message);
                                  return IndicatorResult.fail;
                                }, (r) => IndicatorResult.success),
                              ),
                          onLoad: () async {
                            final bool isSuccess = await context
                                .read<PurchasesManagementCubit>()
                                .loadMorePurchases();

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
                              SliverAppBar(
                                expandedHeight: 1,
                                stretchTriggerOffset: 1,
                                toolbarHeight: 30,
                                automaticallyImplyLeading: false,
                                pinned: false,
                                floating: true,
                                snap: true,
                                backgroundColor: kWhiteColor,
                                elevation: 0,
                                stretch: false,
                                flexibleSpace: FlexibleSpaceBar(
                                  background: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        BlocBuilder<
                                          PurchasesManagementCubit,
                                          PurchasesManagementState
                                        >(
                                          builder:
                                              (
                                                BuildContext context,
                                                PurchasesManagementState state,
                                              ) => PurchasesFilterButton(
                                                activeCount:
                                                    _activeFiltersCount(
                                                      state.filterData,
                                                    ),
                                                onTap: () =>
                                                    PurchasesFiltersSheet.show(
                                                      context: context,
                                                      state: state,
                                                      easyRefreshController:
                                                          easyRefreshController,
                                                      scrollController:
                                                          scrollController,
                                                      user: user,
                                                    ),
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const HeaderLocator.sliver(clearExtent: false),

                              ...dailyPurchases.isEmpty
                                  ? <Widget>[
                                      state.requestStatus.isLoading &&
                                              state.purchases.data.isEmpty
                                          ? ResponsiveSliverGridList(
                                              minItemWidth: kMinItemWidthRGL,
                                              maxItemsPerRow:
                                                  kMaxItemsPerRowRGL,
                                              verticalGridSpacing:
                                                  kVerticalGridSpacingRGL + 10,
                                              sliverChildBuilderDelegateOptions:
                                                  kSliverChildBuilderDelegateOptionsRGL,
                                              verticalGridMargin:
                                                  kVerticalGridMargin,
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
                                                      child: SvgPicture.asset(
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
                                                        LocaleKeys.purchases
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
                                                            .there_no_purchases_currently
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
                                                  ],
                                                ),
                                              ),
                                            ),
                                    ]
                                  : (state.filterData.sortBy?.ableToDateGroup ??
                                        true)
                                  ? dailyPurchases.keys.map(
                                      (
                                        String dayIndex,
                                      ) => SliverStickyHeader.builder(
                                        builder:
                                            (
                                              BuildContext context,
                                              SliverStickyHeaderState state,
                                            ) {
                                              final Purchase firstPurchase =
                                                  dailyPurchases[dayIndex]!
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
                                                  padding: const EdgeInsets.all(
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
                                                      Text(
                                                        firstPurchase.boughtAt
                                                            .formatDateWithRelativeInfo(
                                                              dateFormat:
                                                                  dateFormat,
                                                              languageCode:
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
                                                      const Spacer(),

                                                      // Numbers of purchases in this day (animated)
                                                      Text(
                                                        '(${dailyPurchases[dayIndex]!.length})',
                                                        key: ValueKey<int>(
                                                          dailyPurchases[dayIndex]!
                                                              .length,
                                                        ),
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
                                          maxItemsPerRow: kMaxItemsPerRowRGL,
                                          verticalGridSpacing:
                                              kVerticalGridSpacingRGL,
                                          sliverChildBuilderDelegateOptions:
                                              kSliverChildBuilderDelegateOptionsRGL,
                                          verticalGridMargin:
                                              kVerticalGridMargin,
                                          horizontalGridMargin:
                                              kHorizontalGridSpacingRGL,
                                          children: dailyPurchases[dayIndex]!.asMap().entries.map((
                                            MapEntry<int, Purchase> entry,
                                          ) {
                                            final Purchase purchase =
                                                entry.value;
                                            final User beneficiary =
                                                state.specialists
                                                    .firstWhereOrNull(
                                                      (User element) =>
                                                          element.id ==
                                                          purchase
                                                              .beneficiaryId,
                                                    ) ??
                                                kNullUser;
                                            return PurchaseCard(
                                              currency: currency,
                                              purchase: purchase,
                                              dateFormat: dateFormat,
                                              timeFormat: timeFormat,
                                              user: beneficiary,
                                              showDate: false,
                                              isSelected:
                                                  purchase.id ==
                                                  widget.selectedPurchaseId,
                                              onTap: () {
                                                sendPurchaseCardClickEvent(
                                                  purchase.id ?? '',
                                                );
                                                if (isFunctionActionAccessible(
                                                  action: FunctionAction
                                                      .localAction,
                                                )) {
                                                  context.router.navigate(
                                                    PurchaseDetailsRoute(
                                                      id: purchase.id ?? '',
                                                      purchase: purchase,
                                                      onPurchaseAdded:
                                                          (
                                                            Purchase purchase,
                                                          ) => context
                                                              .read<
                                                                PurchasesManagementCubit
                                                              >()
                                                              .updatePurchases(),
                                                      onPurchaseUpdated:
                                                          (
                                                            Purchase
                                                            updatedPurchase,
                                                          ) => context
                                                              .read<
                                                                PurchasesManagementCubit
                                                              >()
                                                              .updatePurchase(
                                                                updatedPurchase,
                                                              ),
                                                    ),
                                                  );
                                                }
                                              },
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    )
                                  : <Widget>[
                                      ResponsiveSliverGridList(
                                        minItemWidth: kMinItemWidthRGL,
                                        maxItemsPerRow: kMaxItemsPerRowRGL,
                                        verticalGridSpacing:
                                            kVerticalGridSpacingRGL,
                                        sliverChildBuilderDelegateOptions:
                                            kSliverChildBuilderDelegateOptionsRGL,
                                        verticalGridMargin: kVerticalGridMargin,
                                        horizontalGridMargin:
                                            kHorizontalGridSpacingRGL,
                                        children: state.purchases.data.map((
                                          Purchase purchase,
                                        ) {
                                          final User beneficiary =
                                              state.specialists
                                                  .firstWhereOrNull(
                                                    (User element) =>
                                                        element.id ==
                                                        purchase.beneficiaryId,
                                                  ) ??
                                              kNullUser;
                                          return PurchaseCard(
                                            currency: currency,
                                            purchase: purchase,
                                            dateFormat: dateFormat,
                                            timeFormat: timeFormat,
                                            user: beneficiary,
                                            showDate: true,
                                            isSelected:
                                                purchase.id ==
                                                widget.selectedPurchaseId,
                                            onTap: () {
                                              sendPurchaseCardClickEvent(
                                                purchase.id ?? '',
                                              );
                                              if (isFunctionActionAccessible(
                                                action:
                                                    FunctionAction.localAction,
                                              )) {
                                                context.router.navigate(
                                                  PurchaseDetailsRoute(
                                                    id: purchase.id ?? '',
                                                    purchase:
                                                        purchase, // Pass the purchase data for optimization
                                                    onPurchaseAdded:
                                                        (
                                                          Purchase purchase,
                                                        ) => context
                                                            .read<
                                                              PurchasesManagementCubit
                                                            >()
                                                            .updatePurchases(),
                                                    onPurchaseUpdated:
                                                        (
                                                          Purchase
                                                          updatedPurchase,
                                                        ) => context
                                                            .read<
                                                              PurchasesManagementCubit
                                                            >()
                                                            .updatePurchase(
                                                              updatedPurchase,
                                                            ),
                                                  ),
                                                );
                                              }
                                            },
                                          );
                                        }).toList(),
                                      ),
                                    ],
                              if (dailyPurchases.isNotEmpty)
                                const FooterLocator.sliver(clearExtent: false),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // New purchase button - only if has permission
                  if (PermissionHelper.hasPermission(
                    PermissionKey.createPurchase,
                  ))
                    SafeArea(
                      top: false,
                      child:
                          BlocBuilder<
                            PurchasesManagementCubit,
                            PurchasesManagementState
                          >(
                            builder:
                                (
                                  BuildContext context,
                                  PurchasesManagementState state,
                                ) => Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      sendAddPurchaseButtonClickEvent();
                                      if (isFunctionActionAccessible(
                                        action: FunctionAction.addPurchase,
                                      )) {
                                        await appRouter.push(
                                          NewPurchaseRoute(
                                            onPurchaseAdded:
                                                (Purchase purchase) => context
                                                    .read<
                                                      PurchasesManagementCubit
                                                    >()
                                                    .updatePurchases(),
                                          ),
                                        );
                                      }
                                    },
                                    child: Text(
                                      LocaleKeys.add_purchase.tr(),
                                      style: textTheme.titleLarge?.copyWith(
                                        color: kWhiteColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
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
