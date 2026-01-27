import 'dart:convert';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/app_choice_chip.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class GlobalFilterButton extends StatelessWidget {
  final int activeCount;
  final VoidCallback? onTap;

  const GlobalFilterButton({required this.activeCount, this.onTap, super.key});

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
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(child: Icon(Icons.filter_list_rounded)),
          ),

          if (activeCount > 0)
            Positioned(
              top: -8,
              left: -8,
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  activeCount.toString(),
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 12,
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

class _SvgOrEmbeddedPng extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;

  const _SvgOrEmbeddedPng({required this.assetPath, this.width, this.height});

  static final RegExp _embeddedPngRegex = RegExp(
    r'data:image\/png;base64,([^"\s]+)',
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: DefaultAssetBundle.of(context).loadString(assetPath),
    builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
      if (snapshot.hasData) {
        final String data = snapshot.data!;
        final RegExpMatch? match = _embeddedPngRegex.firstMatch(data);

        if (match != null) {
          final Uint8List bytes = base64Decode(match.group(1)!);
          return Image.memory(
            bytes,
            width: width,
            height: height,
            fit: BoxFit.contain,
          );
        }
      }

      if (snapshot.hasError) {
        return const SizedBox.shrink();
      }

      return SvgPicture.asset(
        assetPath,
        width: width,
        height: height,
        fit: BoxFit.contain,
      );
    },
  );
}

class GlobalFiltersSheet {
  const GlobalFiltersSheet._();

  static void show({
    required BuildContext context,
    required ReservationManagementState state,
    required UserPreferences userPreferences,
    required String timeFormat,
    required String dateFormat,
    required String currency,
    required EasyRefreshController easyRefreshController,
    required ScrollController scrollController,
    required User user,
    required bool Function({FunctionAction action}) isFunctionActionAccessible,
  }) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final Size size = context.mediaQuery.size;
    final FilterData filterData = state.filterData;

    void updateFilter(FilterData newFilter) {
      context.read<ReservationManagementCubit>().setFilterData(newFilter);

      if (state.viewMode == ReservationViewMode.list) {
        easyRefreshController.callRefresh(
          force: true,
          scrollController: scrollController,
        );
      }
    }

    final EdgeInsets sectionBodyPadding = const EdgeInsets.symmetric(
      horizontal: 16,
    );
    int pageIndex = 0;
    SortBy? sortBy = filterData.sortBy;
    List<ElementStatus> reservationStatus = filterData.statuses.toList();
    List<PaymentMethod> selectedPaymentMethods = filterData.paymentMethods
        .toList();
    List<String> selectedSpecialistsIds = filterData.specialistsIds.toList();
    List<String> selectedService = filterData.servicesIds.toList();
    List<String> selectedServicesPackages = filterData.servicesPackageIds
        .toList();
    String searchQuery = '';
    final PageController innerPageController = PageController();
    int innerPageIndex = 0;

