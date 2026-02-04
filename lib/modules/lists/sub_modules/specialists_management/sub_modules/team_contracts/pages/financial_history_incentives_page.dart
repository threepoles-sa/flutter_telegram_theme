part of '../financial_history_view.dart';

class FinancialHistoryIncentivesPage extends StatelessWidget {
  final User currentUser;
  final String dateFormat;
  final String timeFormat;
  final String currency;
  final TextStyle? emptyListTextStyle;
  final TextStyle? emptyListDescriptionTextStyle;
  final EasyRefreshController easyRefreshController;
  final ScrollController scrollController;
  final EdgeInsetsGeometry contractTextPadding;

  final Function(Incentive incentive)? onIncentiveUpdated;

  const FinancialHistoryIncentivesPage({
    required this.currentUser,
    required this.dateFormat,
    required this.timeFormat,
    required this.currency,
    required this.emptyListTextStyle,
    required this.emptyListDescriptionTextStyle,
    required this.easyRefreshController,
    required this.scrollController,
    required this.contractTextPadding,
    this.onIncentiveUpdated,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;

    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;

    return BlocBuilder<FinancialHistoryCubit, FinancialHistoryState>(
      buildWhen:
          (FinancialHistoryState previous, FinancialHistoryState current) =>
              previous.queryIncentives != current.queryIncentives ||
              previous.requestStatus != current.requestStatus,
      builder: (BuildContext context, FinancialHistoryState state) {
        final List<Incentive> incentives =
            state.queryIncentives?.data ?? <Incentive>[];

        return Column(
          children: <Widget>[
            Expanded(
              child: EasyRefresh.builder(
                canLoadAfterNoMore: false,
                controller: easyRefreshController,
                refreshOnStart: false,
                scrollController: scrollController,
                resetAfterRefresh: true,
                callRefreshOverOffset: 100,
                scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                    const BouncingScrollBehavior(),
                onRefresh: () async {
                  final String? errorMessage = await context
                      .read<FinancialHistoryCubit>()
                      .initData();

                  if (errorMessage == null) {
                    return IndicatorResult.success;
                  } else {
                    if (context.mounted) {
                      CustomSnackBar.error(context, message: errorMessage);
                    }

                    return IndicatorResult.fail;
                  }
                },
                onLoad: () async {
                  final bool isSuccess = await context
                      .read<FinancialHistoryCubit>()
                      .loadMoreIncentives();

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
                        padding: const EdgeInsets.symmetric(horizontal: 12),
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
                        padding: const EdgeInsets.symmetric(horizontal: 12),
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
                                padding: const EdgeInsets.only(bottom: 5.0),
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
                        padding: const EdgeInsets.symmetric(horizontal: 12),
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
                childBuilder: (BuildContext context, ScrollPhysics physics) => CustomScrollView(
                  physics: physics,
                  controller: scrollController,
                  slivers: <Widget>[
                    const HeaderLocator.sliver(clearExtent: false),
                    ...incentives.isEmpty
                        ? <Widget>[
                            state.requestStatus.isLoading &&
                                    state.queryIncentives == null
                                ? ResponsiveSliverGridList(
                                    minItemWidth: kMinItemWidthRGL,
                                    maxItemsPerRow: kMaxItemsPerRowRGL,
                                    verticalGridMargin: kVerticalGridMargin,
                                    verticalGridSpacing:
                                        kVerticalGridSpacingRGL + 10,
                                    sliverChildBuilderDelegateOptions:
                                        kSliverChildBuilderDelegateOptionsRGL,
                                    horizontalGridMargin:
                                        kHorizontalGridSpacingRGL,
                                    children: List<Widget>.generate(
                                      10,
                                      (int i) => IncentiveCard(
                                        currency: currency,
                                        dateFormat: dateFormat,
                                        incentive: DummyData.incentives.first,
                                        padding: EdgeInsets.zero,
                                        isShimmer: true,
                                      ),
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
                                        mainAxisSize: MainAxisSize.max,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          // Incentive asset image
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 16.0,
                                            ),
                                            child: Image.asset(
                                              AppStrings.contractChangesImage,
                                              height: 100,
                                              width: 100,
                                            ),
                                          ),

                                          // No incentives & deductions history
                                          Text(
                                            state.dateRange == null
                                                ? LocaleKeys
                                                      .no_incentives_or_deductions_until_now
                                                      .tr()
                                                : LocaleKeys
                                                      .no_incentives_or_deductions_in_this_period
                                                      .tr(),
                                            style: emptyListTextStyle,
                                            textAlign: TextAlign.center,
                                          ),

                                          // No incentives & deductions history description
                                          if (state.dateRange == null)
                                            Text(
                                              LocaleKeys
                                                  .no_incentives_or_discounts_have_been_added_yet
                                                  .tr(),
                                              style:
                                                  emptyListDescriptionTextStyle,
                                              textAlign: TextAlign.center,
                                            ),
                                          kVerticalSpace,
                                        ],
                                      ),
                                    ),
                                  ),
                          ]
                        : <Widget>[
                            ResponsiveSliverGridList(
                              minItemWidth: kMinItemWidthRGL,
                              maxItemsPerRow: kMaxItemsPerRowRGL,
                              verticalGridSpacing: kVerticalGridSpacingRGL,
                              sliverChildBuilderDelegateOptions:
                                  kSliverChildBuilderDelegateOptionsRGL,
                              verticalGridMargin: kVerticalGridMargin,
                              horizontalGridMargin: kHorizontalGridSpacingRGL,
                              children: List<Widget>.generate(incentives.length, (
                                int index,
                              ) {
                                final Incentive incentive = incentives[index];
                                final User? user =
                                    state.specialists
                                        .where(
                                          (User u) =>
                                              u.id == incentive.specialistId,
                                        )
                                        .isNotEmpty
                                    ? state.specialists
                                          .where(
                                            (User u) =>
                                                u.id == incentive.specialistId,
                                          )
                                          .first
                                    : null;

                                return IncentiveCard(
                                  user: user,
                                  currency: currency,
                                  dateFormat: dateFormat,
                                  incentive: incentive,
                                  padding: EdgeInsets.zero,
                                  trailing:
                                      PermissionHelper.hasPermission(
                                            PermissionKey
                                                .manageTeamIncentivesDeductions,
                                          ) &&
                                          !incentive.isCancelled
                                      ? GestureDetector(
                                          onTap: () {
                                            /// Show confirmation bottom sheet before send request to API.
                                            /// Return true if the user confirm the action, otherwise return false.
                                            bool isLoading = false;
                                            CustomBottomSheet.show(
                                              context,
                                              height: 350,
                                              widget: (BuildContext sheetContext) => StatefulBuilder(
                                                builder:
                                                    (
                                                      BuildContext sheetContext,
                                                      setState,
                                                    ) => Column(
                                                      children: <Widget>[
                                                        const Spacer(),
                                                        // Remove asset image
                                                        Image.asset(
                                                          AppStrings
                                                              .emptyBoxImage,
                                                          height: 130,
                                                          width: 130,
                                                        ),
                                                        kVerticalSpace,

                                                        // Title
                                                        Text(
                                                          LocaleKeys
                                                              .are_you_sure_to_delete
                                                              .tr(),
                                                          style: textTheme
                                                              .headlineMedium
                                                              ?.copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                              ),
                                                        ),

                                                        const Spacer(),

                                                        // Buttons
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets.only(
                                                                top: 12.0,
                                                              ),
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: <Widget>[
                                                              // Confirm button
                                                              Expanded(
                                                                child: IndicatorButton(
                                                                  isLoading:
                                                                      isLoading,
                                                                  text: LocaleKeys
                                                                      .yes_delete
                                                                      .tr(),
                                                                  onLoadingText:
                                                                      LocaleKeys
                                                                          .deleting
                                                                          .tr(),
                                                                  bgColor:
                                                                      kRedColor,
                                                                  onPressed: () {
                                                                    setState(
                                                                      () => isLoading =
                                                                          true,
                                                                    );
                                                                    context
                                                                        .read<
                                                                          FinancialHistoryCubit
                                                                        >()
                                                                        .cancelIncentive(
                                                                          incentive,
                                                                        )
                                                                        .then((
                                                                          Either<
                                                                            String,
                                                                            Incentive
                                                                          >
                                                                          value,
                                                                        ) {
                                                                          setState(
                                                                            () =>
                                                                                isLoading = false,
                                                                          );
                                                                          return value.fold(
                                                                            (
                                                                              String
                                                                              l,
                                                                            ) {
                                                                              CustomSnackBar.error(
                                                                                context,
                                                                                message: l,
                                                                              );
                                                                            },
                                                                            (
                                                                              Incentive
                                                                              r,
                                                                            ) {
                                                                              CustomSnackBar.successful(
                                                                                context,
                                                                                message: LocaleKeys.successfully_confirmed.tr(),
                                                                              );
                                                                              onIncentiveUpdated?.call(
                                                                                r,
                                                                              );
                                                                              Navigator.of(
                                                                                sheetContext,
                                                                              ).pop();
                                                                            },
                                                                          );
                                                                        });
                                                                  },
                                                                ),
                                                              ),
                                                              kHorizontalSpace,

                                                              // Undo button
                                                              Expanded(
                                                                child: ElevatedButton(
                                                                  onPressed: () =>
                                                                      Navigator.of(
                                                                        sheetContext,
                                                                      ).pop(),
                                                                  style: elevatedButtonStyle?.copyWith(
                                                                    shape: WidgetStateProperty.all(
                                                                      RoundedRectangleBorder(
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                              kRadius,
                                                                            ),
                                                                        side: const BorderSide(
                                                                          color:
                                                                              kWhiteColor300,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    backgroundColor:
                                                                        WidgetStateProperty.all(
                                                                          kTransparent,
                                                                        ),
                                                                  ),
                                                                  child: Text(
                                                                    LocaleKeys
                                                                        .undo
                                                                        .tr(),
                                                                    style: elevatedButtonStyle
                                                                        ?.textStyle
                                                                        ?.resolve(
                                                                          WidgetState
                                                                              .values
                                                                              .toSet(),
                                                                        )
                                                                        ?.copyWith(
                                                                          color:
                                                                              kDarkWhiteColor500,
                                                                        ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        kVerticalSpace,
                                                      ],
                                                    ),
                                              ),
                                            );
                                          },
                                          child: const Icon(
                                            Icons.delete_outline,
                                            color: kRedColor,
                                          ),
                                        )
                                      : null,
                                );
                              }),
                            ),
                          ],
                    if (incentives.isNotEmpty)
                      const FooterLocator.sliver(clearExtent: false),
                  ],
                ),
              ),
            ),

            // Add new incentive button
            if (PermissionHelper.hasPermission(
              PermissionKey.manageTeamIncentivesDeductions,
            ))
              BlocBuilder<FinancialHistoryCubit, FinancialHistoryState>(
                builder: (BuildContext context, FinancialHistoryState state) {
                  final String? specialistId =
                      state.selectedUserId ?? currentUser.id;
                  final User? selectedUser =
                      state.specialists
                          .where((User u) => u.id == specialistId)
                          .isNotEmpty
                      ? state.specialists
                            .where((User u) => u.id == specialistId)
                            .first
                      : null;

                  // If the selected specialist is not active, don't show the button
                  if (selectedUser != null && !selectedUser.isActivated) {
                    return const SizedBox.shrink();
                  }

                  final AppServices appServices = GetIt.I<AppServices>();

                  return SafeArea(
                    top: false,
                    minimum: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!appServices.isFunctionAccessible(
                          action: FunctionAction.other,
                          showSheet: true,
                          context: context,
                        )) {
                          return;
                        }

                        await context.appRouter.push(
                          NewIncentiveRoute(
                            specialistId: specialistId,
                            onIncentiveAdded: (Incentive? incentive) {
                              if (incentive != null) {
                                onIncentiveUpdated?.call(incentive);
                                context
                                    .read<FinancialHistoryCubit>()
                                    .initData();
                              }
                            },
                          ),
                        );
                      },
                      child: Text(LocaleKeys.add_incentive_or_deduction.tr()),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
