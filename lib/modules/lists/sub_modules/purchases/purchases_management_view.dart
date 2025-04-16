import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/purchase_data_filter.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/repositories/purchase_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/cubit/purchases_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:three_poles_core_app/helper/date_time_utils.dart';

import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/purchase_card.dart';
import 'package:salon_template/widgets/reservation_purchase_shimmer_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

@RoutePage()
class PurchasesManagementView extends StatefulWidget {
  const PurchasesManagementView({super.key});

  @override
  State<PurchasesManagementView> createState() =>
      _PurchasesManagementViewState();
}

class _PurchasesManagementViewState extends State<PurchasesManagementView> {
  final TextEditingController selectedYear = TextEditingController();
  final AppServices appServices = GetIt.I<AppServices>();
  final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
  late Salon salon;
  late User user;
  final EdgeInsetsGeometry filterBoxMargin =
      const EdgeInsets.symmetric(horizontal: 4);
  final ScrollController scrollController = ScrollController();
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  PurchaseDataFilter? localFilterData;

  @override
  void initState() {
    super.initState();
    salon = appServices.salon!;
    user = appServices.user!;
  }

  @override
  void dispose() {
    selectedYear.dispose();
    super.dispose();
  }

  bool isFunctionActionAccessible({
    FunctionAction action = FunctionAction.other,
  }) =>
      appServices.isFunctionAccessible(
        action: action,
        showSheet: true,
        context: context,
      );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    final StackRouter appRouter = context.router;
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.purchases.tr()),
        ),
        body: BlocProvider<PurchasesManagementCubit>(
          create: (BuildContext context) => PurchasesManagementCubit(
            PurchasesRepository(
              apiBaseHelper: apiBaseHelper,
              salonId: salon.id ?? '0',
              userId: user.id ?? '0',
            ),
            UserRepository(
              apiBaseHelper: apiBaseHelper,
              salonId: salon.id ?? '0',
              userId: user.id ?? '0',
            ),
            appServices.appSettingsCache,
            user,
            isDemoMode: salon.status.isDemo,
          ),
          child: Column(
            children: <Widget>[
              // Filter
              SizedBox(
                height: 60,
                child: BlocBuilder<PurchasesManagementCubit,
                    PurchasesManagementState>(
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
                      // Clear all filters
                      // It will clear all filters and refresh the reservations list.
                      // It will show with animation only if there is at least one filter applied.
                      AnimatedContainer(
                        key: const ValueKey<String>('clear_all_filters'),
                        duration: const Duration(seconds: 3),
                        // layoutBuilder: (
                        //   Widget? currentChild,
                        //   List<Widget> previousChildren,
                        // ) =>
                        //     SlideTransition(
                        //   position: Tween<Offset>(
                        //     begin: const Offset(0, 1),
                        //     end: Offset.zero,
                        //   ).animate(CurvedAnimation(
                        //     parent: const AlwaysStoppedAnimation(1),
                        //     curve: Curves.easeInOut,
                        //   )),
                        //   child: currentChild,
                        // ),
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
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 8),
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
                                    localFilterData = PurchaseDataFilter(
                                      sortBy: SortBy.oldest,
                                      specialistsIds: user.role.isSpecialist
                                          ? <String>[user.id ?? '']
                                          : <String>[],
                                    );
                                    easyRefreshController.callRefresh(
                                      force: true,
                                      scrollController: scrollController,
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
                                  widget: (BuildContext sheetContext) =>
                                      StatefulBuilder(
                                    builder: (
                                      BuildContext setStateContext,
                                      setState,
                                    ) =>
                                        Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys.sort_purchases_by.tr(),
                                          style:
                                              textTheme.titleMedium?.copyWith(
                                            color: kDarkWhiteColor500,
                                          ),
                                        ),
                                        kVerticalSpace,

                                        // Oldest
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () {
                                            sortBy = sortBy == null ||
                                                    !sortBy!.isOldest
                                                ? SortBy.oldest
                                                : null;
                                            setState(() {});
                                          },
                                          child: ListTile(
                                            horizontalTitleGap: 0,
                                            shape: InputBorder.none,
                                            title: Text(
                                              LocaleKeys.oldest.tr(),
                                              style: textTheme.bodyLarge,
                                            ),
                                            leading: Checkbox(
                                              value: sortBy?.isOldest ?? false,
                                              onChanged: (bool? value) {
                                                sortBy = (value ?? false)
                                                    ? SortBy.oldest
                                                    : null;
                                                setState(() {});
                                              },
                                            ),
                                          ),
                                        ),

                                        // Newer
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () {
                                            sortBy = sortBy == null ||
                                                    !sortBy!.isNewest
                                                ? SortBy.newest
                                                : null;
                                            setState(() {});
                                          },
                                          child: ListTile(
                                            horizontalTitleGap: 0,
                                            shape: InputBorder.none,
                                            title: Text(
                                              LocaleKeys.newest.tr(),
                                              style: textTheme.bodyLarge,
                                            ),
                                            leading: Checkbox(
                                              value: sortBy?.isNewest ?? false,
                                              onChanged: (bool? value) {
                                                sortBy = (value ?? false)
                                                    ? SortBy.newest
                                                    : null;
                                                setState(() {});
                                              },
                                            ),
                                          ),
                                        ),

                                        // High price
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () {
                                            sortBy = sortBy == null ||
                                                    !sortBy!.isHighest
                                                ? SortBy.highest
                                                : null;
                                            setState(() {});
                                          },
                                          child: ListTile(
                                            horizontalTitleGap: 0,
                                            shape: InputBorder.none,
                                            title: Text(
                                              LocaleKeys.the_highest_cost.tr(),
                                              style: textTheme.bodyLarge,
                                            ),
                                            leading: Checkbox(
                                              value: sortBy?.isHighest ?? false,
                                              onChanged: (bool? value) {
                                                sortBy = (value ?? false)
                                                    ? SortBy.highest
                                                    : null;
                                                setState(() {});
                                              },
                                            ),
                                          ),
                                        ),

                                        // Low price
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () {
                                            sortBy = sortBy == null ||
                                                    !sortBy!.isLowest
                                                ? SortBy.lowest
                                                : null;
                                            setState(() {});
                                          },
                                          child: ListTile(
                                            horizontalTitleGap: 0,
                                            shape: InputBorder.none,
                                            title: Text(
                                              LocaleKeys.the_lowest_cost.tr(),
                                              style: textTheme.bodyLarge,
                                            ),
                                            leading: Checkbox(
                                              value: sortBy?.isLowest ?? false,
                                              onChanged: (bool? value) {
                                                sortBy = (value ?? false)
                                                    ? SortBy.lowest
                                                    : null;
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
                                                onPressed: () {
                                                  appRouter.maybePop();
                                                  context
                                                      .read<
                                                          PurchasesManagementCubit>()
                                                      .resortPurchases(
                                                        sortBy: sortBy,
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
                                                style:
                                                    kElevatedOutlinedButtonTheme,
                                                child: Text(
                                                  LocaleKeys.reset.tr(),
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
                                final DateRangePickerController
                                    dateRangeController =
                                    DateRangePickerController();

                                bool isDateFilterFixed =
                                    state.filterData.isDateFilterFixed;
                                bool isAllMonthsSelected =
                                    state.filterData.isAllMonthsSelected;
                                selectedYear.text =
                                    (dateRange.startDate ?? DateTime.now())
                                        .year
                                        .toString();
                                final PageController pageController =
                                    PageController(
                                  initialPage: isDateFilterFixed ? 1 : 0,
                                );

                                CustomBottomSheet.show(
                                  context,
                                  title: LocaleKeys.date.tr(),
                                  height: 500,
                                  widget: (BuildContext sheetContext) =>
                                      StatefulBuilder(
                                    builder: (
                                      BuildContext setStateContext,
                                      setState,
                                    ) =>
                                        Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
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
                                                duration:
                                                    kThemeAnimationDuration,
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
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            children: <Widget>[
                                              // Date range
                                              SizedBox(
                                                height: 480,
                                                child: SfDateRangePicker(
                                                  controller:
                                                      dateRangeController,
                                                  selectionMode:
                                                      DateRangePickerSelectionMode
                                                          .range,
                                                  view:
                                                      DateRangePickerView.month,
                                                  initialSelectedRange:
                                                      dateRange,
                                                  showActionButtons: false,
                                                  toggleDaySelection: true,
                                                  showTodayButton: true,
                                                  showNavigationArrow: true,
                                                  maxDate: DateTime.now(),
                                                  headerHeight: 90,
                                                  onSubmit: (Object? value) {
                                                    if (value
                                                        is PickerDateRange) {
                                                      dateRange = value;
                                                    }
                                                  },
                                                  onSelectionChanged: (
                                                    DateRangePickerSelectionChangedArgs
                                                        args,
                                                  ) =>
                                                      args.value
                                                              is PickerDateRange
                                                          ? dateRange =
                                                              args.value
                                                          : null,
                                                  headerStyle:
                                                      DateRangePickerHeaderStyle(
                                                    textAlign: TextAlign.center,
                                                    textStyle:
                                                        textTheme.titleLarge,
                                                  ),
                                                ),
                                              ),

                                              // Fixed month
                                              Column(
                                                children: <Widget>[
                                                  // Year field
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      vertical: 12.0,
                                                    ),
                                                    child: BorderlessTextField(
                                                      controller: selectedYear,
                                                      readOnly: true,
                                                      suffixWidget: const Icon(
                                                        Icons
                                                            .calendar_today_outlined,
                                                        color: kBlackColor,
                                                      ),
                                                      onTap: () async =>
                                                          CustomBottomSheet
                                                              .show(
                                                        setStateContext,
                                                        height: 350,
                                                        confirmText: LocaleKeys
                                                            .choose
                                                            .tr(),
                                                        onConfirm: (
                                                          BuildContext context,
                                                        ) {
                                                          Navigator.of(
                                                            context,
                                                          ).maybePop();
                                                        },
                                                        widget: (
                                                          BuildContext
                                                              sheetContext,
                                                        ) =>
                                                            SfDateRangePicker(
                                                          selectionMode:
                                                              DateRangePickerSelectionMode
                                                                  .single,
                                                          view:
                                                              DateRangePickerView
                                                                  .decade,
                                                          confirmText:
                                                              LocaleKeys.choose
                                                                  .tr(),
                                                          cancelText: LocaleKeys
                                                              .cancel
                                                              .tr(),
                                                          showActionButtons:
                                                              false,
                                                          initialSelectedDate:
                                                              dateRange
                                                                  ?.startDate,
                                                          allowViewNavigation:
                                                              false,
                                                          onSelectionChanged: (
                                                            DateRangePickerSelectionChangedArgs?
                                                                dateTimeRange,
                                                          ) {
                                                            if (dateTimeRange !=
                                                                null) {
                                                              final int year =
                                                                  (dateTimeRange
                                                                              .value
                                                                          as DateTime)
                                                                      .year;
                                                              selectedYear
                                                                      .text =
                                                                  year.toString();
                                                              dateRange =
                                                                  PickerDateRange(
                                                                dateRange
                                                                    ?.startDate
                                                                    ?.copyWith(
                                                                  year: year,
                                                                ),
                                                                dateRange
                                                                    ?.endDate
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
                                                              textTheme
                                                                  .bodyMedium,
                                                          maxDate:
                                                              DateTime.now(),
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
                                                          DateTimeUtils
                                                              .months[index];
                                                      final bool
                                                          isCurrentMonth =
                                                          DateTime.now()
                                                                  .month ==
                                                              index + 1;
                                                      final bool isSelected =
                                                          dateRange?.startDate
                                                                      ?.month ==
                                                                  index + 1 &&
                                                              !isAllMonthsSelected;

                                                      return GestureDetector(
                                                        onTap: () {
                                                          dateRange =
                                                              PickerDateRange(
                                                            DateTime.now()
                                                                .copyWith(
                                                              month: index + 1,
                                                              day: 1,
                                                              year: int.parse(
                                                                selectedYear
                                                                    .text,
                                                              ),
                                                            ),
                                                            DateTime.now()
                                                                .copyWith(
                                                              month: index + 1,
                                                              day: 30,
                                                              year: int.parse(
                                                                selectedYear
                                                                    .text,
                                                              ),
                                                            ),
                                                          );

                                                          isAllMonthsSelected =
                                                              false;
                                                          setState(() {});
                                                        },
                                                        child: Center(
                                                          child: Container(
                                                            width: double
                                                                .maxFinite,
                                                            decoration: isSelected
                                                                ? BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                      kBorderRadius,
                                                                    ),
                                                                    color:
                                                                        kPrimaryColor,
                                                                    border:
                                                                        Border
                                                                            .all(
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
                                                                    color:
                                                                        kWhiteColor100,
                                                                    border: isCurrentMonth
                                                                        ? Border.all(
                                                                            color:
                                                                                kPrimaryColor,
                                                                          )
                                                                        : null,
                                                                  ),
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                vertical: 8.0,
                                                                horizontal: 15,
                                                              ),
                                                              child: Text(
                                                                month.tr(),
                                                                softWrap: false,
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                style: textTheme
                                                                    .titleSmall
                                                                    ?.copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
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
                                                      decoration:
                                                          isAllMonthsSelected
                                                              ? BoxDecoration(
                                                                  borderRadius:
                                                                      const BorderRadius
                                                                          .all(
                                                                    Radius
                                                                        .circular(
                                                                      kBorderRadius,
                                                                    ),
                                                                  ),
                                                                  color:
                                                                      kPrimaryColor,
                                                                  border: Border
                                                                      .all(
                                                                    color: isAllMonthsSelected
                                                                        ? kPrimaryColor
                                                                        : kBlackColor.withOpacity(
                                                                            0.8,
                                                                          ),
                                                                  ),
                                                                )
                                                              : BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                    kBorderRadius,
                                                                  ),
                                                                  color:
                                                                      kWhiteColor100,
                                                                ),
                                                      child: GestureDetector(
                                                        onTap: () {
                                                          final int year =
                                                              int.parse(
                                                            selectedYear.text,
                                                          );
                                                          setState(() {
                                                            dateRange =
                                                                PickerDateRange(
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
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            vertical: 8.0,
                                                            horizontal: 18,
                                                          ),
                                                          child: Text(
                                                            LocaleKeys
                                                                .all_months
                                                                .tr(),
                                                            style: textTheme
                                                                .titleSmall
                                                                ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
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

                                                  // First, update the local filter data.
                                                  localFilterData =
                                                      state.filterData.copyWith(
                                                    startDate:
                                                        dateRange?.startDate,
                                                    endDate: dateRange?.endDate,
                                                    isDateFilterFixed:
                                                        isDateFilterFixed,
                                                    isAllMonthsSelected:
                                                        isAllMonthsSelected,
                                                  );

                                                  // Then, update the purchases list.
                                                  easyRefreshController
                                                      .callRefresh(
                                                    force: true,
                                                    scrollController:
                                                        scrollController,
                                                    overOffset: 50,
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

                                                  dateRangeController
                                                      .selectedRange = null;
                                                }),
                                                style:
                                                    kElevatedOutlinedButtonTheme,
                                                child: Text(
                                                  LocaleKeys.reset.tr(),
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
                                  widget: (BuildContext sheetContext) =>
                                      StatefulBuilder(
                                    builder: (
                                      BuildContext setStateContext,
                                      setState,
                                    ) =>
                                        Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        // Specialists list
                                        Expanded(
                                          child: ListView.builder(
                                            itemCount: allCategories.length,
                                            itemBuilder: (
                                              BuildContext context,
                                              int i,
                                            ) {
                                              final String category =
                                                  allCategories[i];
                                              final bool isSelected =
                                                  selectedCategories
                                                      .contains(category);
                                              return ListTile(
                                                shape: InputBorder.none,
                                                horizontalTitleGap: 0,
                                                onTap: () {
                                                  selectedCategories
                                                      .onSelect(category);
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
                                                          .onSelect(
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

                                                  // First, update the local filter data.
                                                  localFilterData =
                                                      state.filterData.copyWith(
                                                    categories:
                                                        selectedCategories,
                                                  );

                                                  // Then, update the purchases list.
                                                  easyRefreshController
                                                      .callRefresh(
                                                    force: true,
                                                    scrollController:
                                                        scrollController,
                                                    overOffset: 50,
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
                                                  selectedCategories =
                                                      <String>[];
                                                }),
                                                style:
                                                    kElevatedOutlinedButtonTheme,
                                                child: Text(
                                                  LocaleKeys.reset.tr(),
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
                                title:
                                    state.filterData.specialistsIds.isNotEmpty
                                        ? state.filterData.specialistsIds
                                            .map(
                                              (String specialistId) =>
                                                  state.specialists
                                                      .firstWhere(
                                                        (User specialist) =>
                                                            specialist.id ==
                                                            specialistId,
                                                      )
                                                      .name,
                                            )
                                            .join(', ')
                                        : LocaleKeys.specialist.tr(),
                                isEnabled:
                                    state.filterData.specialistsIds.isNotEmpty,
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          // Specialists list
                                          Expanded(
                                            child: ListView.builder(
                                              itemCount:
                                                  state.specialists.length,
                                              itemBuilder: (
                                                BuildContext context,
                                                int i,
                                              ) {
                                                final User specialist =
                                                    state.specialists[i];
                                                final bool isSelected =
                                                    selectedSpecialistsIds
                                                        .contains(
                                                  specialist.id,
                                                );
                                                return ListTile(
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

                                                    // First, update the local filter data.
                                                    localFilterData = state
                                                        .filterData
                                                        .copyWith(
                                                      specialistsIds:
                                                          selectedSpecialistsIds,
                                                    );

                                                    // Then, update the purchases list.
                                                    easyRefreshController
                                                        .callRefresh(
                                                      force: true,
                                                      scrollController:
                                                          scrollController,
                                                      overOffset: 50,
                                                    );
                                                  },
                                                  child: Text(
                                                    LocaleKeys.show_results
                                                        .tr(),
                                                  ),
                                                ),
                                              ),
                                              kHorizontalSpace,

                                              // Reset button
                                              Expanded(
                                                flex: 2,
                                                child: ElevatedButton(
                                                  onPressed: () => setState(
                                                    () =>
                                                        selectedSpecialistsIds =
                                                            <String>[],
                                                  ),
                                                  style:
                                                      kElevatedOutlinedButtonTheme,
                                                  child: Text(
                                                    LocaleKeys.reset.tr(),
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
                              isEnabled:
                                  state.filterData.paymentMethods.isNotEmpty,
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
                                  widget: (BuildContext sheetContext) =>
                                      StatefulBuilder(
                                    builder: (
                                      BuildContext setStateContext,
                                      setState,
                                    ) =>
                                        Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        // Payment methods list
                                        Expanded(
                                          child: ListView.builder(
                                            itemCount:
                                                PaymentMethod.values.length,
                                            itemBuilder: (
                                              BuildContext context,
                                              int i,
                                            ) {
                                              final PaymentMethod
                                                  paymentMethod =
                                                  PaymentMethod.values[i];
                                              final bool isSelected =
                                                  selectedPaymentMethods
                                                      .contains(
                                                paymentMethod,
                                              );
                                              return ListTile(
                                                shape: InputBorder.none,
                                                horizontalTitleGap: 0,
                                                onTap: () {
                                                  if (isSelected) {
                                                    selectedPaymentMethods
                                                        .remove(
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
                                                        selectedPaymentMethods
                                                            .add(
                                                          paymentMethod,
                                                        );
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

                                                  // First, update the local filter data.
                                                  localFilterData =
                                                      state.filterData.copyWith(
                                                    paymentMethods:
                                                        selectedPaymentMethods,
                                                  );

                                                  // Then, update the purchases list.
                                                  easyRefreshController
                                                      .callRefresh(
                                                    force: true,
                                                    scrollController:
                                                        scrollController,
                                                    overOffset: 50,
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
                                                style:
                                                    kElevatedOutlinedButtonTheme,
                                                child: Text(
                                                  LocaleKeys.reset.tr(),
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
              ),

              // List of purchases
              Expanded(
                child: BlocBuilder<PurchasesManagementCubit,
                    PurchasesManagementState>(
                  buildWhen: (
                    PurchasesManagementState previous,
                    PurchasesManagementState current,
                  ) =>
                      previous.requestStatus != current.requestStatus ||
                      previous.dailyPurchases != current.dailyPurchases,
                  builder: (
                    BuildContext context,
                    PurchasesManagementState state,
                  ) {
                    final Map<String, List<Purchase>> dailyPurchases =
                        state.dailyPurchases;
                    return EasyRefresh.builder(
                      controller: easyRefreshController,
                      refreshOnStart: true,
                      scrollController: scrollController,
                      resetAfterRefresh: true,
                      callRefreshOverOffset: 50,
                      scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                          const BouncingScrollBehavior(),
                      onRefresh: () async => context
                          .read<PurchasesManagementCubit>()
                          .updatePurchases(filterData: localFilterData)
                          .then(
                            (Either<String, void> value) => value.fold(
                              (String message) {
                                context.showErrorSnackBar(
                                  message: message,
                                );
                                // Reset the filter data to the previous state.
                                localFilterData = state.filterData;
                                return IndicatorResult.fail;
                              },
                              (r) => IndicatorResult.success,
                            ),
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
                        textBuilder: (
                          BuildContext context,
                          IndicatorState state,
                          String text,
                        ) =>
                            Padding(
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
                      ),
                      footer: ClassicFooter(
                        position: IndicatorPosition.locator,
                        triggerOffset: 50,
                        messageBuilder: (
                          BuildContext context,
                          IndicatorState state,
                          String? text,
                          DateTime? lastUpdated,
                        ) =>
                            Padding(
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
                                  padding: const EdgeInsets.only(bottom: 5.0),
                                  child: Text(
                                    '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTime()}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: kGrayColor500,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        textBuilder: (
                          BuildContext context,
                          IndicatorState state,
                          String text,
                        ) =>
                            Padding(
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
                      childBuilder: (
                        BuildContext context,
                        ScrollPhysics physics,
                      ) =>
                          CustomScrollView(
                        physics: physics,
                        controller: scrollController,
                        slivers: <Widget>[
                          const HeaderLocator.sliver(
                            clearExtent: false,
                          ),
                          ...dailyPurchases.isEmpty
                              ? <Widget>[
                                  state.requestStatus.isLoading &&
                                          state.purchases.data.isEmpty
                                      ? ResponsiveSliverGridList(
                                          minItemWidth: kMinItemWidthRGL,
                                          maxItemsPerRow: kMaxItemsPerRowRGL,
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
                                              mainAxisSize: MainAxisSize.max,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                // Image
                                                Padding(
                                                  padding: const EdgeInsets.all(
                                                    10.0,
                                                  ),
                                                  child: Image.asset(
                                                    AppStrings.calenderImage,
                                                    width: 130,
                                                  ),
                                                ),

                                                // Title
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 6.0,
                                                  ),
                                                  child: Text(
                                                    LocaleKeys.purchases.tr(),
                                                    style: textTheme
                                                        .headlineLarge
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),

                                                // Subtitle
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 4.0,
                                                  ),
                                                  child: Text(
                                                    LocaleKeys
                                                        .there_no_purchases_currently
                                                        .tr(),
                                                    textAlign: TextAlign.center,
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kGrayColor500,
                                                    ),
                                                  ),
                                                ),

                                                // Button to move to [NewPurchaseView]
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 20.0,
                                                  ),
                                                  child: ElevatedButton(
                                                    onPressed: () async =>
                                                        isFunctionActionAccessible(
                                                      action: FunctionAction
                                                          .addPurchase,
                                                    )
                                                            ? appRouter.push(
                                                                NewPurchaseRoute(
                                                                  onPurchaseAdded:
                                                                      (
                                                                    Purchase
                                                                        purchase,
                                                                  ) {
                                                                    context
                                                                        .read<
                                                                            PurchasesManagementCubit>()
                                                                        .addNewPurchase(
                                                                          purchase,
                                                                        );
                                                                  },
                                                                ),
                                                              )
                                                            : null,
                                                    child: Text(
                                                      LocaleKeys.adding_purchase
                                                          .tr(),
                                                      style: textTheme
                                                          .titleLarge
                                                          ?.copyWith(
                                                        color: kWhiteColor,
                                                        fontWeight:
                                                            FontWeight.w500,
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
                                  for (String dayIndex in dailyPurchases.keys)
                                    SliverStickyHeader.builder(
                                      builder: (
                                        BuildContext context,
                                        SliverStickyHeaderState state,
                                      ) {
                                        final Purchase firstPurchase =
                                            dailyPurchases[dayIndex]!.first;
                                        return Container(
                                          width: size.width,
                                          color: kPrimaryColor100,
                                          padding: const EdgeInsets.all(
                                            14.0,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              // Date
                                              Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  // Day name
                                                  Text(
                                                    firstPurchase.boughtAt
                                                        .getDayName(
                                                      languageCode,
                                                    ),
                                                    style: textTheme.titleMedium
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),

                                                  // Date
                                                  RichText(
                                                    text: TextSpan(
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                        color: kGrayColor500,
                                                      ),
                                                      children: <InlineSpan>[
                                                        // Hijri date
                                                        TextSpan(
                                                          text:
                                                              '${firstPurchase.boughtAt.getHijriDate(
                                                            languageCode,
                                                          )} ${LocaleKeys.hijri.tr()}',
                                                        ),

                                                        // Gregorian date
                                                        TextSpan(
                                                          text:
                                                              ' - ${firstPurchase.boughtAt.formatDate()} ${LocaleKeys.gregorian.tr()}',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              // Numbers of purchases in this day
                                              Text(
                                                '(${dailyPurchases[dayIndex]!.length})',
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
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
                                        verticalGridMargin: kVerticalGridMargin,
                                        horizontalGridMargin:
                                            kHorizontalGridSpacingRGL,
                                        children: List<Widget>.generate(
                                          dailyPurchases[dayIndex]!.length,
                                          (int i) {
                                            final Purchase purchase =
                                                dailyPurchases[dayIndex]![i];
                                            return PurchaseCard(
                                              purchase: purchase,
                                              user: state.specialists
                                                      .where(
                                                        (User element) =>
                                                            purchase
                                                                .beneficiariesIds
                                                                .contains(
                                                          element.id,
                                                        ),
                                                      )
                                                      .firstOrNull ??
                                                  state.specialists
                                                      .firstOrNull ??
                                                  kNullUser,
                                              onTap: () =>
                                                  isFunctionActionAccessible(
                                                action:
                                                    FunctionAction.localAction,
                                              )
                                                      ? context.router.push(
                                                          PurchaseDetailsRoute(
                                                            purchase: purchase,
                                                            createdBy: state
                                                                    .specialists
                                                                    .where(
                                                                      (User element) => purchase
                                                                          .beneficiariesIds
                                                                          .contains(
                                                                        element
                                                                            .id,
                                                                      ),
                                                                    )
                                                                    .firstOrNull ??
                                                                state
                                                                    .specialists
                                                                    .firstOrNull ??
                                                                kNullUser,
                                                            beneficiaries: state
                                                                .specialists,
                                                            onPurchaseUpdated: (
                                                              Purchase
                                                                  updatedPurchase,
                                                            ) =>
                                                                context
                                                                    .read<
                                                                        PurchasesManagementCubit>()
                                                                    .updatePurchase(
                                                                      updatedPurchase,
                                                                    ),
                                                          ),
                                                        )
                                                      : null,
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                ],
                          if (dailyPurchases.isNotEmpty)
                            const FooterLocator.sliver(
                              clearExtent: false,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // New purchase button
              BlocBuilder<PurchasesManagementCubit, PurchasesManagementState>(
                builder: (
                  BuildContext context,
                  PurchasesManagementState state,
                ) =>
                    !state.requestStatus.isLoading &&
                            state.purchases.data.isNotEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(12),
                            child: ElevatedButton(
                              onPressed: () async => isFunctionActionAccessible(
                                action: FunctionAction.addPurchase,
                              )
                                  ? appRouter.push(
                                      NewPurchaseRoute(
                                        onPurchaseAdded: (Purchase purchase) {
                                          context
                                              .read<PurchasesManagementCubit>()
                                              .addNewPurchase(purchase);
                                        },
                                      ),
                                    )
                                  : null,
                              child: Text(
                                LocaleKeys.adding_purchase.tr(),
                                style: textTheme.titleLarge?.copyWith(
                                  color: kWhiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                        : kEmptyWidget,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
