// Deprecated: purchases filter moved to PurchasesFiltersSheet.
/*

class FilterSection extends StatelessWidget {
  final String currency;
  final EasyRefreshController easyRefreshController;
  final ScrollController scrollController;
  final TextEditingController selectedYear;
  final User user;
  final bool Function({FunctionAction action}) isFunctionActionAccessible;
  final ShareekEventTags eventTags;
  final EventSender? eventSender;

  const FilterSection({
    required this.easyRefreshController,
    required this.scrollController,
    required this.selectedYear,
    required this.user,
    required this.isFunctionActionAccessible,
    required this.currency,
    required this.eventTags,
    this.eventSender,
    super.key,
  });

  void updateFilter(BuildContext context, PurchaseDataFilter filterData) {
    eventSender?.addEvent(
      AnalyticsEvent(
        eventTags.itemClicked,
        properties: <String, dynamic>{
          'item_type': 'purchase_filter',
          'action': 'update',
          'filter': filterData.toMap(),
        },
      ),
    );
    context.read<PurchasesManagementCubit>().setFilterData(filterData);
    easyRefreshController.callRefresh(
      force: true,
      scrollController: scrollController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    const EdgeInsetsGeometry filterBoxMargin = EdgeInsets.symmetric(
      horizontal: 4,
    );
    final StackRouter appRouter = context.appRouter;
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;

    return SizedBox(
      height: 60,
      child: BlocBuilder<PurchasesManagementCubit, PurchasesManagementState>(
        buildWhen:
            (
              PurchasesManagementState previous,
              PurchasesManagementState current,
            ) =>
                previous.filterData != current.filterData ||
                previous.specialists != current.specialists,
        builder: (BuildContext context, PurchasesManagementState state) => Row(
          children: <Widget>[
            // Clear all filters// It will clear all filters and refresh the reservations list.
            // It will show with animation only if there is at least one filter applied.

            // It will clear all filters and refresh the reservations list.
            // It will show with animation only if there is at least one filter applied.
            AnimatedSlidingSwitcher(
              key: const ValueKey<String>('clear_all_filters'),
              duration: kAnimationDuration,
              slideDirection: context.isRtl
                  ? AxisDirection.left
                  : AxisDirection.right,
              child:
                  state.filterData.statuses.isEmpty &&
                      state.filterData.paymentMethods.isEmpty &&
                      state.filterData.specialistsIds.isEmpty &&
                      state.filterData.servicesIds.isEmpty &&
                      state.filterData.servicesPackageIds.isEmpty &&
                      state.filterData.categories.isEmpty &&
                      state.filterData.statuses.isEmpty &&
                      state.filterData.startDate == null &&
                      state.filterData.endDate == null
                  ? const SizedBox(key: ValueKey<bool>(false), width: 0)
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: kContainerDecoration.copyWith(
                        color: kWhiteColor,
                        border: Border.all(color: kWhiteColor200, width: 1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: GestureDetector(
                        onTap: () {
                          eventSender?.addEvent(
                            AnalyticsEvent(
                              eventTags.itemClicked,
                              properties: <String, dynamic>{
                                'item_type': 'purchase_filter',
                                'action': 'clear_all',
                              },
                            ),
                          );
                          updateFilter(
                            context,
                            PurchaseDataFilter(
                              sortBy: SortBy.newest,
                              specialistsIds:
                                  PermissionHelper.hasPermission(
                                    PermissionKey.viewAllPurchases,
                                  )
                                  ? <String>[user.id ?? '']
                                  : <String>[],
                            ),
                          );
                        },
                        child: Text(
                          LocaleKeys.clear_all.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: kRedColor,
                          ),
                        ),
                      ),
                    ),
            ),
            Expanded(
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14.0,
                  vertical: 12.0,
                ),
                children: <Widget>[
                  // Sort by
                  FilterBox(
                    title: LocaleKeys.sort.tr(),
                    margin: filterBoxMargin,
                    isEnabled: state.filterData.sortBy != null,
                    onTap: () {
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTags.itemClicked,
                          properties: <String, dynamic>{
                            'item_type': 'purchase_filter',
                            'action': 'open_sort',
                          },
                        ),
                      );
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      SortBy? sortBy = state.filterData.sortBy;

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.sort_by.tr(),
                        height: 500,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (BuildContext setStateContext, setState) =>
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    LocaleKeys.sort_purchases_by.tr(),
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                  kVerticalSpace,

                                  // Newer
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: sortBy == SortBy.newest
                                            ? kPrimaryColor
                                            : kLighterGrayColor,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: RadioListTile<SortBy>(
                                      value: SortBy.newest,
                                      groupValue: sortBy,
                                      shape: InputBorder.none,
                                      onChanged: (SortBy? value) =>
                                          setState(() => sortBy = value),
                                      title: Text(
                                        LocaleKeys.newest.tr(),
                                        style: textTheme.bodyLarge,
                                      ),
                                    ),
                                  ),

                                  // Oldest
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: sortBy == SortBy.oldest
                                            ? kPrimaryColor
                                            : kLighterGrayColor,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: RadioListTile<SortBy>(
                                      value: SortBy.oldest,
                                      groupValue: sortBy,
                                      shape: InputBorder.none,
                                      onChanged: (SortBy? value) =>
                                          setState(() => sortBy = value),
                                      title: Text(
                                        LocaleKeys.oldest.tr(),
                                        style: textTheme.bodyLarge,
                                      ),
                                    ),
                                  ),

                                  // High price
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: sortBy == SortBy.highest
                                            ? kPrimaryColor
                                            : kLighterGrayColor,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: RadioListTile<SortBy>(
                                      value: SortBy.highest,
                                      groupValue: sortBy,
                                      shape: InputBorder.none,
                                      onChanged: (SortBy? value) =>
                                          setState(() => sortBy = value),
                                      title: Text(
                                        LocaleKeys.the_highest_cost.tr(),
                                        style: textTheme.bodyLarge,
                                      ),
                                    ),
                                  ),

                                  // Low price
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: sortBy == SortBy.lowest
                                            ? kPrimaryColor
                                            : kLighterGrayColor,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: RadioListTile<SortBy>(
                                      value: SortBy.lowest,
                                      groupValue: sortBy,
                                      shape: InputBorder.none,
                                      onChanged: (SortBy? value) =>
                                          setState(() => sortBy = value),
                                      title: Text(
                                        LocaleKeys.the_lowest_cost.tr(),
                                        style: textTheme.bodyLarge,
                                      ),
                                    ),
                                  ),

                                  const Spacer(),

                                  SafeArea(
                                    top: false,
                                    child: Row(
                                      children: <Widget>[
                                        // Apply button
                                        Expanded(
                                          flex: 4,
                                          child: ElevatedButton(
                                            onPressed: () {
                                              appRouter.maybePop();
                                              updateFilter(
                                                context,
                                                state.filterData.copyWith(
                                                  sortBy: sortBy,
                                                ),
                                              );
                                            },
                                            child: Text(
                                              LocaleKeys.show_results.tr(),
                                            ),
                                          ),
                                        ),
                                        kHorizontalSpace,

                                        // Reset button
                                        Expanded(
                                          flex: 2,
                                          child: ElevatedButton(
                                            onPressed: () {
                                              setState(() {
                                                sortBy = SortBy.newest;
                                              });
                                            },
                                            style: kElevatedOutlinedButtonTheme,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.center,
                                              child: Text(
                                                LocaleKeys.reset.tr(),
                                                maxLines: 1,
                                                softWrap: false,
                                                style: elevatedButtonStyle
                                                    ?.textStyle
                                                    ?.resolve(
                                                      WidgetState.values
                                                          .toSet(),
                                                    )
                                                    ?.copyWith(
                                                      color: kDarkWhiteColor500,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                        ),
                      );
                    },
                  ),

                  // Date
                  FilterBox(
                    title: LocaleKeys.date.tr(),
                    margin: filterBoxMargin,
                    isEnabled:
                        state.filterData.startDate != null ||
                        state.filterData.endDate != null,
                    onTap: () {
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTags.itemClicked,
                          properties: <String, dynamic>{
                            'item_type': 'purchase_filter',
                            'action': 'open_date',
                          },
                        ),
                      );
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      CustomBottomSheet.filterDatePicker(
                        context: context,
                        startDate: state.filterData.startDate,
                        endDate: state.filterData.endDate,
                        maxDate: DateTime.now(),
                        isAllMonthsSelected:
                            state.filterData.isAllMonthsSelected,
                        isDateFilterFixed: state.filterData.isDateFilterFixed,
                        onConfirm:
                            (
                              DateTime? startDate,
                              DateTime? endDate,
                              PeriodFilter? periodFilter,
                              bool isDateFilterFixed,
                              bool isAllMonthsSelected,
                            ) => updateFilter(
                              context,
                              state.filterData.copyWith(
                                startDate: startDate,
                                endDate: endDate,
                                clearStartDate: startDate == null,
                                clearEndDate: endDate == null,
                                isDateFilterFixed: isDateFilterFixed,
                                isAllMonthsSelected: isAllMonthsSelected,
                              ),
                            ),
                      );
                    },
                  ),

                  // Purchase category
                  FilterBox(
                    title: LocaleKeys.invoice_category.tr(),
                    appliedFiltersCount: state.filterData.categories.length,
                    margin: filterBoxMargin,
                    onTap: () {
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTags.itemClicked,
                          properties: <String, dynamic>{
                            'item_type': 'purchase_filter',
                            'action': 'open_category',
                          },
                        ),
                      );
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      List<String> allCategories =
                          AppStrings.purchaseCategories;
                      List<String> selectedCategories = state
                          .filterData
                          .categories
                          .toList();

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.invoice_category.tr(),
                        height: 500,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (BuildContext setStateContext, setState) =>
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  kGap20,
                                  // Specialists list
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: allCategories.length,
                                      itemBuilder:
                                          (BuildContext context, int i) {
                                            final String category =
                                                allCategories[i];
                                            final bool isSelected =
                                                selectedCategories.contains(
                                                  category,
                                                );
                                            return Container(
                                              margin: const EdgeInsets.only(
                                                bottom: 16,
                                              ),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: isSelected
                                                      ? kPrimaryColor
                                                      : kLighterGrayColor,
                                                  width: 1.5,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: ListTile(
                                                shape: InputBorder.none,
                                                horizontalTitleGap: 0,
                                                onTap: () {
                                                  selectedCategories.onSelect(
                                                    category,
                                                  );
                                                  setState(() {});
                                                },
                                                title: Text(
                                                  category.tr(),
                                                  style: textTheme.bodyLarge,
                                                ),
                                                leading: Checkbox(
                                                  value: isSelected,
                                                  onChanged: (bool? value) {
                                                    if (value != null) {
                                                      selectedCategories
                                                          .onSelect(category);
                                                      setState(() {});
                                                    }
                                                  },
                                                ),
                                              ),
                                            );
                                          },
                                    ),
                                  ), // Buttons
                                  SafeArea(
                                    top: false,
                                    child: Row(
                                      children: <Widget>[
                                        // Apply button
                                        Expanded(
                                          flex: 4,
                                          child: ElevatedButton(
                                            onPressed: () {
                                              appRouter.maybePop();
                                              updateFilter(
                                                context,
                                                state.filterData.copyWith(
                                                  categories:
                                                      selectedCategories,
                                                ),
                                              );
                                            },
                                            child: Text(
                                              LocaleKeys.show_results.tr(),
                                            ),
                                          ),
                                        ),
                                        kHorizontalSpace,

                                        // Reset button
                                        Expanded(
                                          flex: 2,
                                          child: ElevatedButton(
                                            onPressed: () => setState(() {
                                              selectedCategories = <String>[];
                                            }),
                                            style: kElevatedOutlinedButtonTheme,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.center,
                                              child: Text(
                                                LocaleKeys.reset.tr(),
                                                maxLines: 1,
                                                softWrap: false,
                                                style: elevatedButtonStyle
                                                    ?.textStyle
                                                    ?.resolve(
                                                      WidgetState.values
                                                          .toSet(),
                                                    )
                                                    ?.copyWith(
                                                      color: kDarkWhiteColor500,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                        ),
                      );
                    },
                  ),

                  // Specialist
                  if (PermissionHelper.hasPermission(
                    PermissionKey.viewAllPurchases,
                  ))
                    FilterBox(
                      title: LocaleKeys.specialist.tr(),
                      appliedFiltersCount:
                          state.filterData.specialistsIds.length,
                      margin: filterBoxMargin,
                      onTap: () {
                        eventSender?.addEvent(
                          AnalyticsEvent(
                            eventTags.itemClicked,
                            properties: <String, dynamic>{
                              'item_type': 'purchase_filter',
                              'action': 'open_specialist',
                            },
                          ),
                        );
                        if (!isFunctionActionAccessible(
                          action: FunctionAction.localAction,
                        )) {
                          return;
                        }
                        List<String> selectedSpecialistsIds = state
                            .filterData
                            .specialistsIds
                            .toList();

                        CustomBottomSheet.show(
                          context,
                          title: LocaleKeys.specialist.tr(),
                          height: 500,
                          widget: (BuildContext sheetContext) => StatefulBuilder(
                            builder: (BuildContext setStateContext, setState) =>
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    kGap20,
                                    // Specialists list
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: state.specialists.length,
                                        itemBuilder:
                                            (BuildContext context, int i) {
                                              final User specialist =
                                                  state.specialists[i];
                                              final bool isSelected =
                                                  selectedSpecialistsIds
                                                      .contains(specialist.id);
                                              return Container(
                                                margin: const EdgeInsets.only(
                                                  bottom: 16,
                                                ),
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: isSelected
                                                        ? kPrimaryColor
                                                        : kLighterGrayColor,
                                                    width: 1.5,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: ListTile(
                                                  shape: InputBorder.none,
                                                  horizontalTitleGap: 0,
                                                  onTap: () {
                                                    selectedSpecialistsIds
                                                        .onSelect(
                                                          specialist.id ?? 'a',
                                                        );
                                                    setState(() {});
                                                  },
                                                  title: Text(
                                                    specialist.name,
                                                    style: textTheme.bodyLarge,
                                                  ),
                                                  leading: Checkbox(
                                                    value: isSelected,
                                                    onChanged: (bool? value) {
                                                      if (value != null) {
                                                        selectedSpecialistsIds
                                                            .onSelect(
                                                              specialist.id ??
                                                                  'a',
                                                            );
                                                        setState(() {});
                                                      }
                                                    },
                                                  ),
                                                ),
                                              );
                                            },
                                      ),
                                    ), // Buttons
                                    SafeArea(
                                      top: false,
                                      child: Row(
                                        children: <Widget>[
                                          // Apply button
                                          Expanded(
                                            flex: 4,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                appRouter.maybePop();
                                                updateFilter(
                                                  context,
                                                  state.filterData.copyWith(
                                                    specialistsIds:
                                                        selectedSpecialistsIds,
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                LocaleKeys.show_results.tr(),
                                              ),
                                            ),
                                          ),
                                          kHorizontalSpace,

                                          // Reset button
                                          Expanded(
                                            flex: 2,
                                            child: ElevatedButton(
                                              onPressed: () => setState(
                                                () => selectedSpecialistsIds =
                                                    <String>[],
                                              ),
                                              style:
                                                  kElevatedOutlinedButtonTheme,
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment: Alignment.center,
                                                child: Text(
                                                  LocaleKeys.reset.tr(),
                                                  maxLines: 1,
                                                  softWrap: false,
                                                  style: elevatedButtonStyle
                                                      ?.textStyle
                                                      ?.resolve(
                                                        WidgetState.values
                                                            .toSet(),
                                                      )
                                                      ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor500,
                                                      ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                          ),
                        );
                      },
                    ),

                  // Payment method
                  FilterBox(
                    title: LocaleKeys.payment_method.tr(),
                    margin: filterBoxMargin,
                    appliedFiltersCount: state.filterData.paymentMethods.length,
                    onTap: () {
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTags.itemClicked,
                          properties: <String, dynamic>{
                            'item_type': 'purchase_filter',
                            'action': 'open_payment_method',
                          },
                        ),
                      );
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      List<PaymentMethod> selectedPaymentMethods = state
                          .filterData
                          .paymentMethods
                          .toList();

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.payment_method.tr(),
                        height: 500,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (BuildContext setStateContext, setState) =>
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  kGap20,
                                  // Payment methods list
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: PaymentMethod.values.length,
                                      itemBuilder:
                                          (BuildContext context, int i) {
                                            final PaymentMethod paymentMethod =
                                                PaymentMethod.values[i];
                                            final bool isSelected =
                                                selectedPaymentMethods.contains(
                                                  paymentMethod,
                                                );
                                            return Container(
                                              margin: const EdgeInsets.only(
                                                bottom: 16,
                                              ),
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color: isSelected
                                                      ? kPrimaryColor
                                                      : kLighterGrayColor,
                                                  width: 1.5,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: ListTile(
                                                shape: InputBorder.none,
                                                horizontalTitleGap: 0,
                                                onTap: () {
                                                  if (isSelected) {
                                                    selectedPaymentMethods
                                                        .remove(paymentMethod);
                                                  } else {
                                                    selectedPaymentMethods.add(
                                                      paymentMethod,
                                                    );
                                                  }
                                                  setState(() {});
                                                },
                                                title: Text(
                                                  paymentMethod.name.tr(),
                                                  style: textTheme.bodyLarge,
                                                ),
                                                leading: Checkbox(
                                                  value: isSelected,
                                                  onChanged: (bool? value) {
                                                    if (value != null) {
                                                      if (value) {
                                                        selectedPaymentMethods
                                                            .add(paymentMethod);
                                                      } else {
                                                        selectedPaymentMethods
                                                            .remove(
                                                              paymentMethod,
                                                            );
                                                      }
                                                      setState(() {});
                                                    }
                                                  },
                                                ),
                                              ),
                                            );
                                          },
                                    ),
                                  ), // Buttons
                                  SafeArea(
                                    top: false,
                                    child: Row(
                                      children: <Widget>[
                                        // Apply button
                                        Expanded(
                                          flex: 4,
                                          child: ElevatedButton(
                                            onPressed: () {
                                              appRouter.maybePop();
                                              updateFilter(
                                                context,
                                                state.filterData.copyWith(
                                                  paymentMethods:
                                                      selectedPaymentMethods,
                                                ),
                                              );
                                            },
                                            child: Text(
                                              LocaleKeys.show_results.tr(),
                                            ),
                                          ),
                                        ),
                                        kHorizontalSpace,

                                        // Reset button
                                        Expanded(
                                          flex: 2,
                                          child: ElevatedButton(
                                            onPressed: () => setState(
                                              () => selectedPaymentMethods =
                                                  <PaymentMethod>[],
                                            ),
                                            style: kElevatedOutlinedButtonTheme,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.center,
                                              child: Text(
                                                LocaleKeys.reset.tr(),
                                                maxLines: 1,
                                                softWrap: false,
                                                style: elevatedButtonStyle
                                                    ?.textStyle
                                                    ?.resolve(
                                                      WidgetState.values
                                                          .toSet(),
                                                    )
                                                    ?.copyWith(
                                                      color: kDarkWhiteColor500,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
*/
