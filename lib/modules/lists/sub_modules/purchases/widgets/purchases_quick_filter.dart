import 'package:easy_localization/easy_localization.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/cubit/purchases_management_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/widgets/purchases_filter_button.dart';
import 'package:salon_template/widgets/app_choice_chip.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/purchase_data_filter.dart';
import 'package:sharik_app_core/data/models/user.dart';

enum QuickDateFilter { all, today, currentWeek, currentMonth }

class PurchasesQuickFilter extends StatelessWidget {
  final EasyRefreshController easyRefreshController;
  final ScrollController scrollController;
  final User user;

  const PurchasesQuickFilter({
    required this.easyRefreshController,
    required this.scrollController,
    required this.user,
    super.key,
  });

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTimeRange _quickDateRange(QuickDateFilter filter, DateTime now) {
    final DateTime today = _dateOnly(now);
    switch (filter) {
      case QuickDateFilter.all:
        return DateTimeRange(
          start: DateTime(1970),
          end: DateTime(9999, 12, 31),
        );
      case QuickDateFilter.today:
        return DateTimeRange(start: today, end: today);
      case QuickDateFilter.currentWeek:
        final int weekDayIndex = now.weekday % 7; // Sunday => 0
        final DateTime start = _dateOnly(
          now.subtract(Duration(days: weekDayIndex)),
        );
        final DateTime end = _dateOnly(start.add(const Duration(days: 6)));
        return DateTimeRange(start: start, end: end);
      case QuickDateFilter.currentMonth:
        final DateTime start = DateTime(now.year, now.month, 1);
        final DateTime end = DateTime(
          now.year,
          now.month + 1,
          1,
        ).subtract(const Duration(days: 1));
        return DateTimeRange(start: _dateOnly(start), end: _dateOnly(end));
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  QuickDateFilter? _matchQuickFilter(PurchaseDataFilter filterData) {
    // All selected (no date bounds but all-months flag)
    if (filterData.startDate == null &&
        filterData.endDate == null &&
        (filterData.isAllMonthsSelected)) {
      return QuickDateFilter.all;
    }

    final DateTime? start = filterData.startDate;
    final DateTime? end = filterData.endDate;
    if (start == null || end == null) return null;

    final DateTime now = DateTime.now();
    for (final QuickDateFilter filter in <QuickDateFilter>[
      QuickDateFilter.today,
      QuickDateFilter.currentWeek,
      QuickDateFilter.currentMonth,
    ]) {
      final DateTimeRange range = _quickDateRange(filter, now);
      if (_isSameDay(range.start, start) && _isSameDay(range.end, end)) {
        return filter;
      }
    }
    return null;
  }

  void _applyQuickFilter(
    BuildContext context,
    PurchasesManagementState state,
    QuickDateFilter filter,
  ) {
    final DateTimeRange range = _quickDateRange(filter, DateTime.now());
    final PurchaseDataFilter newFilter = state.filterData.copyWith(
      startDate: range.start,
      endDate: range.end,
      clearStartDate: false,
      clearEndDate: false,
      isDateFilterFixed: false,
      isAllMonthsSelected: false,
    );
    context.read<PurchasesManagementCubit>().setFilterData(newFilter);
    easyRefreshController.callRefresh(
      force: true,
      scrollController: scrollController,
    );
  }

  int _activeFiltersCount(PurchaseDataFilter filterData) {
    int count = 0;
    if (filterData.sortBy != null && filterData.sortBy != SortBy.newest) {
      count += 1;
    }
    if (filterData.startDate != null || filterData.endDate != null) {
      count += 1;
    }
    count += filterData.categories.length;
    count += filterData.paymentMethods.length;
    count += filterData.specialistsIds.length;
    return count;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: BlocBuilder<PurchasesManagementCubit, PurchasesManagementState>(
      builder: (BuildContext context, PurchasesManagementState state) {
        final QuickDateFilter? quickMatch = _matchQuickFilter(state.filterData);
        final ThemeData theme = Theme.of(context);
        final ChipThemeData chipTheme = ChipTheme.of(context);
        final bool isAllSelected = quickMatch == QuickDateFilter.all;
        final Color allIconColor = isAllSelected
            ? (chipTheme.secondaryLabelStyle?.color ??
                  theme.colorScheme.onPrimary)
            : (chipTheme.labelStyle?.color ?? theme.colorScheme.onSurface);

        return Row(
          spacing: 8,
          children: <Widget>[
            AppChoiceChip(
              icon: SvgPicture.asset(
                AppStrings.listFilledIcon,
                width: 18,
                height: 18,
                colorFilter: ColorFilter.mode(allIconColor, BlendMode.srcIn),
              ),
              selected: isAllSelected,
              onSelected: (bool selected) {
                if (selected) {
                  final PurchaseDataFilter newFilter = state.filterData
                      .copyWith(
                        startDate: null,
                        endDate: null,
                        clearStartDate: true,
                        clearEndDate: true,
                        isDateFilterFixed: false,
                        isAllMonthsSelected: true,
                      );
                  context.read<PurchasesManagementCubit>().setFilterData(
                    newFilter,
                  );
                  easyRefreshController.callRefresh(
                    force: true,
                    scrollController: scrollController,
                  );
                }
              },
              label: Text(LocaleKeys.all.tr()),
              hideLabelWhenUnselected: true,
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 8,
                  children: <Widget>[
                    AppChoiceChip(
                      icon: const Text(
                        '1',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      selected: quickMatch == QuickDateFilter.today,
                      onSelected: (bool selected) {
                        if (selected) {
                          _applyQuickFilter(
                            context,
                            state,
                            QuickDateFilter.today,
                          );
                        }
                      },
                      label: Text(LocaleKeys.today.tr()),
                      hideLabelWhenUnselected: true,
                    ),

                    AppChoiceChip(
                      icon: const Text(
                        '7',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      selected: quickMatch == QuickDateFilter.currentWeek,
                      onSelected: (bool selected) {
                        if (selected) {
                          _applyQuickFilter(
                            context,
                            state,
                            QuickDateFilter.currentWeek,
                          );
                        }
                      },
                      label: Text(LocaleKeys.current_week.tr()),
                      hideLabelWhenUnselected: true,
                    ),

                    AppChoiceChip(
                      icon: const Text(
                        '30',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      selected: quickMatch == QuickDateFilter.currentMonth,
                      onSelected: (bool selected) {
                        if (selected) {
                          _applyQuickFilter(
                            context,
                            state,
                            QuickDateFilter.currentMonth,
                          );
                        }
                      },
                      label: Text(LocaleKeys.current_month.tr()),
                      hideLabelWhenUnselected: true,
                    ),
                  ],
                ),
              ),
            ),

            PurchasesFilterButton(
              activeCount: _activeFiltersCount(state.filterData),
              onTap: () => PurchasesFiltersSheet.show(
                context: context,
                state: state,
                easyRefreshController: easyRefreshController,
                scrollController: scrollController,
                user: user,
              ),
            ),
          ],
        );
      },
    ),
  );
}
