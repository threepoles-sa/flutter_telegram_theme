import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:expansion_tile_group/expansion_tile_group.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/widgets/animated_hours_indicator.dart';
import 'package:salon_template/widgets/field_container.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

/// A card widget for displaying and editing specialist working hours.
/// Uses a similar UI pattern to ReservationCard with gradient borders.
/// Shows different visual styles for default (salon) hours vs custom hours.
class SpecialistWorkingHoursCard extends StatefulWidget {
  final User specialist;
  final List<WeekDay> weekDays;
  final List<WeekDay> salonWeekDays;
  final List<WeekDay>? excludedSalonShifts;
  final String timeFormat;
  final bool isExpanded;
  final Function()? onExpansionChanged;
  final Function()? onResetToSalonDefaults;
  final Function(int dayIndex, bool status)? onDayStatusChanged;
  final Function(int dayIndex)? onAddPeriod;
  final Function(int dayIndex, int periodIndex)? onRemovePeriod;
  final Function(int dayIndex, int periodIndex, DateTime time, bool isFrom)?
  onTimeChanged;
  final Function(List<String> shiftIds)? onReturnExcludedShifts;
  final Function(int dayIndex)? onResetDayToSalonDefaults;
  final Function(int dayIndex, List<String> shiftIds)? onExcludeSalonShifts;
  final bool isLoading;
  final bool isFunctionAccessible;

  /// Whether the specialist has custom hours different from salon defaults
  /// If null, it will be calculated from weekDays and salonWeekDays
  final bool? hasChangesFromSalon;

  /// Error lists for validation
  final List<String>? crossedErrors;
  final List<String>? startTimeErrors;
  final List<String>? equalTimesErrors;
  final Set<String>? periodErrors;

  const SpecialistWorkingHoursCard({
    required this.specialist,
    required this.weekDays,
    required this.salonWeekDays,
    required this.timeFormat,
    this.excludedSalonShifts,
    this.isExpanded = false,
    this.onExpansionChanged,
    this.onResetToSalonDefaults,
    this.onDayStatusChanged,
    this.onAddPeriod,
    this.onRemovePeriod,
    this.onTimeChanged,
    this.onReturnExcludedShifts,
    this.onResetDayToSalonDefaults,
    this.onExcludeSalonShifts,
    this.isLoading = false,
    this.isFunctionAccessible = true,
    this.hasChangesFromSalon,
    this.crossedErrors,
    this.startTimeErrors,
    this.equalTimesErrors,
    this.periodErrors,
    super.key,
  });

  @override
  State<SpecialistWorkingHoursCard> createState() =>
      _SpecialistWorkingHoursCardState();
}

