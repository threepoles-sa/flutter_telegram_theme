import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/filter_section_model.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/sort_filter_section.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/status_filter_section.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/svg_or_embedded_png.dart';
import 'package:salon_template/modules/reservation_management/widgets/filters/year_selector.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/app_choice_chip.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:salon_template/widgets/underline_tab.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/services_package.dart';
import 'package:sharik_app_core/data/models/user.dart';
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
    final ReservationManagementCubit cubit = context
        .read<ReservationManagementCubit>();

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

    PickerDateRange? dateRange = PickerDateRange(
      filterData.startDate,
      filterData.endDate,
    );
    bool currentIsDateFilterFixed = filterData.isDateFilterFixed;
    bool currentIsAllMonthsSelected = filterData.isAllMonthsSelected;
    PeriodFilter? currentPeriodFilter = filterData.periodFilter;
    final DateRangePickerController dateRangeController =
        DateRangePickerController();
    DateTime selectedYear = dateRange.startDate ?? DateTime.now();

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
          decoration: BoxDecoration(
            color: context.appColors.surfaceSheet,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(kRadius),
            ),
          ),
          child: StatefulBuilder(
            builder: (BuildContext statefulContext, void Function(void Function()) setState) {
              final List<FilterSection> sections = <FilterSection>[
                if (state.viewMode == ReservationViewMode.list ||
                    state.viewMode == ReservationViewMode.currentDay)
                  SortFilterSection.create(
                    sortBy: sortBy,
                    onChanged: (SortBy? v) => setState(() => sortBy = v),
                  ),
                if (state.viewMode == ReservationViewMode.list)
                  FilterSection(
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
                                  // Year selector: horizontal scrollable list
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0,
                                      ),
                                      child: Text(
                                        LocaleKeys.year.tr().capitalizeFirst,
                                        style: textTheme.titleMedium,
                                      ),
                                    ),
                                  ),
                                  kGap5,
                                  SizedBox(
                                    height: 40,
                                    child: YearSelector(
                                      selectedYear: selectedYear,
                                      onYearSelected: (DateTime yearDt) {
                                        setState(() {
                                          selectedYear = yearDt;
                                          // reset month/year related flags
                                          currentIsAllMonthsSelected = false;
                                          currentPeriodFilter = null;
                                        });
                                      },
                                    ),
                                  ),
                                  kGap20,

                                  // Months grid
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12.0,
                                      ),
                                      child: Text(
                                        LocaleKeys.month.tr().capitalizeFirst,
                                        style: textTheme.titleMedium,
                                      ),
                                    ),
                                  ),
                                  kGap5,
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: 12,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 4,
                                          mainAxisSpacing: 12,
                                          crossAxisSpacing: 12,
                                          childAspectRatio: 2,
                                        ),
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                          final String month =
                                              DateTimeUtils.months[index];
                                          final bool isCurrentMonth =
                                              selectedYear.year ==
                                                  DateTime.now().year &&
                                              DateTime.now().month == index + 1;
                                          final bool isSelected =
                                              dateRange?.startDate?.month ==
                                                  index + 1 &&
                                              !currentIsAllMonthsSelected;

                                          return GestureDetector(
                                            onTap: () {
                                              final int year =
                                                  selectedYear.year;
                                              final int monthIndex = index + 1;
                                              final DateTime monthStart =
                                                  DateTime(year, monthIndex, 1);
                                              final DateTime monthEnd =
                                                  DateTime(
                                                    year,
                                                    monthIndex + 1,
                                                    1,
                                                  ).subtract(
                                                    const Duration(days: 1),
                                                  );

                                              dateRange = PickerDateRange(
                                                monthStart,
                                                monthEnd,
                                              );

                                              currentIsAllMonthsSelected =
                                                  false;
                                              currentPeriodFilter = null;
                                              setState(() {});
                                            },
                                            child: Container(
                                              width: double.maxFinite,
                                              alignment: Alignment.center,
                                              decoration: isSelected
                                                  ? BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            kBorderRadius,
                                                          ),
                                                      color: context
                                                          .appColors
                                                          .primary,
                                                      border: Border.all(
                                                        color: context
                                                            .appColors
                                                            .primary,
                                                      ),
                                                    )
                                                  : BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            kBorderRadius,
                                                          ),
                                                      color: context
                                                          .appColors
                                                          .surfaceContainer,
                                                      border: isCurrentMonth
                                                          ? Border.all(
                                                              color: context
                                                                  .appColors
                                                                  .primary,
                                                            )
                                                          : null,
                                                    ),

                                              child: Text(
                                                month.tr(),
                                                softWrap: false,
                                                textAlign: TextAlign.center,
                                                style: textTheme.bodyLarge,
                                              ),
                                            ),
                                          );
                                        },
                                  ),
                                  Align(
                                    alignment: Alignment.topCenter,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          kBorderRadius,
                                        ),
                                        color: currentIsAllMonthsSelected
                                            ? context.appColors.primary
                                            : context
                                                  .appColors
                                                  .surfaceContainer,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
                                          final int year = selectedYear.year;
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
                                            vertical: 12,
                                            horizontal: 18,
                                          ),
                                          child: Text(
                                            LocaleKeys.all_months.tr(),
                                            style: textTheme.bodyLarge,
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
                StatusFilterSection.create(
                  reservationStatus: reservationStatus,
                  setState: setState,
                ),
                FilterSection(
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
                                      ? context.appColors.primary
                                      : context.appColors.outlineVariant,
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
                  FilterSection(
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
                                        ? context.appColors.primary
                                        : context.appColors.outlineVariant,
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
                FilterSection(
                  id: LocaleKeys.services_and_packages_slash,
                  title: LocaleKeys.services_and_packages_slash.tr(),
                  showTitle: false,
                  builder: () => DefaultTabController(
                    length: 2,
                    child: Column(
                      children: <Widget>[
                        UnderlineTabs(
                          tabs: <String>[
                            LocaleKeys.services,
                            LocaleKeys.services_packages,
                          ],
                          fillWidth: true,
                          slim: true,
                          onTap: (int idx) {
                            // no-op: Tab switching handled by DefaultTabController
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 18.0),
                          child: BorderlessTextField(
                            labelWidget: Text(
                              LocaleKeys.search_by_service_or_package_name.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: context.appColors.onSurface,
                                fontSize: 17,
                              ),
                            ),
                            onChanged: (String value) =>
                                setState(() => searchQuery = value),
                            suffixWidget: Icon(
                              Icons.search,
                              color: context.appColors.onSurface,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: size.height * 0.45,
                          child: TabBarView(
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
                                        () => selectedService.onSelect(
                                          service.id,
                                        ),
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
                              selectedYear = DateTime.now();
                              reservationStatus = <ElementStatus>[];
                              selectedPaymentMethods = <PaymentMethod>[];
                              selectedSpecialistsIds = <String>[];
                              selectedService.clear();
                              selectedServicesPackages.clear();
                            });

                            // Reset date page index and clear picker selection after frame
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              try {
                                datePageController.jumpToPage(0);
                              } catch (_) {
                                // Ignore if controller not attached yet
                              }

                              try {
                                setState(() {
                                  dateRangeController.selectedRange = null;
                                  // ensure picker shows current date
                                  dateRangeController.displayDate =
                                      DateTime.now();
                                });
                              } catch (_) {
                                // ignore if controller not ready
                              }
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
                                if (sections[pageIndex].showTitle)
                                  Text(
                                    sections[pageIndex].title,
                                    style: textTheme.titleSmall?.copyWith(
                                      color:
                                          context.appColors.onSurfaceTertiary,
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
                      clipBehavior: Clip.none,
                      scrollDirection: Axis.horizontal,
                      itemCount: sections.length,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      separatorBuilder: (_, _) => kGap8,
                      itemBuilder: (BuildContext context, int index) {
                        final bool isSelected = pageIndex == index;
                        Widget iconWidget = const SizedBox.shrink();
                        int activeCount = 0;

                        // Map section id -> Fluent UI icon and compute active count
                        if (sections[index].id == LocaleKeys.date) {
                          iconWidget = const SvgOrEmbeddedPng(
                            assetPath: AppStrings.calendarIcon,
                            width: 18,
                            height: 18,
                          );

                          // Consider date filter active if any of the date-related
                          // selections differ from the baseline `filterData` or
                          // if a start/end date is selected locally.
                          // Prefer the local `dateRange` variable which reflects
                          // explicit month/year selections and programmatic
                          // changes. Fall back to the controller's selected
                          // range which may be set after user interaction.
                          final bool hasSelectedRange =
                              (dateRange?.startDate != null ||
                                  dateRange?.endDate != null) ||
                              (dateRangeController.selectedRange?.startDate !=
                                      null ||
                                  dateRangeController.selectedRange?.endDate !=
                                      null);
                          final bool hasBaselineRange =
                              (filterData.startDate != null ||
                              filterData.endDate != null);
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
                          iconWidget = const SvgOrEmbeddedPng(
                            assetPath: AppStrings.checklistIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount = reservationStatus.length;
                        } else if (sections[index].id ==
                            LocaleKeys.payment_method) {
                          iconWidget = const SvgOrEmbeddedPng(
                            assetPath: AppStrings.walletIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount = selectedPaymentMethods.length;
                        } else if (sections[index].id ==
                            LocaleKeys.specialist) {
                          iconWidget = const SvgOrEmbeddedPng(
                            assetPath: AppStrings.peopleIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount = selectedSpecialistsIds.length;
                        } else if (sections[index].id ==
                            LocaleKeys.services_and_packages_slash) {
                          iconWidget = const SvgOrEmbeddedPng(
                            assetPath: AppStrings.scissorsCombIcon,
                            width: 18,
                            height: 18,
                          );
                          activeCount =
                              selectedService.length +
                              selectedServicesPackages.length;
                        } else if (sections[index].id == LocaleKeys.sort) {
                          iconWidget = const SvgOrEmbeddedPng(
                            assetPath: AppStrings.sortIcon,
                            width: 18,
                            height: 18,
                          );
                          // Only count sort if it applies to the current view.
                          final bool isCalendarView =
                              state.viewMode == ReservationViewMode.month ||
                              state.viewMode == ReservationViewMode.threeDays ||
                              state.viewMode == ReservationViewMode.currentDay;
                          final bool sortApplies =
                              !isCalendarView ||
                              (filterData.sortBy?.ableToDateGroup ?? true);
                          activeCount =
                              (sortApplies && sortBy != filterData.sortBy)
                              ? 1
                              : 0;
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
                                top: -6,
                                left: -6,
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
                  Divider(height: 1, color: context.appColors.outlineVariant),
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

                          // If user selected a single day (start present, end null),
                          // interpret it as a full-day range for server queries by
                          // using start + 1 day as the end boundary. This mirrors
                          // existing repository behavior when end is omitted.
                          if (newStart != null && newEnd == null) {
                            newEnd = newStart.add(const Duration(days: 1));

                            // Keep the date picker UI showing the selected day
                            // (start == end) while sending start..end+1 to server.
                            try {
                              dateRangeController.selectedRange =
                                  PickerDateRange(newStart, newStart);
                            } catch (_) {
                              // ignore if controller not ready
                            }
                          }

                          final FilterData newFilter = filterData.copyWith(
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
                          );

                          cubit.eventSender?.addEvent(
                            AnalyticsEvent(
                              cubit.shareekEventTags.appointmentsFilterClicked,
                              properties: newFilter.toMap(),
                            ),
                          );

                          updateFilter(newFilter);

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
