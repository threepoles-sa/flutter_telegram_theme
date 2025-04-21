part of '../reservation_management_view.dart';

class FilterSection extends StatelessWidget {
  final ReservationManagementState state;
  final FilterData filterData;
  final String currency;
  final EasyRefreshController easyRefreshController;
  final ScrollController scrollController;
  final User user;
  final bool Function({FunctionAction action}) isFunctionActionAccessible;

  FilterSection({
    required this.state,
    required this.easyRefreshController,
    required this.scrollController,
    required this.user,
    required this.isFunctionActionAccessible,
    required this.currency,
    super.key,
  }) : filterData = state.filterData;

  void updateFilter(BuildContext context, FilterData filterData) {
    context.read<ReservationManagementCubit>().setFilterData(filterData);
    easyRefreshController.callRefresh(
      force: true,
      scrollController: scrollController,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    const EdgeInsetsGeometry filterBoxMargin = EdgeInsets.symmetric(
      horizontal: 4,
    );
    final StackRouter appRouter = context.appRouter;
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;

    return SizedBox(
      height: 60,
      child: Row(
        children: <Widget>[
          // Clear all filters
          // It will clear all filters and refresh the reservations list.
          // It will show with animation only if there is at least one filter applied.
          AnimatedSlidingSwitcher(
            key: const ValueKey<String>('clear_all_filters'),
            duration: kAnimationDuration,
            slideDirection:
                context.isRtl ? AxisDirection.left : AxisDirection.right,
            child: filterData.statuses.isEmpty &&
                    filterData.paymentMethods.isEmpty &&
                    (filterData.specialistsIds.isEmpty ||
                        user.role.isSpecialist) &&
                    filterData.servicesIds.isEmpty &&
                    filterData.servicesPackageIds.isEmpty &&
                    filterData.statuses.isEmpty &&
                    filterData.startDate == null &&
                    filterData.endDate == null
                ? const SizedBox.shrink(
                    key: ValueKey<bool>(false),
                  )
                : Container(
                    key: const ValueKey<bool>(true),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                    ),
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
                        // localFilterData = FilterData(
                        //   sortBy: SortBy.newest,
                        //   specialistsIds: user.role.isSpecialist
                        //       ? <String>[user.id ?? '']
                        //       : <String>[],
                        // );
                        // easyRefreshController.callRefresh(
                        //   force: true,
                        //   scrollController: scrollController,
                        // );
                        updateFilter(
                          context,
                          FilterData(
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
                  title: filterData.sortBy?.name.tr() ?? LocaleKeys.sort.tr(),
                  isEnabled: filterData.sortBy != null,
                  margin: filterBoxMargin,
                  onTap: () {
                    if (!isFunctionActionAccessible(
                      action: FunctionAction.localAction,
                    )) {
                      return;
                    }
                    SortBy? sortBy = filterData.sortBy;

                    CustomBottomSheet.show(
                      context,
                      title: LocaleKeys.sort_by.tr(),
                      height: 400,
                      widget: (
                        BuildContext sheetContext,
                      ) =>
                          StatefulBuilder(
                        builder: (
                          BuildContext statefulContext,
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
                                      updateFilter(
                                        context,
                                        filterData.copyWith(sortBy: sortBy),
                                      );
                                      appRouter.maybePop(true);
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
                                      () => sortBy = SortBy.newest,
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

                // Reservation status
                FilterBox(
                  title: filterData.statuses.isNotBlank
                      ? filterData.statuses
                          .map(
                            (ElementStatus e) => e.name.tr(),
                          )
                          .join(', ')
                      : LocaleKeys.reservation_status.tr(),
                  isEnabled: filterData.statuses.isNotEmpty,
                  margin: filterBoxMargin,
                  onTap: () {
                    if (!isFunctionActionAccessible(
                      action: FunctionAction.localAction,
                    )) {
                      return;
                    }
                    List<ElementStatus> reservationStatus =
                        filterData.statuses.toList();

                    CustomBottomSheet.show(
                      context,
                      title: LocaleKeys.reservation_status.tr(),
                      height: 350,
                      widget: (
                        BuildContext sheetContext,
                      ) =>
                          StatefulBuilder(
                        builder: (
                          BuildContext statefulContext,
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

                            // New or late
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                setState(() {
                                  reservationStatus.onSelect(
                                    ElementStatus.active,
                                  );
                                });
                              },
                              child: ListTile(
                                horizontalTitleGap: 0,
                                shape: InputBorder.none,
                                title: Text(
                                  LocaleKeys.new_word.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                                leading: Checkbox(
                                  value: reservationStatus.contains(
                                    ElementStatus.active,
                                  ),
                                  onChanged: (
                                    bool? value,
                                  ) {
                                    setState(() {
                                      reservationStatus.onSelect(
                                        ElementStatus.active,
                                      );
                                    });
                                  },
                                ),
                              ),
                            ),

                            // Completed
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                reservationStatus.onSelect(
                                  ElementStatus.completed,
                                );
                                setState(() {});
                              },
                              child: ListTile(
                                horizontalTitleGap: 0,
                                shape: InputBorder.none,
                                title: Text(
                                  LocaleKeys.completed.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                                leading: Checkbox(
                                  value: reservationStatus.contains(
                                    ElementStatus.completed,
                                  ),
                                  onChanged: (
                                    bool? value,
                                  ) {
                                    reservationStatus.onSelect(
                                      ElementStatus.completed,
                                    );
                                    setState(() {});
                                  },
                                ),
                              ),
                            ),

                            // Cancelled
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                reservationStatus.onSelect(
                                  ElementStatus.canceled,
                                );
                                setState(() {});
                              },
                              child: ListTile(
                                horizontalTitleGap: 0,
                                shape: InputBorder.none,
                                title: Text(
                                  LocaleKeys.cancelled.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                                leading: Checkbox(
                                  value: reservationStatus.contains(
                                    ElementStatus.canceled,
                                  ),
                                  onChanged: (
                                    bool? value,
                                  ) {
                                    reservationStatus.onSelect(
                                      ElementStatus.canceled,
                                    );
                                    setState(() {});
                                  },
                                ),
                              ),
                            ),
                            const Spacer(),

                            Row(
                              children: <Widget>[
                                // Apply button
                                Expanded(
                                  flex: 4,
                                  child: ElevatedButton(
                                    child: Text(
                                      LocaleKeys.show_results.tr(),
                                    ),
                                    onPressed: () {
                                      appRouter.maybePop();
                                      updateFilter(
                                        context,
                                        filterData.copyWith(
                                          statuses: reservationStatus,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                kHorizontalSpace,

                                // Reset button
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        reservationStatus = <ElementStatus>[];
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

                // Payment method
                FilterBox(
                  title: filterData.paymentMethods.isNotBlank
                      ? filterData.paymentMethods
                          .map(
                            (PaymentMethod e) => e.name.tr(),
                          )
                          .join(', ')
                      : LocaleKeys.payment_method.tr(),
                  margin: filterBoxMargin,
                  isEnabled: filterData.paymentMethods.isNotEmpty,
                  onTap: () {
                    if (!isFunctionActionAccessible(
                      action: FunctionAction.localAction,
                    )) {
                      return;
                    }
                    List<PaymentMethod> selectedPaymentMethods =
                        filterData.paymentMethods.toList();

                    CustomBottomSheet.show(
                      context,
                      title: LocaleKeys.payment_method.tr(),
                      height: 300,
                      widget: (
                        BuildContext sheetContext,
                      ) =>
                          StatefulBuilder(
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
                                      onChanged: (
                                        bool? value,
                                      ) {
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
                                        filterData.copyWith(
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
                                    onPressed: () {
                                      setState(() {
                                        selectedPaymentMethods =
                                            <PaymentMethod>[];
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
                  title: filterData.startDate != null
                      ? LocaleKeys.custom.tr()
                      : LocaleKeys.date.tr(),
                  isEnabled: filterData.startDate != null,
                  margin: filterBoxMargin,
                  onTap: () {
                    if (!isFunctionActionAccessible(
                      action: FunctionAction.localAction,
                    )) {
                      return;
                    }
                    PickerDateRange? dateRange = PickerDateRange(
                      filterData.startDate,
                      filterData.endDate,
                    );
                    final DateRangePickerController dateRangeController =
                        DateRangePickerController();
                    bool isDateFilterFixed = filterData.isDateFilterFixed;
                    bool isAllMonthsSelected = filterData.isAllMonthsSelected;
                    final TextEditingController selectedYear =
                        TextEditingController(
                      text: (dateRange.startDate ?? DateTime.now())
                          .year
                          .toString(),
                    );

                    final PageController pageController = PageController(
                      initialPage: isDateFilterFixed ? 1 : 0,
                    );

                    CustomBottomSheet.show(
                      context,
                      title: LocaleKeys.date.tr(),
                      height: 500,
                      widget: (
                        BuildContext sheetContext,
                      ) =>
                          StatefulBuilder(
                        builder: (
                          BuildContext statefulContext,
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
                                      onSubmit: (
                                        Object? value,
                                      ) {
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
                                            statefulContext,
                                            height: 350,
                                            confirmText: LocaleKeys.choose.tr(),
                                            onConfirm: (
                                              BuildContext context,
                                            ) {
                                              Navigator.of(
                                                context,
                                              ).pop();
                                            },
                                            widget: (
                                              BuildContext sheetContext,
                                            ) =>
                                                SfDateRangePicker(
                                              controller: dateRangeController,
                                              selectionMode:
                                                  DateRangePickerSelectionMode
                                                      .single,
                                              view: DateRangePickerView.decade,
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
                                                    statefulContext,
                                                  ).pop();
                                                }
                                              },
                                              onCancel: () {
                                                Navigator.of(
                                                  statefulContext,
                                                ).pop();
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
                                              DateTime.now().month == index + 1;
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
                                              setState(
                                                () {},
                                              );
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
                                                          color: kPrimaryColor,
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
                                                    textAlign: TextAlign.center,
                                                    style: textTheme.titleSmall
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
                                    child: Text(
                                      LocaleKeys.show_results.tr(),
                                    ),
                                    onPressed: () async {
                                      appRouter.maybePop();

                                      // First, update the local filter data.
                                      updateFilter(
                                        context,
                                        filterData.copyWith(
                                          startDate: dateRange?.startDate,
                                          endDate: dateRange?.endDate,
                                          isDateFilterFixed: isDateFilterFixed,
                                          isAllMonthsSelected:
                                              isAllMonthsSelected,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                kHorizontalSpace,

                                // Reset button
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    onPressed: () => setState(() {
                                      dateRange = null;
                                      dateRangeController.selectedRange = null;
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

                // Specialist (only for supervisor & salon owner)
                if (user.role.isNotSpecialist)
                  FilterBox(
                    title: filterData.specialistsIds.isNotBlank
                        ? filterData.specialistsIds
                            .map(
                              (String e) => state.specialists
                                  .firstWhere(
                                    (User user) => user.id == e,
                                  )
                                  .name,
                            )
                            .join(', ')
                        : LocaleKeys.specialist.tr(),
                    isEnabled: filterData.specialistsIds.isNotEmpty,
                    margin: filterBoxMargin,
                    onTap: () {
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      List<String> selectedSpecialistsIds =
                          filterData.specialistsIds.toList();

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.specialist.tr(),
                        height: 500,
                        widget: (
                          BuildContext sheetContext,
                        ) =>
                            StatefulBuilder(
                          builder: (
                            BuildContext statefulContext,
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
                                        if (isSelected) {
                                          selectedSpecialistsIds.remove(
                                            specialist.id,
                                          );
                                        } else {
                                          selectedSpecialistsIds.add(
                                            specialist.id ?? 'a',
                                          );
                                        }
                                        setState(() {});
                                      },
                                      title: Text(
                                        specialist.name,
                                        style: textTheme.bodyLarge,
                                      ),
                                      leading: Checkbox(
                                        value: isSelected,
                                        onChanged: (
                                          bool? value,
                                        ) {
                                          if (value != null) {
                                            if (value) {
                                              selectedSpecialistsIds.add(
                                                specialist.id ?? 'a',
                                              );
                                            } else {
                                              selectedSpecialistsIds.remove(
                                                specialist.id,
                                              );
                                            }
                                            setState(
                                              () {},
                                            );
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
                                      child: Text(
                                        LocaleKeys.show_results.tr(),
                                      ),
                                      onPressed: () async {
                                        appRouter.maybePop();

                                        // First, update the local filter data.
                                        updateFilter(
                                          context,
                                          filterData.copyWith(
                                            specialistsIds:
                                                selectedSpecialistsIds,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  kHorizontalSpace,

                                  // Reset button
                                  Expanded(
                                    flex: 2,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        setState(() {
                                          selectedSpecialistsIds = <String>[];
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

                // Service/package
                FilterBox(
                  title: LocaleKeys.services_and_packages_slash.tr(),
                  isEnabled: filterData.servicesIds.isNotEmpty ||
                      filterData.servicesPackageIds.isNotEmpty,
                  margin: filterBoxMargin,
                  onTap: () async {
                    if (!isFunctionActionAccessible(
                      action: FunctionAction.localAction,
                    )) {
                      return;
                    }
                    String searchQuery = '';
                    final List<String> selectedService =
                        filterData.servicesIds.toList();
                    final List<String> selectedServicesPackages =
                        filterData.servicesPackageIds.toList();
                    final List<Service> availableServices = state.allServices;
                    final List<ServicesPackage> availableServicesPackages =
                        state.allServicesPackages;

                    final PageController pageController = PageController();
                    int pageIndex = 0;

                    await CustomBottomSheet.show(
                      context,
                      height: size.height * 0.8,
                      title: LocaleKeys.select_service_and_package.tr(),
                      widget: (
                        BuildContext sheetContext,
                      ) =>
                          StatefulBuilder(
                        builder: (
                          BuildContext statefulContext,
                          setState,
                        ) {
                          final List<Service> foundedServices =
                              availableServices.search(searchQuery);
                          final List<ServicesPackage> foundedServicesPackages =
                              availableServicesPackages.search(searchQuery);

                          return Column(
                            children: <Widget>[
                              // Services & packages toggle buttons
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12.0,
                                ),
                                child: LayoutBuilder(
                                  builder: (
                                    BuildContext statefulContext,
                                    BoxConstraints constraints,
                                  ) =>
                                      ToggleButtons(
                                    isSelected: <bool>[
                                      pageIndex == 0,
                                      pageIndex == 1,
                                    ],
                                    constraints: BoxConstraints.expand(
                                      width: constraints.maxWidth * 0.45,
                                    ),
                                    onPressed: (
                                      int selected,
                                    ) {
                                      pageIndex = selected;
                                      searchQuery =
                                          selected == 0 ? '' : searchQuery;
                                      pageController.animateToPage(
                                        selected,
                                        duration: kThemeAnimationDuration,
                                        curve: Curves.easeInOut,
                                      );
                                    },
                                    children: <Widget>[
                                      ToggleOption(
                                        isSelected: pageIndex == 0,
                                        title: LocaleKeys.services.tr(),
                                      ),
                                      ToggleOption(
                                        isSelected: pageIndex == 1,
                                        title:
                                            LocaleKeys.services_packages.tr(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Search bar
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18.0,
                                ),
                                child: BorderlessTextField(
                                  labelWidget: Text(
                                    LocaleKeys.search_by_service_or_package_name
                                        .tr(),
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: kDarkWhiteColor400,
                                      fontSize: 17,
                                    ),
                                  ),
                                  onChanged: (String value) => setState(
                                    () => searchQuery = value,
                                  ),
                                  suffixWidget: const Icon(
                                    Icons.search,
                                    color: kBlackColor,
                                  ),
                                ),
                              ),

                              // Services & packages list
                              Expanded(
                                child: Material(
                                  elevation: 0,
                                  child: PageView(
                                    controller: pageController,
                                    onPageChanged: (
                                      int page,
                                    ) {
                                      setState(() {
                                        pageIndex = page;
                                        searchQuery =
                                            page == 0 ? '' : searchQuery;
                                      });
                                    },
                                    children: <Widget>[
                                      // Services
                                      ListView(
                                        children: <Widget>[
                                          for (Service service
                                              in foundedServices)
                                            ServiceListTile(
                                              currency: currency,
                                              service: service,
                                              isSelected:
                                                  selectedService.contains(
                                                service.id,
                                              ),
                                              onTap: () => setState(
                                                () => selectedService.onSelect(
                                                  service.id,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),

                                      // Services packages
                                      ListView(
                                        children: <Widget>[
                                          for (ServicesPackage servicePackage
                                              in foundedServicesPackages)
                                            ServiceListTile(
                                              currency: currency,
                                              service: servicePackage,
                                              isSelected:
                                                  selectedServicesPackages
                                                      .contains(
                                                servicePackage.id,
                                              ),
                                              onTap: () => setState(
                                                () => selectedServicesPackages
                                                    .onSelect(
                                                  servicePackage.id,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Confirm button
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 18.0,
                                ),
                                child: ElevatedButton(
                                  child: Text(
                                    LocaleKeys.show_results.tr(),
                                  ),
                                  onPressed: () {
                                    appRouter.maybePop();
                                    // First, update the local filter data.
                                    updateFilter(
                                      context,
                                      filterData.copyWith(
                                        servicesIds: selectedService,
                                        servicesPackageIds:
                                            selectedServicesPackages,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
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