class _SpecialistWorkingHoursCardState
    extends State<SpecialistWorkingHoursCard> {
  late final ExpansibleController _controller;
  bool _isExpanded = false;
  bool _isProgrammaticChange = false;

  @override
  void initState() {
    super.initState();
    _controller = ExpansibleController();
    _isExpanded = widget.isExpanded;
  }

  // Track expansion state for each day so rebuilds don't collapse tiles
  final Map<int, bool> _dayExpanded = <int, bool>{};
  // Locally track excluded salon shift ids per day to show them immediately
  final Map<int, Set<String>> _locallyExcluded = <int, Set<String>>{};

  @override
  void didUpdateWidget(covariant SpecialistWorkingHoursCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only sync expansion state when isExpanded prop changes
    // and current internal state doesn't match desired state
    if (oldWidget.isExpanded != widget.isExpanded) {
      if (widget.isExpanded != _isExpanded) {
        _isProgrammaticChange = true;
        if (widget.isExpanded) {
          _controller.expand();
        } else {
          _controller.collapse();
        }
      }
    }
  }

  bool get _hasChangesFromSalon {
    // Use provided value if available, otherwise calculate
    if (widget.hasChangesFromSalon != null) {
      return widget.hasChangesFromSalon!;
    }

    if (widget.weekDays.length != widget.salonWeekDays.length) {
      return true;
    }

    for (int i = 0; i < widget.weekDays.length; i++) {
      final WeekDay specialistDay = widget.weekDays[i];
      final WeekDay salonDay = widget.salonWeekDays[i];

      if (specialistDay.isOpen != salonDay.isOpen) {
        return true;
      }
      if (specialistDay.periods.length != salonDay.periods.length) {
        return true;
      }

      for (int j = 0; j < specialistDay.periods.length; j++) {
        final Period sPeriod = specialistDay.periods[j];
        final Period salPeriod = salonDay.periods[j];

        if (sPeriod.from.hour != salPeriod.from.hour ||
            sPeriod.from.minute != salPeriod.from.minute ||
            sPeriod.to.hour != salPeriod.to.hour ||
            sPeriod.to.minute != salPeriod.to.minute) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    const BorderRadius radius = BorderRadius.all(Radius.circular(kRadius));
    final bool hasCustomHours = _hasChangesFromSalon;

    // Different visual styles based on whether specialist has custom hours
    final List<Color> borderColors = hasCustomHours
        ? (_isExpanded
              ? <Color>[kPrimaryColor, kPrimaryColor200]
              : <Color>[kPrimaryColor200, kPrimaryColor200])
        : <Color>[kWhiteColor200, kWhiteColor200];

    final Color? backgroundColor = hasCustomHours
        ? kWhiteColor
        : kWhiteColor100;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: GradientBoxBorder(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: borderColors,
          ),
          width: hasCustomHours ? 1.5 : 1,
        ),
        borderRadius: radius,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          controller: _controller,
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          initiallyExpanded: _isExpanded,
          onExpansionChanged: (bool expanded) {
            _isExpanded = expanded;
            // Only notify parent if this was a user-initiated change
            if (_isProgrammaticChange) {
              _isProgrammaticChange = false;
            } else {
              widget.onExpansionChanged?.call();
            }
          },
          shape: const RoundedRectangleBorder(borderRadius: radius),
          collapsedShape: const RoundedRectangleBorder(borderRadius: radius),
          title: _buildHeader(context, theme, textTheme),
          children: <Widget>[
            // Divider
            const Divider(color: kWhiteColor200, height: 1),
            const SizedBox(height: 12),

            // Week days list (includes excluded salon shifts rendered inline)
            _buildWeekDaysList(context, textTheme),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ThemeData theme,
    TextTheme textTheme,
  ) => Row(
    spacing: 12,
    children: <Widget>[
      // Specialist avatar with status indicator
      Stack(
        children: <Widget>[
          CircleAvatar(
            radius: 24,
            backgroundColor: kWhiteColor100,
            backgroundImage: widget.specialist.imgUrl.isBlank
                ? kPersonPlaceholder.image
                : CachedNetworkImageProvider(widget.specialist.imgUrl!),
          ),

          // Status indicator
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: ShapeDecoration(
                color: widget.specialist.isActivated ? kGreenColor : kGrayColor,
                shape: const OvalBorder(
                  side: BorderSide(width: 2, color: kWhiteColor),
                ),
              ),
            ),
          ),
        ],
      ),

      // Specialist info
      Expanded(
        child: Text(
          widget.specialist.name,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
        ),
      ),

      // Custom/Default hours indicator badge
      AnimatedHoursIndicator(
        hasChangesFromSalon: _hasChangesFromSalon,
        isLoading: widget.isLoading,
        onResetToSalonDefaults: widget.onResetToSalonDefaults,
      ),
    ],
  );

  Widget _buildWeekDaysList(
    BuildContext context,
    TextTheme textTheme,
  ) => ExpansionTileGroup(
    toggleType: ToggleType.expandOnlyCurrent,
    spaceBetweenItem: 8,
    children: widget.weekDays.map((WeekDay weekDay) {
      final int dayIndex = widget.weekDays.indexOf(weekDay);
      final bool hasError =
          (widget.crossedErrors?.contains(weekDay.name) ?? false) ||
          (widget.startTimeErrors?.contains(weekDay.name) ?? false) ||
          (widget.equalTimesErrors?.contains(weekDay.name) ?? false);

      int? findPeriodIndexInDay(Period period) {
        // Prefer matching by ID when possible.
        if (period.id != null && period.id!.isNotEmpty) {
          final int byId = weekDay.periods.indexWhere(
            (Period p) => p.id == period.id,
          );
          if (byId != -1) {
            return byId;
          }
        }

        // Fallback: match by time window (best-effort for new periods without IDs).
        final int byTime = weekDay.periods.indexWhere(
          (Period p) =>
              p.from.hour == period.from.hour &&
              p.from.minute == period.from.minute &&
              p.to.hour == period.to.hour &&
              p.to.minute == period.to.minute,
        );
        return byTime == -1 ? null : byTime;
      }

      // Determine if this specific day has changes compared to salon defaults
      bool dayHasChanges = false;
      if (widget.salonWeekDays.length > dayIndex) {
        final WeekDay salonDay = widget.salonWeekDays[dayIndex];
        if (weekDay.isOpen != salonDay.isOpen) {
          dayHasChanges = true;
        } else if (weekDay.periods.length != salonDay.periods.length) {
          dayHasChanges = true;
        } else {
          for (int pi = 0; pi < weekDay.periods.length; pi++) {
            final Period p = weekDay.periods[pi];
            final Period s = salonDay.periods[pi];
            if (p.from.hour != s.from.hour ||
                p.from.minute != s.from.minute ||
                p.to.hour != s.to.hour ||
                p.to.minute != s.to.minute) {
              dayHasChanges = true;
              break;
            }
          }
        }
      }

      final bool disableActions =
          widget.isLoading || !widget.isFunctionAccessible;

      return ExpansionTileOutlined(
        initiallyExpanded: _dayExpanded[dayIndex] ?? false,
        onExpansionChanged: (bool expanded) {
          // store expansion state without forcing a parent rebuild
          _dayExpanded[dayIndex] = expanded;
        },
        expendedBorderColor: hasError ? kRedColor : kPrimaryColor,
        collapsedBorderColor: hasError ? kRedColor : kWhiteColor200,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        expandedAlignment: context.isRtl
            ? Alignment.centerRight
            : Alignment.centerLeft,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            // Day name and hours preview
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: _buildDayTitle(weekDay, textTheme),
              ),
            ),

            // Day status switch
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Day reset button (visible only when this day has custom changes)
                if (dayHasChanges)
                  IconButton(
                    tooltip: LocaleKeys.reset.tr(),
                    onPressed: widget.isLoading || !widget.isFunctionAccessible
                        ? null
                        : () {
                            setState(() {
                              _locallyExcluded.remove(dayIndex);
                            });
                            widget.onResetDayToSalonDefaults?.call(dayIndex);
                          },
                    icon: const FaIcon(
                      FontAwesomeIcons.clockRotateLeft,
                      size: 18,
                      color: kPrimaryColor,
                    ),
                  ),

                // Day status switch
                Switch(
                  value: weekDay.isOpen,
                  onChanged: widget.isLoading || !widget.isFunctionAccessible
                      ? null
                      : (bool? value) => widget.onDayStatusChanged?.call(
                          dayIndex,
                          value ?? false,
                        ),
                ),
              ],
            ),
          ],
        ),
        children: <Widget>[
          // Periods list
          // Combine specialist periods with any excluded salon shifts for the same day
          ...() {
            final List<Period> specialistPeriodsRaw = weekDay.periods;
            final Set<String> localExcludedIds =
                _locallyExcluded[dayIndex] ?? <String>{};
            final List<Period> specialistPeriods = specialistPeriodsRaw
                .where(
                  (Period p) =>
                      !(p.id != null && localExcludedIds.contains(p.id)),
                )
                .toList();
            final List<WeekDay>? matches = widget.excludedSalonShifts
                ?.where(
                  (WeekDay d) =>
                      d.name.toLowerCase() == weekDay.name.toLowerCase(),
                )
                .toList();
            final WeekDay? excludedDay = (matches != null && matches.isNotEmpty)
                ? matches.first
                : null;
            // If the specialist has replaced a salon period with a custom period
            // customUserShift, do not show the original salon period
            // alongside the overridden custom period.
            final List<Period> excludedPeriodsRaw =
                excludedDay?.periods ?? <Period>[];
            // Compose excludedPeriods: those reported by state + any local excludes
            final List<Period> excludedByState = excludedPeriodsRaw;
            final List<Period> localExcludedPeriods = <Period>[];
            // If this specialist day has any custom user shifts, do not show
            // salon source shifts for this day (they are overridden by custom shifts).
            final bool dayHasCustomShift = specialistPeriods.any(
              (Period p) =>
                  p.type == PeriodType.customUserShift ||
                  p.type?.isCustomUserShift == true,
            );
            if ((_locallyExcluded[dayIndex] ?? <String>{}).isNotEmpty) {
              final Set<String> localExcludedIds = _locallyExcluded[dayIndex]!;
              final List<Period> salonPeriods =
                  widget.salonWeekDays.length > dayIndex
                  ? widget.salonWeekDays[dayIndex].periods
                  : <Period>[];
              for (final String id in localExcludedIds) {
                try {
                  final Period p = salonPeriods.firstWhere(
                    (Period sp) => sp.id == id,
                  );
                  localExcludedPeriods.add(p);
                } catch (_) {
                  // ignore not found
                }
              }
            }

            final List<Period> excludedPeriods = dayHasCustomShift
                ? <Period>[]
                : <Period>[...excludedByState, ...localExcludedPeriods];

            // Build combined list, but deduplicate by period id or time window.
            final Map<String, Map<String, dynamic>> deduped =
                <String, Map<String, dynamic>>{};

            void addRow(Period p, bool excluded, int origIdx) {
              final String key = p.id != null && p.id!.isNotEmpty
                  ? p.id!
                  : '${p.from.hour}:${p.from.minute}-${p.to.hour}:${p.to.minute}';

              final Map<String, dynamic>? existing = deduped[key];
              if (existing == null) {
                deduped[key] = <String, dynamic>{
                  'period': p,
                  'isExcluded': excluded,
                  'origIndex': origIdx,
                };
              } else {
                // If existing is excluded but new one is not, prefer non-excluded (specialist)
                if (existing['isExcluded'] == true && excluded == false) {
                  deduped[key] = <String, dynamic>{
                    'period': p,
                    'isExcluded': excluded,
                    'origIndex': origIdx,
                  };
                }
              }
            }

            for (int i = 0; i < specialistPeriods.length; i++) {
              addRow(specialistPeriods[i], false, i);
            }

            for (int i = 0; i < excludedPeriods.length; i++) {
              addRow(excludedPeriods[i], true, -1);
            }

            final List<Map<String, dynamic>> rows = deduped.values.toList();

            int minutesOfDay(DateTime t) => t.hour * 60 + t.minute;

            rows.sort((Map<String, dynamic> a, Map<String, dynamic> b) {
              final Period pa = a['period'] as Period;
              final Period pb = b['period'] as Period;
              final int c = minutesOfDay(
                pa.from,
              ).compareTo(minutesOfDay(pb.from));
              if (c != 0) return c;
              return minutesOfDay(pa.to).compareTo(minutesOfDay(pb.to));
            });

            return rows.asMap().entries.map((
              MapEntry<int, Map<String, dynamic>> entry,
            ) {
              final int combinedIndex = entry.key;
              final Period period = entry.value['period'] as Period;
              final bool isExcluded = entry.value['isExcluded'] as bool;

              final int? indexInDay = isExcluded
                  ? null
                  : findPeriodIndexInDay(period);
              final int effectiveIndex =
                  indexInDay ?? (isExcluded ? 0 : combinedIndex);

              final String periodKey = '${dayIndex}_$effectiveIndex';
              final bool hasPeriodError =
                  widget.periodErrors?.contains(periodKey) ?? false;

              return _buildPeriodRow(
                context,
                textTheme,
                dayIndex,
                effectiveIndex,
                period,
                hasPeriodError,
                isExcluded: isExcluded,
              );
            }).toList();
          }(),

          if (weekDay.isOpen && widget.onAddPeriod != null)
            Align(
              alignment: context.isRtl
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: TextButton.icon(
                onPressed: disableActions
                    ? null
                    : () => widget.onAddPeriod?.call(dayIndex),
                icon: FaIcon(
                  FontAwesomeIcons.plus,
                  size: 14,
                  color: disableActions ? kGrayColor500 : kPrimaryColor,
                ),
                label: Text(
                  LocaleKeys.add_work_hours.tr(),
                  style: textTheme.bodyMedium?.copyWith(
                    color: disableActions ? kGrayColor500 : kPrimaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      );
    }).toList(),
  );

  Widget _buildDayTitle(WeekDay weekDay, TextTheme textTheme) {
    final Widget statusLine = weekDay.isOpen
        ? (weekDay.periods.isEmpty
              ? const SizedBox.shrink()
              : () {
                  final List<Period> sorted = List<Period>.from(
                    weekDay.periods,
                  );
                  int minutesOfDay(DateTime t) => t.hour * 60 + t.minute;
                  sorted.sort((Period a, Period b) {
                    final int c = minutesOfDay(
                      a.from,
                    ).compareTo(minutesOfDay(b.from));
                    if (c != 0) return c;
                    return minutesOfDay(a.to).compareTo(minutesOfDay(b.to));
                  });

                  return Text(
                    sorted
                        .map(
                          (Period e) =>
                              '${e.from.formatDateToTime(timeFormat: widget.timeFormat)} - ${e.to.formatDateToTime(timeFormat: widget.timeFormat)}',
                        )
                        .join(' . '),
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(
                      color: kDarkWhiteColor400,
                    ),
                  );
                }())
        : Text(
            LocaleKeys.closed.tr(),
            style: textTheme.bodyLarge?.copyWith(color: kRedColor),
          );

    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(weekDay.name.tr().capitalizeFirst, style: textTheme.titleMedium),
        statusLine,
      ],
    );
  }

  Widget _buildPeriodRow(
    BuildContext context,
    TextTheme textTheme,
    int dayIndex,
    int periodIndex,
    Period period,
    bool hasError, {
    bool isExcluded = false,
  }) {
    final bool isShiftCustom = period.type?.isCustomUserShift ?? false;

    final bool disabled = isExcluded;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: hasError ? kRedColor : kTransparent,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          // From time
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap:
                  disabled || widget.isLoading || !widget.isFunctionAccessible
                  ? null
                  : () async {
                      final DateTime? pickedTime =
                          await DateTimeHelper.timeDialogPicker(
                            context: context,
                            title: LocaleKeys.purchase_time.tr(),
                            initialTime: period.from,
                          );
                      if (pickedTime != null) {
                        widget.onTimeChanged?.call(
                          dayIndex,
                          periodIndex,
                          pickedTime,
                          true,
                        );
                      }
                    },
              child: FieldContainer(
                isFrom: true,
                isDisabled: disabled,
                text: period.from.formatDateToTime(
                  timeFormat: widget.timeFormat,
                ),
                time: period.from,
              ),
            ),
          ),

          // To time
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.isLoading || !widget.isFunctionAccessible
                  ? null
                  : () async {
                      final DateTime? pickedTime =
                          await DateTimeHelper.timeDialogPicker(
                            context: context,
                            title: LocaleKeys.purchase_time.tr(),
                            initialTime: period.to,
                          );
                      if (pickedTime != null) {
                        widget.onTimeChanged?.call(
                          dayIndex,
                          periodIndex,
                          pickedTime,
                          false,
                        );
                      }
                    },
              child: FieldContainer(
                isFrom: false,
                isDisabled: disabled,
                text: period.to.formatDateToTime(timeFormat: widget.timeFormat),
                time: period.to,
              ),
            ),
          ),

          // Remove period button / return for excluded
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InkWell(
              onTap: widget.isLoading || !widget.isFunctionAccessible
                  ? null
                  : () {
                      if (isExcluded) {
                        if (period.id != null) {
                          setState(() {
                            _locallyExcluded[dayIndex]?.remove(period.id);
                            if (_locallyExcluded[dayIndex]?.isEmpty ?? true) {
                              _locallyExcluded.remove(dayIndex);
                            }
                          });
                          widget.onReturnExcludedShifts?.call(<String>[
                            period.id!,
                          ]);
                        }
                      } else {
                        // custom user shifts: remove normally
                        if (isShiftCustom) {
                          widget.onRemovePeriod?.call(dayIndex, periodIndex);
                          return;
                        }

                        // salon shift: mark excluded locally so it appears immediately
                        if (period.id != null) {
                          setState(() {
                            _locallyExcluded.putIfAbsent(
                              dayIndex,
                              () => <String>{},
                            );
                            _locallyExcluded[dayIndex]!.add(period.id!);
                          });

                          // notify parent to exclude this salon shift (by id)
                          widget.onExcludeSalonShifts?.call(dayIndex, <String>[
                            period.id!,
                          ]);
                        }
                      }
                    },
              child: FaIcon(
                isExcluded
                    ? FontAwesomeIcons.arrowRotateLeft
                    : FontAwesomeIcons.trashCan,
                color: isExcluded ? kPrimaryColor : kRedColor,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
