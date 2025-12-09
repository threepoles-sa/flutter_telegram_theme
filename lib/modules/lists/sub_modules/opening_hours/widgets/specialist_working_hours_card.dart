import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:expansion_tile_group/expansion_tile_group.dart';
import 'package:flutter/material.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/widgets/animated_hours_indicator.dart';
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
  final String timeFormat;
  final bool isExpanded;
  final Function()? onExpansionChanged;
  final Function()? onResetToSalonDefaults;
  final Function(int dayIndex, bool status)? onDayStatusChanged;
  final Function(int dayIndex)? onAddPeriod;
  final Function(int dayIndex, int periodIndex)? onRemovePeriod;
  final Function(int dayIndex, int periodIndex, DateTime time, bool isFrom)?
  onTimeChanged;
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
    this.isExpanded = false,
    this.onExpansionChanged,
    this.onResetToSalonDefaults,
    this.onDayStatusChanged,
    this.onAddPeriod,
    this.onRemovePeriod,
    this.onTimeChanged,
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
          initiallyExpanded: widget.isExpanded,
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

            // Week days list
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
      const SizedBox(width: 12),

      // Specialist info
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              widget.specialist.name,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              widget.specialist.role.name.tr(),
              style: textTheme.bodySmall?.copyWith(color: kDarkWhiteColor500),
            ),
          ],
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

  Widget _buildWeekDaysList(BuildContext context, TextTheme textTheme) =>
      ExpansionTileGroup(
        toggleType: ToggleType.expandOnlyCurrent,
        spaceBetweenItem: 8,
        children: widget.weekDays.map((WeekDay weekDay) {
          final int dayIndex = widget.weekDays.indexOf(weekDay);
          final bool hasError =
              (widget.crossedErrors?.contains(weekDay.name) ?? false) ||
              (widget.startTimeErrors?.contains(weekDay.name) ?? false) ||
              (widget.equalTimesErrors?.contains(weekDay.name) ?? false);

          return ExpansionTileOutlined(
            initiallyExpanded: false,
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
            children: <Widget>[
              // Periods list
              ...weekDay.periods.asMap().entries.map((
                MapEntry<int, Period> entry,
              ) {
                final int periodIndex = entry.key;
                final Period period = entry.value;
                final String periodKey = '${dayIndex}_$periodIndex';
                final bool hasPeriodError =
                    widget.periodErrors?.contains(periodKey) ?? false;

                return _buildPeriodRow(
                  context,
                  textTheme,
                  dayIndex,
                  periodIndex,
                  period,
                  hasPeriodError,
                );
              }),

              // Add period button
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.isLoading || !widget.isFunctionAccessible
                    ? null
                    : () => widget.onAddPeriod?.call(dayIndex),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: RichText(
                    text: TextSpan(
                      style: textTheme.titleMedium?.copyWith(
                        color: kPrimaryColor,
                        fontWeight: FontWeight.w400,
                      ),
                      children: <InlineSpan>[
                        const WidgetSpan(child: Icon(Icons.add)),
                        TextSpan(text: ' ${LocaleKeys.add_work_hours.tr()}'),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      );

  Widget _buildDayTitle(WeekDay weekDay, TextTheme textTheme) {
    if (weekDay.isOpen && weekDay.periods.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const SizedBox(height: 16),
          Text(weekDay.name.tr().capitalizeFirst, style: textTheme.titleMedium),
          const SizedBox(height: 16),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(weekDay.name.tr().capitalizeFirst, style: textTheme.titleMedium),
        const SizedBox(height: 8),
        weekDay.isOpen
            ? Text(
                weekDay.periods
                    .map(
                      (Period e) =>
                          '${e.from.formatDateToTime(timeFormat: widget.timeFormat)} - ${e.to.formatDateToTime(timeFormat: widget.timeFormat)}',
                    )
                    .join(' . '),
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyLarge?.copyWith(color: kDarkWhiteColor400),
              )
            : Text(
                LocaleKeys.closed.tr(),
                style: textTheme.bodyLarge?.copyWith(color: kRedColor),
              ),
      ],
    );
  }

  Widget _buildPeriodRow(
    BuildContext context,
    TextTheme textTheme,
    int dayIndex,
    int periodIndex,
    Period period,
    bool hasError,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: Border.all(color: hasError ? kRedColor : kTransparent, width: 1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        // From time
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
            child: _FieldContainer(
              isFrom: true,
              text: period.from.formatDateToTime(timeFormat: widget.timeFormat),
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
            child: _FieldContainer(
              isFrom: false,
              text: period.to.formatDateToTime(timeFormat: widget.timeFormat),
            ),
          ),
        ),

        // Remove period button
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.isLoading || !widget.isFunctionAccessible
              ? null
              : () => widget.onRemovePeriod?.call(dayIndex, periodIndex),
          child: const Icon(Icons.delete_outlined, color: kRedColor),
        ),
      ],
    ),
  );
}

class _FieldContainer extends StatelessWidget {
  final bool isFrom;
  final String text;

  const _FieldContainer({required this.isFrom, required this.text});

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      // Title
      Text(
        isFrom ? LocaleKeys.from.tr() : LocaleKeys.to.tr(),
        style: context.textTheme.titleSmall?.copyWith(
          color: kDarkWhiteColor500,
          fontWeight: FontWeight.w400,
        ),
      ),

      // Time value
      Container(
        decoration: kInputDecoration,
        height: 50,
        margin: const EdgeInsetsDirectional.only(
          end: 8.0,
          top: 0.0,
          bottom: 16.0,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          style: context.textTheme.titleSmall?.copyWith(
            color: kBlackColor900,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    ],
  );
}
