import 'package:easy_localization/easy_localization.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/app_choice_chip.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class FinancialHistoryFilterButton extends StatelessWidget {
  final int activeCount;
  final VoidCallback? onTap;

  const FinancialHistoryFilterButton({
    required this.activeCount,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool disabled = onTap == null;
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ChipThemeData chipTheme = ChipTheme.of(context);

    final Color backgroundColor = disabled
        ? (chipTheme.disabledColor ??
              chipTheme.backgroundColor ??
              context.appColors.disabledBackground)
        : (chipTheme.backgroundColor ?? theme.colorScheme.surface);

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
                  style: textTheme.labelSmall?.copyWith(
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

class FinancialHistoryFilterResult {
  final PickerDateRange? dateRange;
  final String? selectedUserId;

  const FinancialHistoryFilterResult({this.dateRange, this.selectedUserId});
}

class _FHFilterSection {
  final String id;
  final String title;
  final Widget Function() builder;

  const _FHFilterSection({
    required this.id,
    required this.title,
    required this.builder,
  });
}

class FinancialHistoryFiltersSheet {
  const FinancialHistoryFiltersSheet._();

  static void show({
    required BuildContext context,
    required PickerDateRange? initialDateRange,
    required String? initialUserId,
    required List<User> specialists,
    required bool showUsersFilter,
    required Future<String?> Function(FinancialHistoryFilterResult) onApply,
  }) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final Size size = context.mediaQuery.size;
    final EdgeInsets sectionBodyPadding = const EdgeInsets.symmetric(
      horizontal: 16,
    );

    PickerDateRange? dateRange = initialDateRange == null
        ? null
        : PickerDateRange(initialDateRange.startDate, initialDateRange.endDate);
    String? selectedUserId = initialUserId;
    int pageIndex = 0;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: kTransparent,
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
            builder:
                (
                  BuildContext statefulContext,
                  void Function(void Function()) setState,
                ) {
                  final List<_FHFilterSection> sections = <_FHFilterSection>[
                    _FHFilterSection(
                      id: LocaleKeys.date,
                      title: LocaleKeys.date.tr(),
                      builder: () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const SizedBox(height: 8),
                          SfDateRangePicker(
                            selectionMode: DateRangePickerSelectionMode.range,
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
                                  setState(() {
                                    dateRange = args.value is PickerDateRange
                                        ? args.value as PickerDateRange
                                        : dateRange;
                                  });
                                },
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                    if (showUsersFilter)
                      _FHFilterSection(
                        id: LocaleKeys.specialist,
                        title: LocaleKeys.specialist.tr(),
                        builder: () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const SizedBox(height: 8),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: specialists.length,
                              itemBuilder: (BuildContext context, int index) {
                                final User specialist = specialists[index];
                                final String id = specialist.id ?? '';
                                final bool isSelected = selectedUserId == id;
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
                                  child: InkWell(
                                    onTap: () => setState(() {
                                      // toggle selection: tapping selected item clears it to show all
                                      selectedUserId = isSelected ? null : id;
                                    }),
                                    child: ListTile(
                                      shape: InputBorder.none,
                                      horizontalTitleGap: 0,
                                      leading: Radio<String>(
                                        value: id,
                                        groupValue: selectedUserId ?? '',
                                        onChanged: (_) => setState(() {
                                          selectedUserId = isSelected
                                              ? null
                                              : id;
                                        }),
                                      ),
                                      title: Text(
                                        specialist.name,
                                        style: textTheme.bodyLarge,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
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
                              LocaleKeys.filter.tr(),
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  dateRange = null;
                                  // clear selected user to show results for all specialists
                                  selectedUserId = null;
                                });
                              },
                              child: Text(LocaleKeys.clear_filters.tr()),
                            ),
                          ],
                        ),
                      ),

                      Flexible(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: size.height * 0.7,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            switchInCurve: Curves.easeInOutCubic,
                            switchOutCurve: Curves.easeInOutCubic,
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                                  final Animation<double> fadeAnimation =
                                      CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeInOutCubic,
                                      );
                                  final Animation<Offset> slideAnimation =
                                      Tween<Offset>(
                                        begin: const Offset(0.0, 0.03),
                                        end: Offset.zero,
                                      ).animate(fadeAnimation);
                                  return FadeTransition(
                                    opacity: fadeAnimation,
                                    child: SlideTransition(
                                      position: slideAnimation,
                                      child: child,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      sections[pageIndex].title,
                                      style: textTheme.titleSmall?.copyWith(
                                        color: context.appColors.onSurfaceHint,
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
                          clipBehavior: Clip.none,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          separatorBuilder: (_, _) => kGap8,
                          itemCount: sections.length,
                          itemBuilder: (BuildContext context, int index) {
                            final bool isSelected = pageIndex == index;
                            Widget iconWidget = const Icon(
                              FluentIcons.filter_24_regular,
                            );
                            int activeCount = 0;

                            if (sections[index].id == LocaleKeys.date) {
                              iconWidget = const Icon(
                                FluentIcons.calendar_month_24_regular,
                              );
                              activeCount =
                                  (dateRange?.startDate != null ||
                                      dateRange?.endDate != null)
                                  ? 1
                                  : 0;
                            } else if (sections[index].id ==
                                LocaleKeys.specialist) {
                              iconWidget = const Icon(
                                FluentIcons.people_audience_32_regular,
                              );
                              activeCount = selectedUserId != null ? 1 : 0;
                            }

                            return Stack(
                              clipBehavior: Clip.none,
                              children: <Widget>[
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: AppChoiceChip(
                                    selected: isSelected,
                                    onSelected: (_) =>
                                        setState(() => pageIndex = index),
                                    icon: iconWidget,
                                    label: Text(sections[index].title),
                                    hideLabelWhenUnselected: true,
                                  ),
                                ),
                                if (activeCount > 0)
                                  Positioned(
                                    top: -6,
                                    left: -6,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.secondary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Text(
                                        activeCount.toString(),
                                        style: textTheme.labelSmall?.copyWith(
                                          color: theme.colorScheme.onSecondary,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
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
                      Divider(
                        height: 1,
                        color: context.appColors.outlineVariant,
                      ),
                      kGap14,

                      SafeArea(
                        bottom: true,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: Builder(
                            builder: (BuildContext _) {
                              bool isLoading = false;
                              return StatefulBuilder(
                                builder:
                                    (
                                      BuildContext _,
                                      void Function(void Function())
                                      setLocalState,
                                    ) => IndicatorButton(
                                      onPressed: () {
                                        setLocalState(() => isLoading = true);
                                        () async {
                                          final String? result = await onApply(
                                            FinancialHistoryFilterResult(
                                              dateRange: dateRange,
                                              selectedUserId: selectedUserId,
                                            ),
                                          );
                                          if (result == null) {
                                            Navigator.of(
                                              statefulContext,
                                            ).maybePop();
                                          } else {
                                            setLocalState(
                                              () => isLoading = false,
                                            );
                                            CustomSnackBar.error(
                                              statefulContext,
                                              message: result,
                                            );
                                          }
                                        }();
                                      },
                                      isLoading: isLoading,
                                      text: LocaleKeys.show_results.tr(),
                                    ),
                              );
                            },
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
