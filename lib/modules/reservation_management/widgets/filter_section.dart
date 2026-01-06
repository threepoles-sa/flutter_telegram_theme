part of '../reservation_management_view.dart';

class FilterSection extends StatelessWidget {
  final ReservationManagementState state;
  final FilterData filterData;
  final String currency;
  final EasyRefreshController easyRefreshController;
  final ScrollController scrollController;
  final User user;
  final bool Function({FunctionAction action}) isFunctionActionAccessible;
  final EventSender? eventSender;
  final ShareekEventTags eventTag;

  FilterSection({
    required this.state,
    required this.easyRefreshController,
    required this.scrollController,
    required this.user,
    required this.isFunctionActionAccessible,
    required this.currency,
    required this.eventTag,
    this.eventSender,
    super.key,
  }) : filterData = state.filterData;

  void updateFilter(BuildContext context, FilterData filterData) {
    context.read<ReservationManagementCubit>().setFilterData(filterData);

    // In month/3-days views we fetch via cubit date-range loading.
    // EasyRefresh is list-view specific and would otherwise fetch the wrong range.
    if (state.viewMode == ReservationViewMode.list) {
      easyRefreshController.callRefresh(
        force: true,
        scrollController: scrollController,
      );
    }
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
            slideDirection: context.isRtl
                ? AxisDirection.left
                : AxisDirection.right,
            child:
                filterData.statuses.isEmpty &&
                    filterData.paymentMethods.isEmpty &&
                    (filterData.specialistsIds.isEmpty ||
                        !PermissionHelper.hasPermission(
                          PermissionKey.viewAllAppointments,
                        )) &&
                    filterData.servicesIds.isEmpty &&
                    filterData.servicesPackageIds.isEmpty &&
                    filterData.statuses.isEmpty &&
                    filterData.startDate == null &&
                    filterData.endDate == null
                ? const SizedBox.shrink(key: ValueKey<bool>(false))
                : Container(
                    key: const ValueKey<bool>(true),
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
                            eventTag.itemClicked,
                            properties: <String, dynamic>{
                              'item_name': 'reservation_filter',
                              'filter_type': 'clear_all_filters',
                            },
                          ),
                        );
                        updateFilter(
                          context,
                          FilterData(
                            sortBy: SortBy.newest,
                            specialistsIds:
                                PermissionHelper.hasPermission(
                                  PermissionKey.viewAllAppointments,
                                )
                                ? <String>[]
                                : <String>[user.id ?? ''],
                          ),
                        );
                      },
                      child: Text(
                        LocaleKeys.clear_all.tr(),
                        style: textTheme.bodyMedium?.copyWith(color: kRedColor),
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
                if (state.viewMode == ReservationViewMode.list)
                  FilterBox(
                    title: filterData.sortBy != null
                        ? filterData.sortBy!.title.tr()
                        : LocaleKeys.sort.tr(),
                    // appliedFiltersCount: filterData.sortBy != null ? 1 : 0,
                    isEnabled: filterData.sortBy != null,
                    margin: filterBoxMargin,
                    onTap: () {
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTag.itemClicked,
                          properties: <String, dynamic>{
                            'item_name': 'reservation_filter',
                            'filter_type': 'sort_by',
                          },
                        ),
                      );
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      SortBy? sortBy = filterData.sortBy;

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.sort_by.tr(),
                        height: 450,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (BuildContext statefulContext, setState) =>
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
                                              updateFilter(
                                                context,
                                                filterData.copyWith(
                                                  sortBy: sortBy,
                                                ),
                                              );
                                              appRouter.maybePop(true);
                                            },
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.center,
                                              child: Text(
                                                LocaleKeys.show_results.tr(),
                                                maxLines: 1,
                                                softWrap: false,
                                              ),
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

                // Date (hidden when any calendar view is active)
                if (state.viewMode == ReservationViewMode.list)
                  FilterBox(
                    title: LocaleKeys.date.tr(),
                    isEnabled:
                        filterData.startDate != null ||
                        filterData.endDate != null,
                    margin: filterBoxMargin,
                    onTap: () {
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTag.itemClicked,
                          properties: <String, dynamic>{
                            'item_name': 'reservation_filter',
                            'filter_type': 'date',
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

                // Reservation status
                FilterBox(
                  title: LocaleKeys.reservation_status.tr(),
                  appliedFiltersCount: filterData.statuses.length,
                  margin: filterBoxMargin,
                  onTap: () {
                    eventSender?.addEvent(
                      AnalyticsEvent(
                        eventTag.itemClicked,
                        properties: <String, dynamic>{
                          'item_name': 'reservation_filter',
                          'filter_type': 'reservation_status',
                        },
                      ),
                    );
                    if (!isFunctionActionAccessible(
                      action: FunctionAction.localAction,
                    )) {
                      return;
                    }
                    List<ElementStatus> reservationStatus = filterData.statuses
                        .toList();

                    CustomBottomSheet.show(
                      context,
                      title: LocaleKeys.reservation_status.tr(),
                      height: 400,
                      widget: (BuildContext sheetContext) => StatefulBuilder(
                        builder: (BuildContext statefulContext, setState) =>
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
                                Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color:
                                          reservationStatus.contains(
                                            ElementStatus.active,
                                          )
                                          ? kPrimaryColor
                                          : kLighterGrayColor,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: GestureDetector(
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
                                        LocaleKeys.uncompleted.tr(),
                                        style: textTheme.bodyLarge,
                                      ),
                                      leading: Checkbox(
                                        value: reservationStatus.contains(
                                          ElementStatus.active,
                                        ),
                                        onChanged: (bool? value) {
                                          setState(() {
                                            reservationStatus.onSelect(
                                              ElementStatus.active,
                                            );
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                ),

                                // Completed
                                Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color:
                                          reservationStatus.contains(
                                            ElementStatus.completed,
                                          )
                                          ? kPrimaryColor
                                          : kLighterGrayColor,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: GestureDetector(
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
                                        onChanged: (bool? value) {
                                          reservationStatus.onSelect(
                                            ElementStatus.completed,
                                          );
                                          setState(() {});
                                        },
                                      ),
                                    ),
                                  ),
                                ),

                                // Cancelled
                                Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color:
                                          reservationStatus.contains(
                                            ElementStatus.canceled,
                                          )
                                          ? kPrimaryColor
                                          : kLighterGrayColor,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: GestureDetector(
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
                                        onChanged: (bool? value) {
                                          reservationStatus.onSelect(
                                            ElementStatus.canceled,
                                          );
                                          setState(() {});
                                        },
                                      ),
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
                                              reservationStatus =
                                                  <ElementStatus>[];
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
                                                    WidgetState.values.toSet(),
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

                // Payment method
                FilterBox(
                  title: LocaleKeys.payment_method.tr(),
                  appliedFiltersCount: filterData.paymentMethods.length,
                  margin: filterBoxMargin,
                  onTap: () {
                    eventSender?.addEvent(
                      AnalyticsEvent(
                        eventTag.itemClicked,
                        properties: <String, dynamic>{
                          'item_name': 'reservation_filter',
                          'filter_type': 'payment_method',
                        },
                      ),
                    );
                    if (!isFunctionActionAccessible(
                      action: FunctionAction.localAction,
                    )) {
                      return;
                    }
                    List<PaymentMethod> selectedPaymentMethods = filterData
                        .paymentMethods
                        .toList();

                    CustomBottomSheet.show(
                      context,
                      title: LocaleKeys.payment_method.tr(),
                      height: 350,
                      widget: (BuildContext sheetContext) => StatefulBuilder(
                        builder: (BuildContext setStateContext, setState) =>
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                kGap15,
                                // Payment methods list
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: PaymentMethod.values.length,
                                    itemBuilder: (BuildContext context, int i) {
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
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: ListTile(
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
                                        ),
                                      );
                                    },
                                  ),
                                ),

                                // Buttons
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
                                                    WidgetState.values.toSet(),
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

                // Specialist (only for users with viewAllAppointments permission)
                if (PermissionHelper.hasPermission(
                  PermissionKey.viewAllAppointments,
                ))
                  FilterBox(
                    title: LocaleKeys.specialist.tr(),
                    appliedFiltersCount: filterData.specialistsIds.length,
                    margin: filterBoxMargin,
                    onTap: () {
                      eventSender?.addEvent(
                        AnalyticsEvent(
                          eventTag.itemClicked,
                          properties: <String, dynamic>{
                            'item_name': 'reservation_filter',
                            'filter_type': 'specialist',
                          },
                        ),
                      );
                      if (!isFunctionActionAccessible(
                        action: FunctionAction.localAction,
                      )) {
                        return;
                      }
                      final List<User> specialists = state.specialists
                          .where(
                            (User specialist) =>
                                !specialist.roles.any((r) => r.isAdmin),
                          )
                          .toList();
                      List<String> selectedSpecialistsIds = filterData
                          .specialistsIds
                          .toList();

                      CustomBottomSheet.show(
                        context,
                        title: LocaleKeys.specialist.tr(),
                        height: 500,
                        widget: (BuildContext sheetContext) => StatefulBuilder(
                          builder: (BuildContext statefulContext, setState) =>
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  kGap15,
                                  // Specialists list
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: specialists.length,
                                      itemBuilder:
                                          (BuildContext context, int i) {
                                            final User specialist =
                                                specialists[i];
                                            final bool isSelected =
                                                selectedSpecialistsIds.contains(
                                                  specialist.id,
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
                                                    selectedSpecialistsIds
                                                        .remove(specialist.id);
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
                                                  onChanged: (bool? value) {
                                                    if (value != null) {
                                                      if (value) {
                                                        selectedSpecialistsIds
                                                            .add(
                                                              specialist.id ??
                                                                  'a',
                                                            );
                                                      } else {
                                                        selectedSpecialistsIds
                                                            .remove(
                                                              specialist.id,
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
                                                selectedSpecialistsIds =
                                                    <String>[];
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

                // Service/package
                FilterBox(
                  title: LocaleKeys.services_and_packages_slash.tr(),
                  appliedFiltersCount:
                      filterData.servicesIds.length +
                      filterData.servicesPackageIds.length,
                  margin: filterBoxMargin,
                  onTap: () async {
                    eventSender?.addEvent(
                      AnalyticsEvent(
                        eventTag.itemClicked,
                        properties: <String, dynamic>{
                          'item_name': 'reservation_filter',
                          'filter_type': 'services_and_packages',
                        },
                      ),
                    );
                    if (!isFunctionActionAccessible(
                      action: FunctionAction.localAction,
                    )) {
                      return;
                    }
                    String searchQuery = '';
                    final List<String> selectedService = filterData.servicesIds
                        .toList();
                    final List<String> selectedServicesPackages = filterData
                        .servicesPackageIds
                        .toList();
                    final List<Service> availableServices = state.allServices;
                    final List<ServicesPackage> availableServicesPackages =
                        state.allServicesPackages;

                    final PageController pageController = PageController();
                    int pageIndex = 0;

                    await CustomBottomSheet.show(
                      context,
                      height: size.height * 0.8,
                      title: LocaleKeys.select_service_and_package.tr(),
                      widget: (BuildContext sheetContext) => StatefulBuilder(
                        builder: (BuildContext statefulContext, setState) {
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
                                  builder:
                                      (
                                        BuildContext statefulContext,
                                        BoxConstraints constraints,
                                      ) => ToggleButtons(
                                        isSelected: <bool>[
                                          pageIndex == 0,
                                          pageIndex == 1,
                                        ],
                                        constraints: BoxConstraints.expand(
                                          width: constraints.maxWidth * 0.45,
                                        ),
                                        onPressed: (int selected) {
                                          pageIndex = selected;
                                          searchQuery = selected == 0
                                              ? ''
                                              : searchQuery;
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
                                            title: LocaleKeys.services_packages
                                                .tr(),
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
                                      color: kBlackColor900,
                                      fontSize: 17,
                                    ),
                                  ),
                                  onChanged: (String value) =>
                                      setState(() => searchQuery = value),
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
                                    onPageChanged: (int page) {
                                      setState(() {
                                        pageIndex = page;
                                        searchQuery = page == 0
                                            ? ''
                                            : searchQuery;
                                      });
                                    },
                                    children: <Widget>[
                                      // Services
                                      ListView.builder(
                                        itemCount: foundedServices.length,
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                              final Service service =
                                                  foundedServices[index];
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 8.0,
                                                    ),
                                                child: ServiceListTile(
                                                  currency: currency,
                                                  service: service,
                                                  isSelected: selectedService
                                                      .contains(service.id),

                                                  onTap: () => setState(
                                                    () => selectedService
                                                        .onSelect(service.id),
                                                  ),
                                                ),
                                              );
                                            },
                                      ),

                                      // Services packages
                                      ListView.builder(
                                        itemCount:
                                            foundedServicesPackages.length,
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                              final ServicesPackage
                                              servicePackage =
                                                  foundedServicesPackages[index];
                                              return Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 8.0,
                                                    ),
                                                child: ServiceListTile(
                                                  currency: currency,
                                                  service: servicePackage,
                                                  isSelected:
                                                      selectedServicesPackages
                                                          .contains(
                                                            servicePackage.id,
                                                          ),
                                                  onTap: () => setState(
                                                    () =>
                                                        selectedServicesPackages
                                                            .onSelect(
                                                              servicePackage.id,
                                                            ),
                                                  ),
                                                ),
                                              );
                                            },
                                      ),
                                    ],
                                  ),
                                ),
                              ), // Confirm button
                              SafeArea(
                                top: false,
                                child: Row(
                                  spacing: 20,
                                  children: <Widget>[
                                    Expanded(
                                      flex: 4,
                                      child: ElevatedButton(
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
                                        child: Text(
                                          LocaleKeys.show_results.tr(),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(() {
                                            selectedService.clear();
                                            selectedServicesPackages.clear();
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
                                            style: textTheme.bodyLarge,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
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
