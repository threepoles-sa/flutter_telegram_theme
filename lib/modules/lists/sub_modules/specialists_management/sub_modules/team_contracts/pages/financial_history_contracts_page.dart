part of '../financial_history_view.dart';

class FinancialHistoryContractsPage extends StatefulWidget {
  final String dateFormat;
  final String timeFormat;
  final String currency;
  final TextStyle? emptyListTextStyle;
  final TextStyle? emptyListDescriptionTextStyle;
  final EasyRefreshController easyRefreshController;
  final ScrollController scrollController;
  final EdgeInsetsGeometry contractTextPadding;
  final bool isInFinancialHistoryView;
  final User? user;
  final void Function(Contract contract)? onContractAdded;
  final bool hideBottomAction;

  const FinancialHistoryContractsPage({
    required this.dateFormat,
    required this.timeFormat,
    required this.currency,
    required this.emptyListTextStyle,
    required this.emptyListDescriptionTextStyle,
    required this.easyRefreshController,
    required this.scrollController,
    required this.contractTextPadding,
    this.isInFinancialHistoryView = false,
    this.user,
    this.onContractAdded,
    this.hideBottomAction = false,
    super.key,
  });

  @override
  State<FinancialHistoryContractsPage> createState() =>
      _FinancialHistoryContractsPageState();
}