    PickerDateRange? dateRange = PickerDateRange(
      filterData.startDate,
      filterData.endDate,
    );
    bool currentIsDateFilterFixed = filterData.isDateFilterFixed;
    bool currentIsAllMonthsSelected = filterData.isAllMonthsSelected;
    PeriodFilter? currentPeriodFilter = filterData.periodFilter;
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
            builder: (BuildContext statefulContext, void Function(void Function()) setState) {
              final List<_GlobalFilterSection>
              sections = <_GlobalFilterSection>[
                if (state.viewMode == ReservationViewMode.list)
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
                if (state.viewMode == ReservationViewMode.list)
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
                                    (DateRangePickerSelectionChangedArgs args) {
                                      if (args.value is PickerDateRange) {
                                        final PickerDateRange picked =
                                            args.value as PickerDateRange;
                                        // Update both controller and local state so UI (badge)
                                        // and other logic react immediately.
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
                                      onTap: () async => CustomBottomSheet.show(
                                        statefulContext,
                                        height: 350,
                                        confirmText: LocaleKeys.choose.tr(),
                                        onConfirm: (BuildContext context) {
                                          Navigator.of(context).maybePop();
                                        },
                                        widget: (BuildContext sheetContext) =>
                                            SfDateRangePicker(
                                              selectionMode:
                                                  DateRangePickerSelectionMode
                                                      .single,
                                              view: DateRangePickerView.decade,
                                              confirmText: LocaleKeys.choose
                                                  .tr(),
                                              cancelText: LocaleKeys.cancel
                                                  .tr(),
                                              showActionButtons: false,
                                              initialSelectedDate:
                                                  dateRange?.startDate,
                                              allowViewNavigation: false,
                                              onSelectionChanged:
                                                  (
                                                    DateRangePickerSelectionChangedArgs?
                                                    dateTimeRange,
                                                  ) {
                                                    if (dateTimeRange != null) {
                                                      final int year =
                                                          (dateTimeRange.value
                                                                  as DateTime)
                                                              .year;
                                                      // Update local state so the outer sheet reflects change
                                                      setState(() {
                                                        selectedYear.text = year
                                                            .toString();
                                                        dateRange =
                                                            PickerDateRange(
                                                              dateRange
                                                                  ?.startDate
                                                                  ?.copyWith(
                                                                    year: year,
                                                                  ),
                                                              dateRange?.endDate
                                                                  ?.copyWith(
                                                                    year: year,
                                                                  ),
                                                            );
                                                      });
                                                      Navigator.of(
                                                        statefulContext,
                                                      ).maybePop();
                                                    }
                                                  },
                                              onCancel: () {
                                                Navigator.of(
                                                  statefulContext,
                                                ).maybePop();
                                              },
                                              rangeTextStyle:
                                                  textTheme.bodyMedium,
                                              maxDate: DateTime.now(),
                                            ),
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
                                          final DateTime monthStart = DateTime(
                                            year,
                                            monthIndex,
                                            1,
                                          );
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
                                          currentPeriodFilter = null;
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
                                            currentPeriodFilter = null;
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
                  id: LocaleKeys.reservation_status,
                  title: LocaleKeys.reservation_status.tr(),
                  builder: () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _StatusTile(
                        title: LocaleKeys.uncompleted.tr(),
                        isSelected: reservationStatus.contains(
                          ElementStatus.active,
                        ),
                        onChanged: (bool selected) => setState(() {
                          reservationStatus.onSelect(ElementStatus.active);
                        }),
                      ),
                      _StatusTile(
                        title: LocaleKeys.completed.tr(),
                        isSelected: reservationStatus.contains(
                          ElementStatus.completed,
                        ),
                        onChanged: (bool selected) => setState(() {
                          reservationStatus.onSelect(ElementStatus.completed);
                        }),
                      ),
                      _StatusTile(
                        title: LocaleKeys.cancelled.tr(),
                        isSelected: reservationStatus.contains(
                          ElementStatus.canceled,
                        ),
                        onChanged: (bool selected) => setState(() {
                          reservationStatus.onSelect(ElementStatus.canceled);
                        }),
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
                      SizedBox(
                        height: 260,
                        child: ListView.builder(
                          itemCount: PaymentMethod.values.length,
                          itemBuilder: (BuildContext context, int i) {
                            final PaymentMethod paymentMethod =
                                PaymentMethod.values[i];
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
                      ),
                    ],
                  ),
                ),
                if (PermissionHelper.hasPermission(
                  PermissionKey.viewAllAppointments,
                ))
                  _GlobalFilterSection(
                    id: LocaleKeys.specialist,
                    title: LocaleKeys.specialist.tr(),
                    builder: () => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          height: 500,
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: state.specialists
                                .where(
                                  (User specialist) => !specialist.roles.any(
                                    (UserRole r) => r.isAdmin,
                                  ),
                                )
                                .length,
                            itemBuilder: (BuildContext context, int i) {
                              final List<User> specialists = state.specialists
                                  .where(
                                    (User specialist) => !specialist.roles.any(
                                      (UserRole r) => r.isAdmin,
                                    ),
                                  )
                                  .toList();
                              final User specialist = specialists[i];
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
                                    onChanged: (bool? value) {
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
                                        setState(() {});
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                _GlobalFilterSection(
                  id: LocaleKeys.services_and_packages_slash,
                  title: LocaleKeys.services_and_packages_slash.tr(),
                  builder: () => Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: LayoutBuilder(
                          builder:
                              (
                                BuildContext statefulContext,
                                BoxConstraints constraints,
                              ) => ToggleButtons(
                                isSelected: <bool>[
                                  innerPageIndex == 0,
                                  innerPageIndex == 1,
                                ],
                                constraints: BoxConstraints.expand(
                                  width: constraints.maxWidth * 0.45,
                                ),
                                onPressed: (int selected) {
                                  innerPageIndex = selected;
                                  searchQuery = selected == 0
                                      ? ''
                                      : searchQuery;
                                  innerPageController.animateToPage(
                                    selected,
                                    duration: kThemeAnimationDuration,
                                    curve: Curves.easeInOut,
                                  );
                                  setState(() {});
                                },
                                children: <Widget>[
                                  ToggleOption(
                                    isSelected: innerPageIndex == 0,
                                    title: LocaleKeys.services.tr(),
                                  ),
                                  ToggleOption(
                                    isSelected: innerPageIndex == 1,
                                    title: LocaleKeys.services_packages.tr(),
                                  ),
                                ],
                              ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18.0),
                        child: BorderlessTextField(
                          labelWidget: Text(
                            LocaleKeys.search_by_service_or_package_name.tr(),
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
                      SizedBox(
                        height: size.height * 0.45,
                        child: PageView(
                          controller: innerPageController,
                          onPageChanged: (int page) {
                            setState(() {
                              innerPageIndex = page;
                              searchQuery = page == 0 ? '' : searchQuery;
                            });
                          },
                          children: <Widget>[
                            ListView.builder(
                              itemCount: state.allServices
                                  .search(searchQuery)
                                  .length,
                              itemBuilder: (BuildContext context, int index) {
                                final Service service = state.allServices
                                    .search(searchQuery)[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8.0,
                                  ),
                                  child: ServiceListTile(
                                    currency: currency,
                                    service: service,
                                    isSelected: selectedService.contains(
                                      service.id,
                                    ),
                                    onTap: () => setState(
                                      () =>
                                          selectedService.onSelect(service.id),
                                    ),
                                  ),
                                );
                              },
                            ),
                            ListView.builder(
                              itemCount: state.allServicesPackages
                                  .search(searchQuery)
                                  .length,
                              itemBuilder: (BuildContext context, int index) {
                                final ServicesPackage servicePackage = state
                                    .allServicesPackages
                                    .search(searchQuery)[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8.0,
                                  ),
                                  child: ServiceListTile(
                                    currency: currency,
                                    service: servicePackage,
                                    isSelected: selectedServicesPackages
                                        .contains(servicePackage.id),
                                    onTap: () => setState(
                                      () => selectedServicesPackages.onSelect(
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
                          LocaleKeys.filter_reservations.tr(),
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
                              currentPeriodFilter = null;
                              currentIsDateFilterFixed = false;
                              currentIsAllMonthsSelected = true;
                              selectedYear.text = DateTime.now().year
                                  .toString();
                              reservationStatus = <ElementStatus>[];
                              selectedPaymentMethods = <PaymentMethod>[];
                              selectedSpecialistsIds = <String>[];
                              selectedService.clear();
                              selectedServicesPackages.clear();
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
                                child: currentChild ?? const SizedBox.shrink(),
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

                        // Map section id -> Fluent UI icon and compute active count
                        if (sections[index].id == LocaleKeys.date) {
                          iconWidget = SvgPicture.asset(
                            AppStrings.calendarIcon,
                            width: 18,
                            height: 18,
                          );

                          // Consider date filter active if any of the date-related
                          // selections differ from the baseline `filterData` or
                          // if a start/end date is selected locally.
                          final bool hasSelectedRange =
                              dateRangeController.selectedRange?.startDate !=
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
                                  filterData.isAllMonthsSelected ||
                              currentPeriodFilter != filterData.periodFilter;

                          activeCount =
                              (hasSelectedRange ||
                                  hasBaselineRange ||
                                  flagsDiffer)
                              ? 1
                              : 0;
                        } else if (sections[index].id ==
                            LocaleKeys.reservation_status) {
                          iconWidget = const _SvgOrEmbeddedPng(
                            assetPath: AppStrings.checklistIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount = reservationStatus.length;
                        } else if (sections[index].id ==
                            LocaleKeys.payment_method) {
                          iconWidget = const _SvgOrEmbeddedPng(
                            assetPath: AppStrings.walletIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount = selectedPaymentMethods.length;
                        } else if (sections[index].id ==
                            LocaleKeys.specialist) {
                          iconWidget = SvgPicture.asset(
                            AppStrings.peopleIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount = selectedSpecialistsIds.length;
                        } else if (sections[index].id ==
                            LocaleKeys.services_and_packages_slash) {
                          iconWidget = const _SvgOrEmbeddedPng(
                            assetPath: AppStrings.scissorsCombIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount =
                              selectedService.length +
                              selectedServicesPackages.length;
                        } else if (sections[index].id == LocaleKeys.sort) {
                          iconWidget = const _SvgOrEmbeddedPng(
                            assetPath: AppStrings.sortIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount = sortBy != filterData.sortBy ? 1 : 0;
                        } else {
                          iconWidget = const Icon(
                            FluentIcons.filter_24_regular,
                          );
                          activeCount = 0;
                        }

                        return Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: AppChoiceChip(
                                selected: isSelected,
                                onSelected: (bool selected) {
                                  if (!selected) return;
                                  setState(() => pageIndex = index);
                                },
                                icon: iconWidget,
                                label: Text(sections[index].title),
                                hideLabelWhenUnselected: true,
                              ),
                            ),
                            // Applied count badge (top-right)
                            if (activeCount > 0)
                              Positioned(
                                top: -2,
                                left: -2,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: colorScheme.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    activeCount.toString(),
                                    style: TextStyle(
                                      color: colorScheme.onSecondary,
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

                  // Bottom action buttons: apply all filters
                  SafeArea(
                    bottom: true,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: ElevatedButton(
                        onPressed: () {
                          DateTime? newStart =
                              dateRangeController.selectedRange?.startDate ??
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
                              isAllMonthsSelected: currentIsAllMonthsSelected,
                              periodFilter: currentPeriodFilter,
                              clearPeriodFilter: currentPeriodFilter == null,
                              statuses: reservationStatus,
                              paymentMethods: selectedPaymentMethods,
                              specialistsIds: selectedSpecialistsIds,
                              servicesIds: selectedService,
                              servicesPackageIds: selectedServicesPackages,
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

class _StatusTile extends StatelessWidget {
  final String title;
  final bool isSelected;
  final ValueChanged<bool> onChanged;

  const _StatusTile({
    required this.title,
    required this.isSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      border: Border.all(
        color: isSelected ? kPrimaryColor : kLighterGrayColor,
        width: 1.5,
      ),
      borderRadius: BorderRadius.circular(8),
    ),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!isSelected),
      child: ListTile(
        horizontalTitleGap: 0,
        shape: InputBorder.none,
        title: Text(title),
        leading: Checkbox(
          value: isSelected,
          onChanged: (bool? value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    ),
  );
}
