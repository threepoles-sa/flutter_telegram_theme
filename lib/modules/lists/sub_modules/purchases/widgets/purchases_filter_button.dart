import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/cubit/purchases_management_cubit.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/app_choice_chip.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/purchase_data_filter.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class PurchasesFilterButton extends StatelessWidget {
  final int activeCount;
  final VoidCallback? onTap;

  const PurchasesFilterButton({
    required this.activeCount,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool disabled = onTap == null;
    final ThemeData theme = Theme.of(context);
    final ChipThemeData chipTheme = ChipTheme.of(context);

    final Color backgroundColor = disabled
        ? (chipTheme.disabledColor ??
              chipTheme.backgroundColor ??
              Colors.grey.shade300)
        : (chipTheme.backgroundColor ?? Theme.of(context).colorScheme.surface);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Icon(Icons.tune_rounded)),
          ),
          if (activeCount > 0)
            Positioned(
              top: -8,
              left: -8,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  activeCount.toString(),
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 11,
                    height: 0.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PurchasesFiltersSheet {
  const PurchasesFiltersSheet._();

  static void show({
    required BuildContext context,
    required PurchasesManagementState state,
    required EasyRefreshController easyRefreshController,
    required ScrollController scrollController,
    required User user,
  }) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final ButtonStyle? elevatedButtonStyle = theme.elevatedButtonTheme.style;
    final Size size = context.mediaQuery.size;
    final PurchaseDataFilter filterData = state.filterData;

    void updateFilter(PurchaseDataFilter newFilter) {
      context.read<PurchasesManagementCubit>().setFilterData(newFilter);
      easyRefreshController.callRefresh(
        force: true,
        scrollController: scrollController,
      );
    }

    final EdgeInsets sectionBodyPadding = const EdgeInsets.symmetric(
      horizontal: 16,
    );
    int pageIndex = 0;
    SortBy? sortBy = filterData.sortBy;
    List<String> selectedCategories = filterData.categories.toList();
    List<String> selectedSpecialistsIds = filterData.specialistsIds.toList();
    List<PaymentMethod> selectedPaymentMethods = filterData.paymentMethods
        .toList();

    PickerDateRange? dateRange = PickerDateRange(
      filterData.startDate,
      filterData.endDate,
    );
    bool currentIsDateFilterFixed = filterData.isDateFilterFixed;
    bool currentIsAllMonthsSelected = filterData.isAllMonthsSelected;
    final DateRangePickerController dateRangeController =
        DateRangePickerController();
    final TextEditingController selectedYear = TextEditingController(
      text: (dateRange.startDate ?? DateTime.now()).year.toString(),
    );
    final PageController datePageController = PageController(
      initialPage: currentIsDateFilterFixed ? 1 : 0,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          0,
          8,
          0,
          MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
          ),
          child: StatefulBuilder(
            builder:
                (
                  BuildContext statefulContext,
                  void Function(void Function()) setState,
                ) {
                  final List<_GlobalFilterSection>
                  sections = <_GlobalFilterSection>[
                    _GlobalFilterSection(
                      id: LocaleKeys.sort,
                      title: LocaleKeys.sort.tr(),
                      builder: () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _buildSortTile(
                            context: context,
                            label: LocaleKeys.newest.tr(),
                            value: SortBy.newest,
                            groupValue: sortBy,
                            onChanged: (SortBy? value) =>
                                setState(() => sortBy = value),
                          ),
                          _buildSortTile(
                            context: context,
                            label: LocaleKeys.oldest.tr(),
                            value: SortBy.oldest,
                            groupValue: sortBy,
                            onChanged: (SortBy? value) =>
                                setState(() => sortBy = value),
                          ),
                          _buildSortTile(
                            context: context,
                            label: LocaleKeys.the_highest_cost.tr(),
                            value: SortBy.highest,
                            groupValue: sortBy,
                            onChanged: (SortBy? value) =>
                                setState(() => sortBy = value),
                          ),
                          _buildSortTile(
                            context: context,
                            label: LocaleKeys.the_lowest_cost.tr(),
                            value: SortBy.lowest,
                            groupValue: sortBy,
                            onChanged: (SortBy? value) =>
                                setState(() => sortBy = value),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                    _GlobalFilterSection(
                      id: LocaleKeys.date,
                      title: LocaleKeys.date.tr(),
                      builder: () => Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          kVerticalSpace,
                          Center(
                            child: ToggleButtons(
                              isSelected: <bool>[
                                !currentIsDateFilterFixed,
                                currentIsDateFilterFixed,
                              ],
                              onPressed: (int index) {
                                setState(() {
                                  currentIsDateFilterFixed = index == 1;
                                });
                                datePageController.animateToPage(
                                  index,
                                  duration: kThemeAnimationDuration,
                                  curve: Curves.easeInOut,
                                );
                              },
                              children: <Widget>[
                                ToggleOption(
                                  title: LocaleKeys.range.tr().capitalizeFirst,
                                  isSelected: !currentIsDateFilterFixed,
                                  minWidth: 120,
                                ),
                                ToggleOption(
                                  title: LocaleKeys.months.tr().capitalizeFirst,
                                  isSelected: currentIsDateFilterFixed,
                                  minWidth: 120,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 420,
                            child: PageView(
                              controller: datePageController,
                              physics: const NeverScrollableScrollPhysics(),
                              children: <Widget>[
                                SfDateRangePicker(
                                  controller: dateRangeController,
                                  selectionMode:
                                      DateRangePickerSelectionMode.range,
                                  view: DateRangePickerView.month,
                                  initialSelectedRange: dateRange,
                                  showActionButtons: false,
                                  toggleDaySelection: true,
                                  showTodayButton: false,
                                  showNavigationArrow: true,
                                  backgroundColor: kTransparent,
                                  headerHeight: 90,
                                  headerStyle: DateRangePickerHeaderStyle(
                                    textAlign: TextAlign.center,
                                    textStyle: textTheme.titleLarge,
                                    backgroundColor: kTransparent,
                                  ),
                                  maxDate: DateTime.now(),
                                  onSelectionChanged:
                                      (
                                        DateRangePickerSelectionChangedArgs
                                        args,
                                      ) {
                                        if (args.value is PickerDateRange) {
                                          final PickerDateRange picked =
                                              args.value as PickerDateRange;
                                          dateRangeController.selectedRange =
                                              picked;
                                          setState(() => dateRange = picked);
                                        }
                                      },
                                ),
                                Column(
                                  children: <Widget>[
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
                                        onTap: () => _showYearPicker(
                                          statefulContext,
                                          textTheme,
                                          dateRange,
                                          (PickerDateRange? updatedRange) {
                                            setState(() {
                                              final DateTime now =
                                                  DateTime.now();
                                              final int year =
                                                  updatedRange
                                                      ?.startDate
                                                      ?.year ??
                                                  now.year;
                                              selectedYear.text = year
                                                  .toString();
                                              dateRange = PickerDateRange(
                                                (dateRange?.startDate ?? now)
                                                    .copyWith(year: year),
                                                (dateRange?.endDate ?? now)
                                                    .copyWith(year: year),
                                              );
                                            });
                                          },
                                        ),
                                      ),
                                    ),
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
                                      itemBuilder: (BuildContext context, int index) {
                                        final String month =
                                            DateTimeUtils.months[index];
                                        final bool isCurrentMonth =
                                            DateTime.now().month == index + 1;
                                        final bool isSelected =
                                            dateRange?.startDate?.month ==
                                                index + 1 &&
                                            !currentIsAllMonthsSelected;

                                        return GestureDetector(
                                          onTap: () {
                                            final int year = int.parse(
                                              selectedYear.text,
                                            );
                                            final int monthIndex = index + 1;
                                            final DateTime monthStart =
                                                DateTime(year, monthIndex, 1);
                                            final DateTime monthEnd = DateTime(
                                              year,
                                              monthIndex + 1,
                                              1,
                                            ).subtract(const Duration(days: 1));

                                            dateRange = PickerDateRange(
                                              monthStart,
                                              monthEnd,
                                            );

                                            currentIsAllMonthsSelected = false;
                                            setState(() {});
                                          },
                                          child: Center(
                                            child: Container(
                                              width: double.maxFinite,
                                              decoration: isSelected
                                                  ? BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            kBorderRadius,
                                                          ),
                                                      color: kPrimaryColor,
                                                      border: Border.all(
                                                        color: kPrimaryColor,
                                                      ),
                                                    )
                                                  : BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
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
                                                padding:
                                                    const EdgeInsets.symmetric(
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
                                    Center(
                                      child: Container(
                                        decoration: currentIsAllMonthsSelected
                                            ? BoxDecoration(
                                                borderRadius:
                                                    const BorderRadius.all(
                                                      Radius.circular(
                                                        kBorderRadius,
                                                      ),
                                                    ),
                                                color: kPrimaryColor,
                                                border: Border.all(
                                                  color:
                                                      currentIsAllMonthsSelected
                                                      ? kPrimaryColor
                                                      : kBlackColor.withOpacity(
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
                                                DateTime(year, 1, 1),
                                                DateTime(year, 12, 31),
                                              );
                                              currentIsAllMonthsSelected =
                                                  !currentIsAllMonthsSelected;
                                            });
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8.0,
                                              horizontal: 18,
                                            ),
                                            child: Text(
                                              LocaleKeys.all_months.tr(),
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w500,
                                                    color:
                                                        currentIsAllMonthsSelected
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
                        ],
                      ),
                    ),
                    _GlobalFilterSection(
                      id: LocaleKeys.invoice_category,
                      title: LocaleKeys.invoice_category.tr(),
                      builder: () {
                        final List<String> allCategories =
                            AppStrings.purchaseCategories;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            kGap20,
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: allCategories.length,
                              itemBuilder: (BuildContext context, int index) {
                                final String category = allCategories[index];
                                final bool isSelected = selectedCategories
                                    .contains(category);
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected
                                          ? kPrimaryColor
                                          : kLighterGrayColor,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ListTile(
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
                                          selectedCategories.onSelect(category);
                                          setState(() {});
                                        }
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                    if (PermissionHelper.hasPermission(
                      PermissionKey.viewAllPurchases,
                    ))
                      _GlobalFilterSection(
                        id: LocaleKeys.specialist,
                        title: LocaleKeys.specialist.tr(),
                        builder: () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            kGap20,
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: state.specialists.length,
                              itemBuilder: (BuildContext context, int index) {
                                final User specialist =
                                    state.specialists[index];
                                final bool isSelected = selectedSpecialistsIds
                                    .contains(specialist.id);
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected
                                          ? kPrimaryColor
                                          : kLighterGrayColor,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ListTile(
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
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    _GlobalFilterSection(
                      id: LocaleKeys.payment_method,
                      title: LocaleKeys.payment_method.tr(),
                      builder: () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          kGap20,
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: PaymentMethod.values.length,
                            itemBuilder: (BuildContext context, int index) {
                              final PaymentMethod paymentMethod =
                                  PaymentMethod.values[index];
                              final bool isSelected = selectedPaymentMethods
                                  .contains(paymentMethod);
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isSelected
                                        ? kPrimaryColor
                                        : kLighterGrayColor,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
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
                                      selectedPaymentMethods.add(paymentMethod);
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
                        ],
                      ),
                    ),
                  ];

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              LocaleKeys.purchases.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  sortBy = SortBy.newest;
                                  dateRange = null;
                                  dateRangeController.selectedRange = null;
                                  currentIsDateFilterFixed = false;
                                  currentIsAllMonthsSelected = true;
                                  selectedYear.text = DateTime.now().year
                                      .toString();
                                  selectedCategories = <String>[];
                                  selectedPaymentMethods = <PaymentMethod>[];
                                  selectedSpecialistsIds =
                                      PermissionHelper.hasPermission(
                                        PermissionKey.viewAllPurchases,
                                      )
                                      ? <String>[user.id ?? '']
                                      : <String>[];
                                });
                              },
                              child: Text(LocaleKeys.reset.tr()),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: size.height * 0.85,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeInOutCubic,
                            switchOutCurve: Curves.easeInOutCubic,
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                                  final Animation<double> sizeAnimation =
                                      CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeInOutCubic,
                                      );

                                  final Animation<Offset> slideAnimation =
                                      Tween<Offset>(
                                        begin: const Offset(0.0, 0.03),
                                        end: Offset.zero,
                                      ).animate(
                                        CurvedAnimation(
                                          parent: animation,
                                          curve: const Interval(
                                            0.0,
                                            0.8,
                                            curve: Curves.easeOutCubic,
                                          ),
                                        ),
                                      );

                                  return ClipRect(
                                    child: FadeTransition(
                                      opacity: sizeAnimation,
                                      child: SlideTransition(
                                        position: slideAnimation,
                                        child: child,
                                      ),
                                    ),
                                  );
                                },
                            layoutBuilder:
                                (
                                  Widget? currentChild,
                                  List<Widget> previousChildren,
                                ) => SizedBox(
                                  width: double.infinity,
                                  child: AnimatedSize(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOutCubic,
                                    alignment: Alignment.topCenter,
                                    child:
                                        currentChild ?? const SizedBox.shrink(),
                                  ),
                                ),
                            child: SingleChildScrollView(
                              key: ValueKey<String>(sections[pageIndex].id),
                              child: Padding(
                                padding: sectionBodyPadding,
                                child: Column(
                                  spacing: 12,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      sections[pageIndex].title,
                                      style: textTheme.titleSmall?.copyWith(
                                        color: kDarkWhiteColor500,
                                      ),
                                    ),
                                    sections[pageIndex].builder(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      kGap8,
                      SizedBox(
                        height: 48,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: sections.length,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          separatorBuilder: (_, __) => kGap8,
                          itemBuilder: (BuildContext context, int index) {
                            final bool isSelected = pageIndex == index;
                            Widget iconWidget = const SizedBox.shrink();
                            int activeCount = 0;

                            if (sections[index].id == LocaleKeys.date) {
                              iconWidget = const Icon(
                                FluentIcons.calendar_month_24_regular,
                              );

                              final bool hasSelectedRange =
                                  dateRangeController
                                          .selectedRange
                                          ?.startDate !=
                                      null ||
                                  dateRangeController.selectedRange?.endDate !=
                                      null;
                              final bool hasBaselineRange =
                                  dateRange?.startDate != null ||
                                  dateRange?.endDate != null;
                              final bool flagsDiffer =
                                  currentIsDateFilterFixed !=
                                      filterData.isDateFilterFixed ||
                                  currentIsAllMonthsSelected !=
                                      filterData.isAllMonthsSelected;

                              activeCount =
                                  (hasSelectedRange ||
                                      hasBaselineRange ||
                                      flagsDiffer)
                                  ? 1
                                  : 0;
                            } else if (sections[index].id ==
                                LocaleKeys.payment_method) {
                              iconWidget = const Icon(
                                FluentIcons.wallet_24_regular,
                              );
                              activeCount = selectedPaymentMethods.length;
                            } else if (sections[index].id ==
                                LocaleKeys.specialist) {
                              iconWidget = const Icon(
                                FluentIcons.people_audience_32_regular,
                              );
                              activeCount = selectedSpecialistsIds.length;
                            } else if (sections[index].id ==
                                LocaleKeys.invoice_category) {
                              iconWidget = const Icon(
                                FluentIcons.tag_24_regular,
                              );
                              activeCount = selectedCategories.length;
                            } else if (sections[index].id == LocaleKeys.sort) {
                              iconWidget = const Icon(
                                FluentIcons.arrow_sort_24_regular,
                              );
                              activeCount = sortBy != filterData.sortBy ? 1 : 0;
                            } else {
                              iconWidget = const Icon(
                                FluentIcons.filter_24_regular,
                              );
                            }

                            return Stack(
                              clipBehavior: Clip.none,
                              children: <Widget>[
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: AppChoiceChip(
                                    selected: isSelected,
                                    selectedColor: elevatedButtonStyle
                                        ?.backgroundColor
                                        ?.resolve(<MaterialState>{}),
                                    labelColor: isSelected
                                        ? elevatedButtonStyle?.foregroundColor
                                              ?.resolve(<MaterialState>{})
                                        : null,
                                    onSelected: (bool selected) {
                                      if (!selected) return;
                                      setState(() => pageIndex = index);
                                    },
                                    icon: iconWidget,
                                    label: Text(sections[index].title),
                                    hideLabelWhenUnselected: true,
                                  ),
                                ),
                                if (activeCount > 0)
                                  Positioned(
                                    top: -2,
                                    left: -2,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary,
                                        shape: BoxShape.circle,
                                        boxShadow: <BoxShadow>[
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.12,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        activeCount.toString(),
                                        style: TextStyle(
                                          color: colorScheme.onPrimary,
                                          fontSize: 11,
                                          height: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      kGap14,
                      const Divider(height: 1, color: kLighterGrayColor),
                      kGap14,
                      SafeArea(
                        bottom: true,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                            ),
                            onPressed: () {
                              DateTime? newStart =
                                  dateRangeController
                                      .selectedRange
                                      ?.startDate ??
                                  dateRange?.startDate;
                              DateTime? newEnd =
                                  dateRangeController.selectedRange?.endDate ??
                                  dateRange?.endDate;

                              updateFilter(
                                filterData.copyWith(
                                  sortBy: sortBy,
                                  startDate: newStart,
                                  endDate: newEnd,
                                  clearStartDate: newStart == null,
                                  clearEndDate: newEnd == null,
                                  isDateFilterFixed: currentIsDateFilterFixed,
                                  isAllMonthsSelected:
                                      currentIsAllMonthsSelected,
                                  categories: selectedCategories,
                                  paymentMethods: selectedPaymentMethods,
                                  specialistsIds: selectedSpecialistsIds,
                                ),
                              );

                              Navigator.of(statefulContext).maybePop();
                            },
                            child: Text(LocaleKeys.show_results.tr()),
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

class _AnimatedHeight extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Curve curve;

  const _AnimatedHeight({
    required this.child,
    required this.duration,
    required this.curve,
  });

  @override
  State<_AnimatedHeight> createState() => _AnimatedHeightState();
}

class _AnimatedHeightState extends State<_AnimatedHeight> {
  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: widget.duration,
    curve: widget.curve,
    alignment: Alignment.topCenter,
    child: widget.child,
  );
}

Widget _buildSortTile({
  required BuildContext context,
  required String label,
  required SortBy value,
  required SortBy? groupValue,
  required ValueChanged<SortBy?> onChanged,
}) {
  final TextTheme textTheme = context.textTheme;

  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      border: Border.all(
        color: groupValue == value ? kPrimaryColor : kLighterGrayColor,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
    child: RadioListTile<SortBy>(
      value: value,
      groupValue: groupValue,
      shape: InputBorder.none,
      onChanged: onChanged,
      title: Text(label, style: textTheme.bodyLarge),
    ),
  );
}

class _GlobalFilterSection {
  final String id;
  final String title;
  final Widget Function() builder;

  const _GlobalFilterSection({
    required this.id,
    required this.title,
    required this.builder,
  });
}

void _showYearPicker(
  BuildContext context,
  TextTheme textTheme,
  PickerDateRange? dateRange,
  ValueChanged<PickerDateRange?> onYearSelected,
) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(
        0,
        8,
        0,
        MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: Container(
        height: 350,
        decoration: const BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
        ),
        child: SfDateRangePicker(
          selectionMode: DateRangePickerSelectionMode.single,
          view: DateRangePickerView.decade,
          confirmText: LocaleKeys.choose.tr(),
          cancelText: LocaleKeys.cancel.tr(),
          showActionButtons: false,
          initialSelectedDate: dateRange?.startDate,
          allowViewNavigation: false,
          onSelectionChanged:
              (DateRangePickerSelectionChangedArgs? dateTimeRange) {
                if (dateTimeRange != null) {
                  final int year = (dateTimeRange.value as DateTime).year;
                  onYearSelected(
                    PickerDateRange(
                      dateRange?.startDate?.copyWith(year: year),
                      dateRange?.endDate?.copyWith(year: year),
                    ),
                  );
                  Navigator.of(context).maybePop();
                }
              },
          onCancel: () => Navigator.of(context).maybePop(),
          rangeTextStyle: textTheme.bodyMedium,
          maxDate: DateTime.now(),
        ),
      ),
    ),
  );
}