class _FinancialHistoryContractsPageState
    extends State<FinancialHistoryContractsPage> {
  bool _didApplyUserFilter = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_didApplyUserFilter) {
      return;
    }

    final User? user = widget.user;
    if (user == null || user.id == null) {
      _didApplyUserFilter = true;
      return;
    }

    FinancialHistoryCubit? cubit;
    try {
      cubit = BlocProvider.of<FinancialHistoryCubit>(context);
    } catch (_) {
      _didApplyUserFilter = true;
      return;
    }
    if (cubit.state.selectedUserId != user.id) {
      cubit.setSelectedUserId(user.id);
      cubit.initData();
    }
    _didApplyUserFilter = true;
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;
    final User? user = widget.user;

    return BlocBuilder<FinancialHistoryCubit, FinancialHistoryState>(
      buildWhen:
          (FinancialHistoryState previous, FinancialHistoryState current) =>
              previous.queryContracts != current.queryContracts ||
              previous.dateRange != current.dateRange ||
              previous.requestStatus != current.requestStatus,
      builder: (BuildContext context, FinancialHistoryState state) {
        final QueryList<Contract> queryContracts =
            state.queryContracts ?? const QueryList<Contract>();
        final bool hasMoreData = queryContracts.isNotLastPage;
        final List<Contract> contracts = queryContracts.data;

        return Column(
          children: <Widget>[
            if (user != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: CustomListTile(
                  leadingHeight: 80,
                  selectable: false,
                  margin: EdgeInsets.zero,
                  image: (user.imgUrl?.trim().isEmpty ?? true)
                      ? kPersonPlaceholder.image
                      : CachedNetworkImageProvider(user.imgUrl!),
                  title: Text(user.name, style: context.textTheme.titleMedium),
                  subTitle1: RoleChips(roles: user.roles),
                ),
              ),
            if (user != null) kVerticalSpace,
            Expanded(
              child: EasyRefresh.builder(
                controller: widget.easyRefreshController,
                refreshOnStart: false,
                scrollController: widget.scrollController,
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
                      .loadMoreContracts();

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
                              text ?? LocaleKeys.no_more_data.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                color: kDarkWhiteColor500,
                              ),
                            ),
                            if (lastUpdated != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 5.0),
                                child: Text(
                                  '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTime(timeFormat: widget.timeFormat)}',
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
                  controller: widget.scrollController,
                  slivers: <Widget>[
                    const HeaderLocator.sliver(clearExtent: false),
                    ...contracts.isEmpty
                        ? <Widget>[
                            state.requestStatus.isLoading &&
                                    state.queryContracts == null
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
                                      (int i) => ContractRecord(
                                        user: null,
                                        contract: DummyData.contracts.first,
                                        previousContract: null,
                                        margin: EdgeInsets.zero,
                                        contractTextPadding:
                                            widget.contractTextPadding,
                                        currency: widget.currency,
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
                                          // Contract asset image
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 12.0,
                                            ),
                                            child: Image.asset(
                                              AppStrings.contractChangesImage,
                                              height: 100,
                                              width: 100,
                                            ),
                                          ),

                                          // No contract history
                                          Text(
                                            LocaleKeys
                                                .no_contract_changes_until_now
                                                .tr(),
                                            style: widget.emptyListTextStyle,
                                            textAlign: TextAlign.center,
                                          ),

                                          // No contract history description
                                          Text(
                                            LocaleKeys
                                                .no_contract_changes_until_now_description
                                                .tr(),
                                            style: widget
                                                .emptyListDescriptionTextStyle,
                                            textAlign: TextAlign.center,
                                          ),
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
                              children: contracts
                                  .where(
                                    (Contract c) =>
                                        widget.isInFinancialHistoryView ||
                                        c.isActive,
                                  )
                                  .map((Contract contract) {
                                    // Find the previous contract for the same specialist (not just the next item in the global list)
                                    final List<Contract> previousForSpecialist =
                                        contracts
                                            .where(
                                              (Contract c) =>
                                                  c.specialistId ==
                                                      contract.specialistId &&
                                                  c.createdTime.isBefore(
                                                    contract.createdTime,
                                                  ),
                                            )
                                            .toList()
                                          ..sort(
                                            (Contract a, Contract b) => a
                                                .createdTime
                                                .compareTo(b.createdTime),
                                          );
                                    final Contract? previousContract =
                                        previousForSpecialist.isNotEmpty
                                        ? previousForSpecialist.last
                                        : null;

                                    final User? user =
                                        state.specialists
                                            .where(
                                              (User u) =>
                                                  u.id == contract.specialistId,
                                            )
                                            .isNotEmpty
                                        ? state.specialists
                                              .where(
                                                (User u) =>
                                                    u.id ==
                                                    contract.specialistId,
                                              )
                                              .first
                                        : null;

                                    return InkWell(
                                      onTap: () => context.appRouter.push(
                                        NewContractRoute(
                                          specialistId: contract.specialistId,
                                          latestContract: contract,
                                          user: user,
                                          onContractAdded:
                                              (Contract? newContract) async {
                                                if (widget
                                                    .isInFinancialHistoryView) {
                                                  await context
                                                      .read<
                                                        FinancialHistoryCubit
                                                      >()
                                                      .initData();
                                                }

                                                if (newContract != null) {
                                                  widget.onContractAdded?.call(
                                                    newContract,
                                                  );
                                                }
                                              },
                                        ),
                                      ),

                                      child: ContractRecord(
                                        user: user,
                                        contract: contract,
                                        previousContract: previousContract,
                                        margin: EdgeInsets.zero,
                                        dateFormat: widget.dateFormat,
                                        timeFormat: widget.timeFormat,
                                        contractTextPadding:
                                            widget.contractTextPadding,
                                        currency: widget.currency,
                                        isShimmer: false,
                                        showPreviousContractWidget:
                                            (!hasMoreData &&
                                                state.dateRange == null) ||
                                            previousContract != null,
                                        noPreviousContractTitle: hasMoreData
                                            ? LocaleKeys
                                                  .load_more_contract_changes
                                                  .tr()
                                            : null,
                                        onDeactivate:
                                            PermissionHelper.hasPermission(
                                              PermissionKey.manageTeamContracts,
                                            )
                                            ? () {
                                                bool isLoading = false;
                                                CustomBottomSheet.show(
                                                  context,
                                                  height: 400,
                                                  enableDrag: false,
                                                  isDismissible: false,
                                                  widget: (BuildContext sheetContext) => StatefulBuilder(
                                                    builder:
                                                        (
                                                          BuildContext
                                                          sheetContext,
                                                          setState,
                                                        ) => Column(
                                                          children: <Widget>[
                                                            const Spacer(),
                                                            const Icon(
                                                              Icons
                                                                  .warning_amber_rounded,
                                                              color: kYellow,
                                                              size: 80,
                                                            ),
                                                            kVerticalSpace,
                                                            Text(
                                                              LocaleKeys
                                                                  .cancel_contract_confirmation
                                                                  .tr(),
                                                              style: textTheme
                                                                  .headlineSmall
                                                                  ?.copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                  ),
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                            ),
                                                            const Spacer(),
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
                                                                  Expanded(
                                                                    child: IndicatorButton(
                                                                      isLoading:
                                                                          isLoading,
                                                                      text: LocaleKeys
                                                                          .yes_cancel
                                                                          .tr(),
                                                                      onLoadingText: LocaleKeys
                                                                          .deleting
                                                                          .tr(),
                                                                      bgColor:
                                                                          kRedColor,
                                                                      onPressed: () {
                                                                        if (isLoading) {
                                                                          return;
                                                                        }
                                                                        setState(
                                                                          () => isLoading =
                                                                              true,
                                                                        );
                                                                        context
                                                                            .read<
                                                                              FinancialHistoryCubit
                                                                            >()
                                                                            .cancelContract(
                                                                              contract,
                                                                            )
                                                                            .then((
                                                                              String?
                                                                              error,
                                                                            ) {
                                                                              setState(
                                                                                () => isLoading = false,
                                                                              );

                                                                              if (error !=
                                                                                  null) {
                                                                                CustomSnackBar.error(
                                                                                  context,
                                                                                  message: error,
                                                                                );
                                                                              } else {
                                                                                context.showSuccessSnackBar(
                                                                                  message: LocaleKeys.contract_cancelled_successfully.tr(),
                                                                                );
                                                                                Navigator.of(
                                                                                  sheetContext,
                                                                                ).pop();
                                                                              }
                                                                            });
                                                                      },
                                                                    ),
                                                                  ),
                                                                  kHorizontalSpace,
                                                                  Expanded(
                                                                    child: ElevatedButton(
                                                                      onPressed: () =>
                                                                          isLoading
                                                                          ? null
                                                                          : Navigator.of(
                                                                              sheetContext,
                                                                            ).pop(),
                                                                      style: elevatedButtonStyle?.copyWith(
                                                                        shape: WidgetStateProperty.all(
                                                                          RoundedRectangleBorder(
                                                                            borderRadius: BorderRadius.circular(
                                                                              kRadius,
                                                                            ),
                                                                            side: const BorderSide(
                                                                              color: kWhiteColor300,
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
                                                                              WidgetState.values.toSet(),
                                                                            )
                                                                            ?.copyWith(
                                                                              color: kDarkWhiteColor500,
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
                                              }
                                            : null,
                                      ),
                                    );
                                  })
                                  .toList(),
                            ),
                          ],
                    if (contracts.isNotEmpty)
                      const FooterLocator.sliver(clearExtent: false),
                  ],
                ),
              ),
            ),

            // Add new contract button
            if (!widget.hideBottomAction &&
                widget.isInFinancialHistoryView &&
                PermissionHelper.hasPermission(
                  PermissionKey.manageTeamContracts,
                ))
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  child: ElevatedButton(
                    onPressed: () => user != null
                        ? context.appRouter.push(
                            NewContractRoute(
                              specialistId: user.id ?? '',
                              user: user,
                              onContractAdded: (Contract? newContract) async {
                                if (widget.isInFinancialHistoryView) {
                                  await context
                                      .read<FinancialHistoryCubit>()
                                      .initData();
                                }

                                if (newContract != null) {
                                  widget.onContractAdded?.call(newContract);
                                }
                              },
                            ),
                          )
                        : _showSpecialistSelectionSheet(context, state),
                    child: Text(LocaleKeys.add_contract.tr()),
                  ),
                ),
              ),
          ],
        ).withPremiumOverlay();
      },
    );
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
      CustomSnackBar.error(context, message: LocaleKeys.error_happened.tr());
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
                  onContractAdded: (Contract? newContract) async {
                    await context.read<FinancialHistoryCubit>().initData();

                    if (newContract != null) {
                      widget.onContractAdded?.call(newContract);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
