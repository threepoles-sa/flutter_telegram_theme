import 'package:auto_size_text/auto_size_text.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/cubit/opening_hours_cubit.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';

class SpecialistWorkingHoursCard extends StatefulWidget {
  final String specialistId;
  final String specialistName;
  final bool isReadOnly;

  const SpecialistWorkingHoursCard({
    required this.specialistId,
    required this.specialistName,
    this.isReadOnly = false,
    super.key,
  });

  @override
  State<SpecialistWorkingHoursCard> createState() =>
      _SpecialistWorkingHoursCardState();
}

class _SpecialistWorkingHoursCardState extends State<SpecialistWorkingHoursCard>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  /// Stable keys for period items to prevent unnecessary rebuilds
  final Map<String, GlobalKey<_AnimatedPeriodItemState>> _periodKeys =
      <String, GlobalKey<_AnimatedPeriodItemState>>{};

  /// Generate a stable key for a period based on day index and period identity
  String _getPeriodKeyId(int dayIndex, int periodIndex, Period period) {
    // Use period.id if available, otherwise use a combination of day + period index + times
    if (period.id != null && period.id!.isNotEmpty) {
      return '${dayIndex}_${period.id}';
    }
    return '${dayIndex}_$periodIndex';
  }

  /// Get or create a GlobalKey for a period
  GlobalKey<_AnimatedPeriodItemState> _getOrCreatePeriodKey(String keyId) =>
      _periodKeys.putIfAbsent(
        keyId,
        () => GlobalKey<_AnimatedPeriodItemState>(),
      );

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Returns true when the specialist's working hours differ from salon defaults.
  ///
  /// Differences considered:
  /// - day open/closed status differs
  /// - different number of periods
  /// - period start/end times differ
  /// - any specialist period has an `id` (custom period)
  bool _hasWorkingHoursChanges(
    List<WeekDay> currentWeekDays,
    List<WeekDay> salonWeekDays,
  ) {
    for (final WeekDay salonDay in salonWeekDays) {
      final WeekDay currentDay = currentWeekDays.firstWhere(
        (WeekDay d) => d.index == salonDay.index,
        orElse: () => const WeekDay(
          index: -1,
          name: '',
          periods: <Period>[],
          isOpen: false,
        ),
      );

      // Missing day is considered changed
      if (currentDay.index == -1) {
        return true;
      }

      if (currentDay.isOpen != salonDay.isOpen) {
        return true;
      }

      if (currentDay.periods.length != salonDay.periods.length) {
        return true;
      }

      for (int i = 0; i < currentDay.periods.length; i++) {
        final Period cPeriod = currentDay.periods[i];
        final Period sPeriod = salonDay.periods.length > i
            ? salonDay.periods[i]
            : cPeriod;

        // If specialist period has an id -> custom
        if (cPeriod.id != null && cPeriod.id!.isNotEmpty) {
          return true;
        }

        // Compare times
        if (cPeriod.from.hour != sPeriod.from.hour ||
            cPeriod.from.minute != sPeriod.from.minute)
          return true;
        if (cPeriod.to.hour != sPeriod.to.hour ||
            cPeriod.to.minute != sPeriod.to.minute)
          return true;
      }
    }

    return false;
  }

  bool _isWorkingNow(List<WeekDay> weekDays) {
    final DateTime now = DateTime.now();
    final int currentWeekDay = now.weekday % 7;
    final TimeOfDay currentTime = TimeOfDay.fromDateTime(now);

    final WeekDay? todaySchedule = weekDays.firstWhere(
      (WeekDay day) => day.index == currentWeekDay,
      orElse: () => const WeekDay(
        index: -1,
        name: '',
        periods: <Period>[],
        isOpen: false,
      ),
    );

    if (todaySchedule == null ||
        todaySchedule.index == -1 ||
        !todaySchedule.isOpen) {
      return false;
    }

    for (final Period period in todaySchedule.periods) {
      final TimeOfDay periodStart = TimeOfDay(
        hour: period.from.hour,
        minute: period.from.minute,
      );
      final TimeOfDay periodEnd = TimeOfDay(
        hour: period.to.hour,
        minute: period.to.minute,
      );

      if (_isTimeBetween(currentTime, periodStart, periodEnd)) {
        return true;
      }
    }

    return false;
  }

  bool _isTimeBetween(TimeOfDay current, TimeOfDay start, TimeOfDay end) {
    final int currentMinutes = current.hour * 60 + current.minute;
    final int startMinutes = start.hour * 60 + start.minute;
    final int endMinutes = end.hour * 60 + end.minute;

    if (endMinutes < startMinutes) {
      return currentMinutes >= startMinutes || currentMinutes <= endMinutes;
    } else {
      return currentMinutes >= startMinutes && currentMinutes <= endMinutes;
    }
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _removeOrExcludePeriod({
    required BuildContext context,
    required Period period,
    required int dayIndex,
    required int periodIndex,
    required String keyId,
  }) {
    final OpeningHoursCubit cubit = context.read<OpeningHoursCubit>();
    final bool isShiftCustom =
        period.type == PeriodType.customUserShift ||
        period.type?.isCustomUserShift == true;

    // Salon shift => exclude by id (matches opening-hours module behavior).
    if (!isShiftCustom && period.id != null && period.id!.isNotEmpty) {
      cubit.excludeSalonShifts(widget.specialistId, <String>[period.id!]);
    } else {
      cubit.removeSpecialistPeriod(widget.specialistId, dayIndex, periodIndex);
    }

    // Clean up the animation key after removal.
    _periodKeys.remove(keyId);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    const BorderRadius radius = BorderRadius.all(Radius.circular(kRadius));

    return BlocListener<OpeningHoursCubit, OpeningHoursState>(
      listenWhen: (OpeningHoursState previous, OpeningHoursState current) =>
          previous.pendingForceUpdateData == null &&
          current.pendingForceUpdateData != null,
      listener: (BuildContext context, OpeningHoursState state) {
        final dynamic pending = state.pendingForceUpdateData;
        if (pending == null) {
          return;
        }

        final String? specialistId = pending.specialistId as String?;
        if (specialistId != null && specialistId == widget.specialistId) {
          _showForceUpdateConfirmationDialog(context, specialistId);
        }
      },
      child: BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
        buildWhen: (OpeningHoursState previous, OpeningHoursState current) =>
            previous.specialistWeekDays[widget.specialistId] !=
                current.specialistWeekDays[widget.specialistId] ||
            previous.weekDays != current.weekDays ||
            previous.isLoadingSpecialists != current.isLoadingSpecialists ||
            previous.isLoadingSalon != current.isLoadingSalon ||
            previous.requestStatus != current.requestStatus ||
            previous.specialistCrossedErrors[widget.specialistId] !=
                current.specialistCrossedErrors[widget.specialistId] ||
            previous.specialistStartTimeErrors[widget.specialistId] !=
                current.specialistStartTimeErrors[widget.specialistId] ||
            previous.specialistEqualTimesErrors[widget.specialistId] !=
                current.specialistEqualTimesErrors[widget.specialistId] ||
            previous.specialistPeriodErrors[widget.specialistId] !=
                current.specialistPeriodErrors[widget.specialistId],
        builder: (BuildContext context, OpeningHoursState state) {
          final bool isLoadingData =
              state.isLoadingSpecialists || state.isLoadingSalon;
          final List<WeekDay> specialistWeekDays =
              state.specialistWeekDays[widget.specialistId] ?? state.weekDays;
          final bool isWorkingNow = _isWorkingNow(specialistWeekDays);
          final bool hasCustomPeriods = _hasWorkingHoursChanges(
            specialistWeekDays,
            state.weekDays,
          );

          final bool disableActions =
              widget.isReadOnly ||
              state.requestStatus.isLoading ||
              isLoadingData;

          // Match opening-hours module visual cue: different border when customized.
          final List<Color> borderColors = hasCustomPeriods
              ? (_isExpanded
                    ? <Color>[kPrimaryColor, kPrimaryColor200]
                    : <Color>[kPrimaryColor200, kPrimaryColor200])
              : <Color>[kWhiteColor200, kWhiteColor200];

          final Color? backgroundColor = hasCustomPeriods
              ? kWhiteColor
              : kWhiteColor100;

          // Validation errors
          final List<String> crossedErrors =
              state.specialistCrossedErrors[widget.specialistId] ?? <String>[];
          final List<String> startTimeErrors =
              state.specialistStartTimeErrors[widget.specialistId] ??
              <String>[];
          final List<String> equalTimesErrors =
              state.specialistEqualTimesErrors[widget.specialistId] ??
              <String>[];
          final Set<String> periodErrors =
              state.specialistPeriodErrors[widget.specialistId] ?? <String>{};

          return Skeletonizer(
            enabled: isLoadingData,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: backgroundColor,
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: borderColors,
                  ),
                  width: hasCustomPeriods ? 1.5 : 1,
                ),
                borderRadius: radius,
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: InfoCard(
                  bodyPadding: EdgeInsets.zero,
                  titlePadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  title: InkWell(
                    onTap: _toggleExpansion,
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Skeleton.keep(
                            child: Text(
                              LocaleKeys.working_hours.tr(),
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const Gap(8),

                        // Working indicator (animated)
                        Skeleton.shade(
                          child: AnimatedContainer(
                            duration: kAnimationDuration,
                            curve: Curves.easeInOut,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isWorkingNow
                                  ? kGreenColor.withValues(alpha: 0.1)
                                  : kWhiteColor300,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isWorkingNow
                                    ? kGreenColor
                                    : kGrayColor500,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              spacing: 8,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                // Animated dot
                                AnimatedContainer(
                                  duration: kAnimationDuration,
                                  curve: Curves.easeInOut,
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: isWorkingNow
                                        ? kGreenColor
                                        : kGrayColor500,
                                    shape: BoxShape.circle,
                                  ),
                                ),

                                // Animated text color / style change
                                AnimatedDefaultTextStyle(
                                  duration: kAnimationDuration,
                                  curve: Curves.easeInOut,
                                  style:
                                      textTheme.bodySmall?.copyWith(
                                        color: isWorkingNow
                                            ? kGreenColor
                                            : kGrayColor500,
                                        fontWeight: FontWeight.w600,
                                      ) ??
                                      const TextStyle(),
                                  child: Text(
                                    isWorkingNow
                                        ? LocaleKeys.working_now.tr()
                                        : LocaleKeys.not_working.tr(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Expand/Collapse button
                        Skeleton.keep(
                          child: IconButton(
                            icon: AnimatedRotation(
                              turns: _isExpanded ? 0 : 0.5,
                              duration: kAnimationDuration,
                              child: const Icon(Icons.expand_more),
                            ),
                            color: colorScheme.primary,
                            onPressed: _toggleExpansion,
                          ),
                        ),
                      ],
                    ),
                  ),
                  body: SizeTransition(
                    sizeFactor: _expandAnimation,
                    axisAlignment: -1.0,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          // Working hours list (show shimmer placeholders while loading data)
                          if (isLoadingData)
                            ..._buildWorkingHoursShimmer(
                              context: context,
                              textTheme: textTheme,
                              colorScheme: colorScheme,
                            )
                          else
                            ...specialistWeekDays.asMap().entries.map(
                              (MapEntry<int, WeekDay> entry) => _buildDayCard(
                                context,
                                entry.key,
                                entry.value,
                                state.weekDays,
                                textTheme,
                                colorScheme,
                                disableActions: disableActions,
                                crossedErrors: crossedErrors,
                                startTimeErrors: startTimeErrors,
                                equalTimesErrors: equalTimesErrors,
                                periodErrors: periodErrors,
                              ),
                            ),
                          // Action buttons row (at the end)
                          if (!widget.isReadOnly && hasCustomPeriods)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: <Widget>[
                                  // Reset button
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: disableActions
                                          ? null
                                          : () {
                                              context
                                                  .read<OpeningHoursCubit>()
                                                  .resetSpecialistToSalonDefaults(
                                                    widget.specialistId,
                                                  );
                                            },
                                      child: Row(
                                        spacing: 8,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          const Icon(Icons.refresh, size: 18),
                                          Flexible(
                                            child: AutoSizeText(
                                              LocaleKeys.reset_to_salon_defaults
                                                  .tr(),
                                              minFontSize: 12,
                                              softWrap: true,
                                              wrapWords: false,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Gap(12),
                                  // Save button
                                  Expanded(
                                    child: IndicatorButton(
                                      isLoading: state.requestStatus.isLoading,
                                      isEnabled: !disableActions,
                                      text: LocaleKeys.save.tr(),
                                      onLoadingText: LocaleKeys.saving_changes
                                          .tr(),
                                      onPressed: () async {
                                        final Either<String, void> result =
                                            await context
                                                .read<OpeningHoursCubit>()
                                                .saveSpecialistWorkingHours(
                                                  widget.specialistId,
                                                );
                                        if (!context.mounted) {
                                          return;
                                        }
                                        result.fold(
                                          (String error) {
                                            final OpeningHoursCubit cubit =
                                                context
                                                    .read<OpeningHoursCubit>();
                                            final dynamic pending = cubit
                                                .state
                                                .pendingForceUpdateData;
                                            final String? pendingSpecialistId =
                                                pending?.specialistId
                                                    as String?;

                                            // If a force-update dialog was triggered for this
                                            // specialist, don't show the generic error snackbar
                                            if (pending == null ||
                                                pendingSpecialistId == null ||
                                                pendingSpecialistId !=
                                                    widget.specialistId) {
                                              context.showErrorSnackBar(
                                                message: error,
                                              );
                                            }
                                          },
                                          (_) {
                                            context.showSuccessSnackBar(
                                              message: LocaleKeys.changes_saved
                                                  .tr(),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Shows a confirmation bottom sheet when specialist shift exceeds salon boundaries.
  void _showForceUpdateConfirmationDialog(
    BuildContext context,
    String specialistId,
  ) => CustomBottomSheet.show(
    context,
    isDismissible: false,
    enableDrag: false,
    title: LocaleKeys.specialist_shift_exceeds_salon_boundary.tr(),
    height: 400,
    widget: (BuildContext sheetContext) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        spacing: 24,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kYellow.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.access_time_rounded,
                size: 48,
                color: kYellow,
              ),
            ),
          ),
          Text(
            LocaleKeys.update_salon_shift_question.tr(),
            style: context.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          SafeArea(
            top: false,
            child: Row(
              spacing: 16,
              children: <Widget>[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<OpeningHoursCubit>().cancelForceUpdate();
                      Navigator.of(sheetContext).pop();
                    },
                    style: kElevatedOutlinedButtonTheme,
                    child: Text(LocaleKeys.cancel.tr()),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();
                      final Either<String, void> result = await context
                          .read<OpeningHoursCubit>()
                          .retryForceUpdateWorkingHours(specialistId);

                      result.fold(
                        (String error) {
                          if (context.mounted) {
                            context.showErrorSnackBar(message: error);
                          }
                        },
                        (_) {
                          if (context.mounted) {
                            context.showSuccessSnackBar(
                              message: LocaleKeys
                                  .specialist_hours_updated_successfully
                                  .tr(),
                            );
                          }
                        },
                      );
                    },
                    child: Text(
                      LocaleKeys.update_salon_shift.tr(),
                      softWrap: true,
                      textAlign: TextAlign.center,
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

  // Keep the placeholder lightweight and consistent with the real layout.
  List<Widget> _buildWorkingHoursShimmer({
    required BuildContext context,
    required TextTheme textTheme,
    required ColorScheme colorScheme,
  }) => List<Widget>.generate(
    7,
    (int index) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  LocaleKeys.day.tr(),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const Switch(value: true, onChanged: null),
              ],
            ),
            Text(
              '08:00 - 12:00 . 13:00 - 17:00',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(color: kDarkWhiteColor500),
            ),
            _buildPeriodRow(
              context,
              index,
              0,
              Period(
                id: '0',
                from: DateTime(2020, 1, 1, 8, 0),
                to: DateTime(2020, 1, 1, 12, 0),
              ),
              GlobalKey<_AnimatedPeriodItemState>(),
              '${index}_0',
              textTheme,
              colorScheme,
              disableActions: true,
              hasError: false,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildDayCard(
    BuildContext context,
    int dayIndex,
    WeekDay day,
    List<WeekDay> salonWeekDays,
    TextTheme textTheme,
    ColorScheme colorScheme, {
    bool disableActions = false,
    List<String> crossedErrors = const <String>[],
    List<String> startTimeErrors = const <String>[],
    List<String> equalTimesErrors = const <String>[],
    Set<String> periodErrors = const <String>{},
  }) {
    final bool hasPeriods = day.periods.isNotEmpty;

    final bool hasDayError =
        crossedErrors.contains(day.name) ||
        startTimeErrors.contains(day.name) ||
        equalTimesErrors.contains(day.name);

    bool dayHasChanges = false;
    if (salonWeekDays.length > dayIndex) {
      final WeekDay salonDay = salonWeekDays[dayIndex];
      if (day.isOpen != salonDay.isOpen) {
        dayHasChanges = true;
      } else if (day.periods.length != salonDay.periods.length) {
        dayHasChanges = true;
      } else {
        for (int pi = 0; pi < day.periods.length; pi++) {
          final Period p = day.periods[pi];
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

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: hasDayError ? kRedColor : kTransparent),
        borderRadius: BorderRadius.circular(kRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          spacing: 12,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Day header with toggle
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Skeleton.keep(
                  child: Text(
                    day.name.tr(),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: day.isOpen ? colorScheme.onSurface : kGrayColor500,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (!widget.isReadOnly && dayHasChanges)
                      IconButton(
                        tooltip: LocaleKeys.reset.tr(),
                        onPressed: disableActions
                            ? null
                            : () {
                                context
                                    .read<OpeningHoursCubit>()
                                    .resetSpecialistDayToSalonDefaults(
                                      widget.specialistId,
                                      dayIndex,
                                    );
                              },
                        icon: const Icon(
                          Icons.history,
                          size: 30,
                          color: kPrimaryColor,
                        ),
                      ),
                    if (!widget.isReadOnly)
                      AnimatedSlidingSwitcher(
                        slideDirection: context.isLtr
                            ? AxisDirection.left
                            : AxisDirection.right,
                        duration: kFastAnimationDuration,
                        child: day.periods.isEmpty
                            ? SizedBox(
                                key: Key('switch_placeholder_$dayIndex'),
                                width: 60,
                                height: 40,
                              )
                            : Switch(
                                key: Key('switch_$dayIndex'),
                                value: day.isOpen,
                                onChanged: disableActions
                                    ? null
                                    : (bool value) {
                                        context
                                            .read<OpeningHoursCubit>()
                                            .changeSpecialistDayStatus(
                                              widget.specialistId,
                                              dayIndex,
                                              value,
                                            );
                                      },
                              ),
                      )
                    else
                      Icon(
                        day.isOpen && hasPeriods
                            ? Icons.check_circle
                            : Icons.cancel,
                        color: day.isOpen && hasPeriods
                            ? kGreenColor
                            : kGrayColor500,
                        size: 20,
                      ),
                  ],
                ),
              ],
            ),

            // Periods list with animations (only show if day is open)
            if (hasPeriods)
              Column(
                children: day.periods.asMap().entries.map((
                  MapEntry<int, Period> entry,
                ) {
                  final String keyId = _getPeriodKeyId(
                    dayIndex,
                    entry.key,
                    entry.value,
                  );
                  final GlobalKey<_AnimatedPeriodItemState> periodKey =
                      _getOrCreatePeriodKey(keyId);

                  // Check if this specific period has an error
                  final String periodErrorKey = '${dayIndex}_${entry.key}';
                  final bool hasPeriodError = periodErrors.contains(
                    periodErrorKey,
                  );

                  return _AnimatedPeriodItem(
                    key: ValueKey<String>(keyId),
                    animationKey: periodKey,
                    onRemove: () {
                      _removeOrExcludePeriod(
                        context: context,
                        period: entry.value,
                        dayIndex: dayIndex,
                        periodIndex: entry.key,
                        keyId: keyId,
                      );
                    },
                    child: _buildPeriodRow(
                      context,
                      dayIndex,
                      entry.key,
                      entry.value,
                      periodKey,
                      keyId,
                      textTheme,
                      colorScheme,
                      disableActions: disableActions,
                      hasError: hasPeriodError,
                    ),
                  );
                }).toList(),
              ),

            // Add period button
            if (!widget.isReadOnly)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(40, 36),
                ),
                onPressed: disableActions
                    ? null
                    : () {
                        context.read<OpeningHoursCubit>().addSpecialistPeriod(
                          widget.specialistId,
                          dayIndex,
                        );
                      },
                child: const Icon(Icons.add, size: 18),
                // label: Text(LocaleKeys.add_work_hours.tr()),
              ),
          ],
        ),
      ),
    );
  }

  /// Returns an icon based on the time of day
  /// Sun for daytime (6 AM - 6 PM), Moon for nighttime
  Widget _getTimeIcon(DateTime time) {
    final int hour = time.hour;
    // Daytime: 6 AM (6) to 6 PM (18)
    return hour >= 6 && hour < 18
        ? Lottie.asset(AppStrings.sunLottie, height: 40, fit: BoxFit.fill)
        : Lottie.asset(AppStrings.moonLottie, height: 40, fit: BoxFit.fill);
  }

  Widget _buildPeriodRow(
    BuildContext context,
    int dayIndex,
    int periodIndex,
    Period period,
    GlobalKey<_AnimatedPeriodItemState> animationKey,
    String keyId,
    TextTheme textTheme,
    ColorScheme colorScheme, {
    bool disableActions = false,
    bool hasError = false,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: hasError
          ? kRedColor.withValues(alpha: 0.05)
          : colorScheme.primaryContainer.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: hasError ? kRedColor : colorScheme.primary,
        width: 1,
      ),
    ),
    child: Row(
      children: <Widget>[
        // From time
        Expanded(
          child: widget.isReadOnly
              ? _buildTimeDisplay(
                  LocaleKeys.from.tr(),
                  period.from,
                  textTheme,
                  colorScheme,
                )
              : _buildTimeSelector(
                  context,
                  LocaleKeys.from.tr(),
                  period.from,
                  () async {
                    if (disableActions) {
                      return;
                    }
                    final DateTime? pickedTime =
                        await DateTimeHelper.timeDialogPicker(
                          context: context,
                          title: LocaleKeys.from.tr(),
                          initialTime: period.from,
                        );
                    if (pickedTime != null && context.mounted) {
                      context.read<OpeningHoursCubit>().setSpecialistTime(
                        specialistId: widget.specialistId,
                        dayIndex: dayIndex,
                        periodIndex: periodIndex,
                        time: pickedTime,
                        isFrom: true,
                      );
                    }
                  },
                  textTheme,
                  colorScheme,
                ),
        ),
        const Gap(12),
        // To time
        Expanded(
          child: widget.isReadOnly
              ? _buildTimeDisplay(
                  LocaleKeys.to.tr(),
                  period.to,
                  textTheme,
                  colorScheme,
                )
              : _buildTimeSelector(
                  context,
                  LocaleKeys.to.tr(),
                  period.to,
                  () async {
                    if (disableActions) {
                      return;
                    }
                    final DateTime? pickedTime =
                        await DateTimeHelper.timeDialogPicker(
                          context: context,
                          title: LocaleKeys.to.tr(),
                          initialTime: period.to,
                        );
                    if (pickedTime != null && context.mounted) {
                      context.read<OpeningHoursCubit>().setSpecialistTime(
                        specialistId: widget.specialistId,
                        dayIndex: dayIndex,
                        periodIndex: periodIndex,
                        time: pickedTime,
                        isFrom: false,
                      );
                    }
                  },
                  textTheme,
                  colorScheme,
                ),
        ),

        // Delete button
        if (!widget.isReadOnly) ...<Widget>[
          const Gap(8),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: kRedColor),
            onPressed: () {
              // Trigger removal animation, then remove from state
              final _AnimatedPeriodItemState? state = animationKey.currentState;
              if (state != null) {
                state.animateRemove();
              } else {
                // Fallback: directly remove if animation state not available
                _removeOrExcludePeriod(
                  context: context,
                  period: period,
                  dayIndex: dayIndex,
                  periodIndex: periodIndex,
                  keyId: keyId,
                );
              }
            },
            tooltip: LocaleKeys.delete.tr(),
          ),
        ],
      ],
    ),
  );

  Widget _buildTimeDisplay(
    String label,
    DateTime time,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) => Column(
    spacing: 4,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(label, style: textTheme.labelMedium?.copyWith(color: kGrayColor500)),

      Row(
        spacing: 4,
        children: <Widget>[
          _getTimeIcon(time),
          Text(
            time.formatDateToTime(),
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    ],
  );

  Widget _buildTimeSelector(
    BuildContext context,
    String label,
    DateTime time,
    VoidCallback onTap,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsetsDirectional.fromSTEB(0, 8, 8, 8),
      child: Column(
        spacing: 4,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: Text(
              label,
              style: textTheme.labelMedium?.copyWith(color: kGrayColor500),
            ),
          ),

          Row(
            children: <Widget>[
              _getTimeIcon(time),

              Text(
                time.formatDateToTime(),
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Animated wrapper for period items with slide + fade animation on insert/remove
class _AnimatedPeriodItem extends StatefulWidget {
  final Widget child;
  final VoidCallback? onRemove;
  final GlobalKey<_AnimatedPeriodItemState>? animationKey;

  const _AnimatedPeriodItem({
    required this.child,
    this.onRemove,
    this.animationKey,
    super.key,
  });

  @override
  State<_AnimatedPeriodItem> createState() => _AnimatedPeriodItemState();
}

class _AnimatedPeriodItemState extends State<_AnimatedPeriodItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;
  bool _isRemoving = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> animateRemove() async {
    if (_isRemoving) {
      return;
    }
    _isRemoving = true;
    await _controller.reverse();
    widget.onRemove?.call();
  }

  @override
  Widget build(BuildContext context) => SlideTransition(
    position: _slideAnimation,
    child: FadeTransition(
      opacity: _fadeAnimation,
      child: ScaleTransition(scale: _scaleAnimation, child: widget.child),
    ),
  );
}
