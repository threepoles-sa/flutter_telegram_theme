part of '../purchases_management_view.dart';

class FilterSection extends StatelessWidget {
  final String currency;
  final EasyRefreshController easyRefreshController;
  final ScrollController scrollController;
  final TextEditingController selectedYear;
  final User user;
  final bool Function({FunctionAction action}) isFunctionActionAccessible;

  const FilterSection({
    required this.easyRefreshController,
    required this.scrollController,
    required this.selectedYear,
    required this.user,
    required this.isFunctionActionAccessible,
    required this.currency,
    super.key,
  });

  void updateFilter(BuildContext context, PurchaseDataFilter filterData) {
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
        buildWhen: (
          PurchasesManagementState previous,
          PurchasesManagementState current,
        ) =>
            previous.filterData != current.filterData ||
            previous.specialists != current.specialists,
        builder: (
          BuildContext context,
          PurchasesManagementState state,
        ) =>
            Row(
          children: <Widget>[
            // Clear all filters// It will clear all filters and refresh the reservations list.
            // It will show with animation only if there is at least one filter applied.

            // It will clear all filters and refresh the reservations list.
            // It will show with animation only if there is at least one filter applied.
            AnimatedSlidingSwitcher(
              key: const ValueKey<String>('clear_all_filters'),
              duration: kAnimationDuration,
              slideDirection:
                  context.isRtl ? AxisDirection.left : AxisDirection.right,
              child: state.filterData.statuses.isEmpty &&
                      state.filterData.paymentMethods.isEmpty &&
                      state.filterData.specialistsIds.isEmpty &&
                      state.filterData.servicesIds.isEmpty &&
                      state.filterData.servicesPackageIds.isEmpty &&
                      state.filterData.categories.isEmpty &&
                      state.filterData.statuses.isEmpty &&
                      state.filterData.startDate == null &&
                      state.filterData.endDate == null
                  ? const SizedBox(
                      key: ValueKey<bool>(false),
                      width: 0,
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: kContainerDecoration.copyWith(
                        color: kWhiteColor,
                        border: Border.all(
                          color: kWhiteColor200,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: GestureDetector(
                        onTap: () {
                          updateFilter(
                            context,
                            PurchaseDataFilter(
                              sortBy: SortBy.newest,
                              specialistsIds: user.role.isSpecialist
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
                    title: state.filterData.sortBy?.name.tr() ??
                        LocaleKeys.sort.tr(),
                    margin: filterBoxMargin,
                    isEnabled: state.filterData.sortBy != null,
                    onTap: () {
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      SortBy? sortBy = state.filterData.sortBy;

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.sort_by.tr(),
                        height: 400,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (
                            BuildContext setStateContext,
                            setState,
                          ) =>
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
                              RadioListTile<SortBy>(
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

                              // Oldest
                              RadioListTile<SortBy>(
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

                              // High price
                              RadioListTile<SortBy>(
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

                              // Low price
                              RadioListTile<SortBy>(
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

                              const Spacer(),

                              Row(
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
                                      child: Text(
                                        LocaleKeys.reset.tr(),
                                        style: elevatedButtonStyle?.textStyle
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
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Date
                  FilterBox(
                    title: state.filterData.startDate != null
                        ? LocaleKeys.custom.tr()
                        : LocaleKeys.date.tr(),
                    margin: filterBoxMargin,
                    isEnabled: state.filterData.startDate != null,
                    onTap: () {
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      PickerDateRange? dateRange = PickerDateRange(
                        state.filterData.startDate,
                        state.filterData.endDate,
                      );
                      final DateRangePickerController dateRangeController =
                          DateRangePickerController();

                      bool isDateFilterFixed =
                          state.filterData.isDateFilterFixed;
                      bool isAllMonthsSelected =
                          state.filterData.isAllMonthsSelected;
                      selectedYear.text =
                          (dateRange.startDate ?? DateTime.now())
                              .year
                              .toString();
                      final PageController pageController = PageController(
                        initialPage: isDateFilterFixed ? 1 : 0,
                      );

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.date.tr(),
                        height: 500,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (
                            BuildContext setStateContext,
                            setState,
                          ) =>
                              Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              kVerticalSpace,

                              // Toggle date range or filter by month
                              Center(
                                child: ToggleButtons(
                                  isSelected: <bool>[
                                    !isDateFilterFixed,
                                    isDateFilterFixed,
                                  ],
                                  onPressed: (int index) {
                                    setState(() {
                                      isDateFilterFixed = index == 1;
                                    });
                                    pageController.animateToPage(
                                      index,
                                      duration: kThemeAnimationDuration,
                                      curve: Curves.easeInOut,
                                    );
                                  },
                                  children: <Widget>[
                                    ToggleOption(
                                      title: LocaleKeys.range.tr(),
                                      isSelected: !isDateFilterFixed,
                                      minWidth: 120,
                                    ),
                                    ToggleOption(
                                      title: LocaleKeys.months.tr(),
                                      isSelected: isDateFilterFixed,
                                      minWidth: 120,
                                    ),
                                  ],
                                ),
                              ),

                              Expanded(
                                child: PageView(
                                  controller: pageController,
                                  physics: const NeverScrollableScrollPhysics(),
                                  children: <Widget>[
                                    // Date range
                                    SizedBox(
                                      height: 480,
                                      child: SfDateRangePicker(
                                        controller: dateRangeController,
                                        selectionMode:
                                            DateRangePickerSelectionMode.range,
                                        view: DateRangePickerView.month,
                                        initialSelectedRange: dateRange,
                                        showActionButtons: false,
                                        toggleDaySelection: true,
                                        showTodayButton: true,
                                        showNavigationArrow: true,
                                        maxDate: DateTime.now(),
                                        headerHeight: 90,
                                        onSubmit: (Object? value) {
                                          if (value is PickerDateRange) {
                                            dateRange = value;
                                          }
                                        },
                                        onSelectionChanged: (
                                          DateRangePickerSelectionChangedArgs
                                              args,
                                        ) =>
                                            args.value is PickerDateRange
                                                ? dateRange = args.value
                                                : null,
                                        headerStyle: DateRangePickerHeaderStyle(
                                          textAlign: TextAlign.center,
                                          textStyle: textTheme.titleLarge,
                                        ),
                                      ),
                                    ),

                                    // Fixed month
                                    Column(
                                      children: <Widget>[
                                        // Year field
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12.0,
                                          ),
                                          child: BorderlessTextField(
                                            controller: selectedYear,
                                            readOnly: true,
                                            suffixWidget: const Icon(
                                              Icons.calendar_today_outlined,
                                              color: kBlackColor,
                                            ),
                                            onTap: () async =>
                                                CustomBottomSheet.show(
                                              setStateContext,
                                              height: 350,
                                              confirmText:
                                                  LocaleKeys.choose.tr(),
                                              onConfirm: (
                                                BuildContext context,
                                              ) {
                                                Navigator.of(
                                                  context,
                                                ).maybePop();
                                              },
                                              widget: (
                                                BuildContext sheetContext,
                                              ) =>
                                                  SfDateRangePicker(
                                                selectionMode:
                                                    DateRangePickerSelectionMode
                                                        .single,
                                                view:
                                                    DateRangePickerView.decade,
                                                confirmText:
                                                    LocaleKeys.choose.tr(),
                                                cancelText:
                                                    LocaleKeys.cancel.tr(),
                                                showActionButtons: false,
                                                initialSelectedDate:
                                                    dateRange?.startDate,
                                                allowViewNavigation: false,
                                                onSelectionChanged: (
                                                  DateRangePickerSelectionChangedArgs?
                                                      dateTimeRange,
                                                ) {
                                                  if (dateTimeRange != null) {
                                                    final int year =
                                                        (dateTimeRange.value
                                                                as DateTime)
                                                            .year;
                                                    selectedYear.text =
                                                        year.toString();
                                                    dateRange = PickerDateRange(
                                                      dateRange?.startDate
                                                          ?.copyWith(
                                                        year: year,
                                                      ),
                                                      dateRange?.endDate
                                                          ?.copyWith(
                                                        year: year,
                                                      ),
                                                    );
                                                    Navigator.of(
                                                      setStateContext,
                                                    ).maybePop();
                                                  }
                                                },
                                                onCancel: () {
                                                  Navigator.of(
                                                    setStateContext,
                                                  ).maybePop();
                                                },
                                                rangeTextStyle:
                                                    textTheme.bodyMedium,
                                                maxDate: DateTime.now(),
                                              ),
                                            ),
                                          ),
                                        ),

                                        // Months selector
                                        // Months
                                        GridView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: 12,
                                          gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 4,
                                            mainAxisSpacing: 1,
                                            crossAxisSpacing: 8,
                                            childAspectRatio: 16 / 9,
                                          ),
                                          itemBuilder: (
                                            BuildContext context,
                                            int index,
                                          ) {
                                            final String month =
                                                DateTimeUtils.months[index];
                                            final bool isCurrentMonth =
                                                DateTime.now().month ==
                                                    index + 1;
                                            final bool isSelected =
                                                dateRange?.startDate?.month ==
                                                        index + 1 &&
                                                    !isAllMonthsSelected;

                                            return GestureDetector(
                                              onTap: () {
                                                dateRange = PickerDateRange(
                                                  DateTime.now().copyWith(
                                                    month: index + 1,
                                                    day: 1,
                                                    year: int.parse(
                                                      selectedYear.text,
                                                    ),
                                                  ),
                                                  DateTime.now().copyWith(
                                                    month: index + 1,
                                                    day: 30,
                                                    year: int.parse(
                                                      selectedYear.text,
                                                    ),
                                                  ),
                                                );

                                                isAllMonthsSelected = false;
                                                setState(() {});
                                              },
                                              child: Center(
                                                child: Container(
                                                  width: double.maxFinite,
                                                  decoration: isSelected
                                                      ? BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            kBorderRadius,
                                                          ),
                                                          color: kPrimaryColor,
                                                          border: Border.all(
                                                            color:
                                                                kPrimaryColor,
                                                          ),
                                                        )
                                                      : BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            kBorderRadius,
                                                          ),
                                                          color: kWhiteColor100,
                                                          border: isCurrentMonth
                                                              ? Border.all(
                                                                  color:
                                                                      kPrimaryColor,
                                                                )
                                                              : null,
                                                        ),
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      vertical: 8.0,
                                                      horizontal: 15,
                                                    ),
                                                    child: Text(
                                                      month.tr(),
                                                      softWrap: false,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: textTheme
                                                          .titleSmall
                                                          ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        color: isSelected
                                                            ? kWhiteColor
                                                            : isCurrentMonth
                                                                ? kPrimaryColor
                                                                : kDarkWhiteColor500,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),

                                        //Select all months option
                                        Center(
                                          child: Container(
                                            decoration: isAllMonthsSelected
                                                ? BoxDecoration(
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                      Radius.circular(
                                                        kBorderRadius,
                                                      ),
                                                    ),
                                                    color: kPrimaryColor,
                                                    border: Border.all(
                                                      color: isAllMonthsSelected
                                                          ? kPrimaryColor
                                                          : kBlackColor
                                                              .withOpacity(
                                                              0.8,
                                                            ),
                                                    ),
                                                  )
                                                : BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      kBorderRadius,
                                                    ),
                                                    color: kWhiteColor100,
                                                  ),
                                            child: GestureDetector(
                                              onTap: () {
                                                final int year = int.parse(
                                                  selectedYear.text,
                                                );
                                                setState(() {
                                                  dateRange = PickerDateRange(
                                                    DateTime(
                                                      year,
                                                      1,
                                                      1,
                                                    ),
                                                    DateTime(
                                                      year,
                                                      12,
                                                      31,
                                                    ),
                                                  );
                                                  isAllMonthsSelected =
                                                      !isAllMonthsSelected;
                                                });
                                              },
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 8.0,
                                                  horizontal: 18,
                                                ),
                                                child: Text(
                                                  LocaleKeys.all_months.tr(),
                                                  style: textTheme.titleSmall
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w500,
                                                    color: isAllMonthsSelected
                                                        ? kWhiteColor
                                                        : kDarkWhiteColor500,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Buttons
                              Row(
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
                                            startDate: dateRange?.startDate,
                                            endDate: dateRange?.endDate,
                                            isDateFilterFixed:
                                                isDateFilterFixed,
                                            isAllMonthsSelected:
                                                isAllMonthsSelected,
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
                                        dateRange = null;
                                        dateRangeController.selectedRange =
                                            null;
                                      }),
                                      style: kElevatedOutlinedButtonTheme,
                                      child: Text(
                                        LocaleKeys.reset.tr(),
                                        style: elevatedButtonStyle?.textStyle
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
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Purchase category
                  FilterBox(
                    title: state.filterData.categories.isNotEmpty
                        ? state.filterData.categories
                            .map(
                              (String category) => category.tr(),
                            )
                            .join(', ')
                        : LocaleKeys.invoice_category.tr(),
                    isEnabled: state.filterData.categories.isNotEmpty,
                    margin: filterBoxMargin,
                    onTap: () {
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      List<String> allCategories =
                          AppStrings.purchaseCategories;
                      List<String> selectedCategories =
                          state.filterData.categories.toList();

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.invoice_category.tr(),
                        height: 500,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (
                            BuildContext setStateContext,
                            setState,
                          ) =>
                              Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              // Specialists list
                              Expanded(
                                child: ListView.builder(
                                  itemCount: allCategories.length,
                                  itemBuilder: (
                                    BuildContext context,
                                    int i,
                                  ) {
                                    final String category = allCategories[i];
                                    final bool isSelected =
                                        selectedCategories.contains(category);
                                    return ListTile(
                                      shape: InputBorder.none,
                                      horizontalTitleGap: 0,
                                      onTap: () {
                                        selectedCategories.onSelect(category);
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
                                            selectedCategories.onSelect(
                                              category,
                                            );
                                            setState(() {});
                                          }
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),

                              // Buttons
                              Row(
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
                                            categories: selectedCategories,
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
                                      child: Text(
                                        LocaleKeys.reset.tr(),
                                        style: elevatedButtonStyle?.textStyle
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
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  // Specialist
                  if (user.role.isNotSpecialist)
                    FilterBox(
                      title: state.filterData.specialistsIds.isNotEmpty
                          ? state.filterData.specialistsIds
                              .map(
                                (String specialistId) => state.specialists
                                    .firstWhere(
                                      (User specialist) =>
                                          specialist.id == specialistId,
                                    )
                                    .name,
                              )
                              .join(', ')
                          : LocaleKeys.specialist.tr(),
                      isEnabled: state.filterData.specialistsIds.isNotEmpty,
                      margin: filterBoxMargin,
                      onTap: () {
                        if (!isFunctionActionAccessible(
                          action: FunctionAction.localAction,
                        )) {
                          return;
                        }
                        List<String> selectedSpecialistsIds =
                            state.filterData.specialistsIds.toList();

                        CustomBottomSheet.show(
                          context,
                          title: LocaleKeys.specialist.tr(),
                          height: 500,
                          widget: (BuildContext sheetContext) =>
                              StatefulBuilder(
                            builder: (
                              BuildContext setStateContext,
                              setState,
                            ) =>
                                Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                // Specialists list
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: state.specialists.length,
                                    itemBuilder: (
                                      BuildContext context,
                                      int i,
                                    ) {
                                      final User specialist =
                                          state.specialists[i];
                                      final bool isSelected =
                                          selectedSpecialistsIds.contains(
                                        specialist.id,
                                      );
                                      return ListTile(
                                        shape: InputBorder.none,
                                        horizontalTitleGap: 0,
                                        onTap: () {
                                          selectedSpecialistsIds.onSelect(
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
                                              selectedSpecialistsIds.onSelect(
                                                specialist.id ?? 'a',
                                              );
                                              setState(() {});
                                            }
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                // Buttons
                                Row(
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
                                        style: kElevatedOutlinedButtonTheme,
                                        child: Text(
                                          LocaleKeys.reset.tr(),
                                          style: elevatedButtonStyle?.textStyle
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
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                  // Payment method
                  FilterBox(
                    title: state.filterData.paymentMethods.isNotEmpty
                        ? state.filterData.paymentMethods
                            .map(
                              (PaymentMethod paymentMethod) =>
                                  paymentMethod.name.tr(),
                            )
                            .join(', ')
                        : LocaleKeys.payment_method.tr(),
                    margin: filterBoxMargin,
                    isEnabled: state.filterData.paymentMethods.isNotEmpty,
                    onTap: () {
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      List<PaymentMethod> selectedPaymentMethods =
                          state.filterData.paymentMethods.toList();

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.payment_method.tr(),
                        height: 300,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (
                            BuildContext setStateContext,
                            setState,
                          ) =>
                              Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              // Payment methods list
                              Expanded(
                                child: ListView.builder(
                                  itemCount: PaymentMethod.values.length,
                                  itemBuilder: (
                                    BuildContext context,
                                    int i,
                                  ) {
                                    final PaymentMethod paymentMethod =
                                        PaymentMethod.values[i];
                                    final bool isSelected =
                                        selectedPaymentMethods.contains(
                                      paymentMethod,
                                    );
                                    return ListTile(
                                      shape: InputBorder.none,
                                      horizontalTitleGap: 0,
                                      onTap: () {
                                        if (isSelected) {
                                          selectedPaymentMethods.remove(
                                            paymentMethod,
                                          );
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
                                              selectedPaymentMethods.add(
                                                paymentMethod,
                                              );
                                            } else {
                                              selectedPaymentMethods.remove(
                                                paymentMethod,
                                              );
                                            }
                                            setState(() {});
                                          }
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ),

                              // Buttons
                              Row(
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
                                      child: Text(
                                        LocaleKeys.reset.tr(),
                                        style: elevatedButtonStyle?.textStyle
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
