import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/modules/lists/sub_modules/purchases/widgets/purchases_quick_filter.dart'
    show QuickDateFilter;
import 'package:salon_template/widgets/app_choice_chip.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/widgets/avatar.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class HomeRevenueSection extends StatefulWidget {
  const HomeRevenueSection({super.key});

  @override
  State<HomeRevenueSection> createState() => _HomeRevenueSectionState();
}

class _HomeRevenueSectionState extends State<HomeRevenueSection> {
  int? _tooltipXIndex;

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Generate dummy revenue users for skeleton loading
  List<RevenueUserData> _dummyRevenueUsers() {
    final DateTime now = DateTime.now();
    return List<RevenueUserData>.generate(
      3,
      (int userIndex) => RevenueUserData(
        user: User(name: 'User ${userIndex + 1}'),
        series: List<RevenuePoint>.generate(
          7,
          (int dayIndex) => RevenuePoint(
            time: now.subtract(Duration(days: 6 - dayIndex)),
            value: 0,
          ),
        ),
      ),
    );
  }

  DateTimeRange _quickDateRange(QuickDateFilter filter, DateTime now) {
    switch (filter) {
      case QuickDateFilter.currentWeek:
        // Current calendar week (Sun -> Sat), so remaining days are visible
        // Dart's DateTime.weekday: Mon=1 .. Sun=7. Compute offset so Sunday => 0
        final int weekDayIndex = now.weekday % 7; // Sunday -> 0
        final DateTime start = _dateOnly(
          now.subtract(Duration(days: weekDayIndex)),
        );
        final DateTime end = start.add(const Duration(days: 6));
        return DateTimeRange(start: start, end: end);
      case QuickDateFilter.currentMonth:
        // Full current month so remaining dates are visible with empty values
        final DateTime start = DateTime(now.year, now.month, 1);
        final DateTime end = DateTime(now.year, now.month + 1, 0);
        return DateTimeRange(start: start, end: end);
      default:
        // Fallback to current calendar week (Sun -> Sat)
        final int weekDayIndex = now.weekday % 7;
        final DateTime start = _dateOnly(
          now.subtract(Duration(days: weekDayIndex)),
        );
        final DateTime end = start.add(const Duration(days: 6));
        return DateTimeRange(start: start, end: end);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (HomeState previous, HomeState current) =>
          previous.revenueQuickFilter != current.revenueQuickFilter ||
          previous.focusedRevenueUserIndices !=
              current.focusedRevenueUserIndices ||
          previous.revenueUsers != current.revenueUsers ||
          previous.isLoadingRevenueData != current.isLoadingRevenueData,
      builder: (BuildContext context, HomeState state) {
        final QuickDateFilter effectiveFilter = state.revenueQuickFilter;
        final List<int> focusedIndices = state.focusedRevenueUserIndices;
        final bool isLoading = state.isLoadingRevenueData;

        // Use user's preferred date format for chart tooltips/labels
        final String dateFormat = context.select<UserSettingsCubit, String>(
          (UserSettingsCubit c) => c.state.userPreferences.dateFormat,
        );

        // Use dummy data during loading, real data otherwise
        final List<RevenueUserData> dataToShow =
            isLoading && state.revenueUsers.isEmpty
            ? _dummyRevenueUsers()
            : state.revenueUsers;

        final List<_RevenueUser> users = _resolveUsers(context.appColors, dataToShow);
        final int lineCount = users.length;

        final DateTimeRange? activeRange = _quickDateRange(
          effectiveFilter,
          DateTime.now(),
        );

        return Skeletonizer(
          enabled: isLoading && state.revenueUsers.isEmpty,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.appColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.appColors.outlineVariant),
            ),
            child: Column(
              spacing: 16,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Skeleton.keep(
                  child: HomeSectionHeader(
                    title: LocaleKeys.daily_revenue.tr(),
                    children: <Widget>[
                      AppChoiceChip(
                        icon: const Text(
                          '7',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        selected:
                            effectiveFilter == QuickDateFilter.currentWeek,
                        backgroundColor: context.appColors.surfaceContainerHigh,
                        selectedColor: context.appColors.primary,
                          labelColor: effectiveFilter == QuickDateFilter.currentWeek
                              ? Colors.black
                              : context.appColors.onSurface,
                        onSelected: (bool selected) {
                          if (selected) {
                            context.read<HomeCubit>().setRevenueQuickFilter(
                              QuickDateFilter.currentWeek,
                            );
                          }
                        },
                        label: Text(LocaleKeys.current_week.tr()),
                        hideLabelWhenUnselected: true,
                      ),
                      const SizedBox(width: 8),
                      AppChoiceChip(
                        icon: const Text(
                          '30',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        selected:
                            effectiveFilter == QuickDateFilter.currentMonth,
                        backgroundColor: context.appColors.surfaceContainerHigh,
                        selectedColor: context.appColors.primary,
                          labelColor: effectiveFilter == QuickDateFilter.currentMonth
                              ? Colors.black
                              : context.appColors.onSurface,
                        onSelected: (bool selected) {
                          if (selected) {
                            context.read<HomeCubit>().setRevenueQuickFilter(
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
                SizedBox(
                  height: 200,
                  child: lineCount == 0 && !isLoading
                      ? Center(
                          child: EmptyState(
                            title: LocaleKeys.there_is_no_data.tr(),
                          ),
                        )
                      : Skeleton.leaf(
                          child: LineChart(
                            _lineChartData(
                              context,
                              users: users,
                              lineCount: lineCount,
                              dateRange: activeRange,
                              focusedIndices: focusedIndices,
                              tooltipXIndex: _tooltipXIndex,
                              dateFormat: dateFormat,
                            ),
                          ),
                        ).withPremiumOverlay(),
                ),

                if (lineCount > 0)
                  Center(
                    child: SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: lineCount,
                        shrinkWrap: true,
                        separatorBuilder: (_, __) => kGap10,
                        itemBuilder: (BuildContext context, int index) {
                          final _RevenueUser user = users[index];
                          final bool singleUser = lineCount == 1;
                          final bool isFocused =
                              singleUser || focusedIndices.contains(index);
                          final VoidCallback? onTap = singleUser
                              ? null
                              : () => context
                                    .read<HomeCubit>()
                                    .setFocusedRevenueUserIndex(index);

                          return _UserAvatarChip(
                            user: user,
                            isFocused: isFocused,
                            onTap: onTap,
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  LineChartData _lineChartData(
    BuildContext context, {
    required List<_RevenueUser> users,
    required int lineCount,
    DateTimeRange? dateRange,
    required List<int> focusedIndices,
    int? tooltipXIndex,
    required String dateFormat,
  }) {
    final String languageCode = context.locale.languageCode;
    final List<DateTime> xValues = _collectXValues(users, dateRange);

    // Limit bottom axis labels to at most 4 evenly spaced titles to avoid overflow
    const int maxBottomTitles = 4;
    final int xCount = xValues.length;
    final Set<int> bottomLabelIndices = <int>{};
    if (xCount > 0) {
      if (xCount <= maxBottomTitles) {
        for (int i = 0; i < xCount; i++) bottomLabelIndices.add(i);
      } else {
        bottomLabelIndices.add(0);
        bottomLabelIndices.add(xCount - 1);
        final double step = (xCount - 1) / (maxBottomTitles - 1);
        for (int i = 1; i < maxBottomTitles - 1; i++) {
          bottomLabelIndices.add((i * step).round().clamp(0, xCount - 1));
        }
      }
    }

    // Determine which users should contribute to chart calculations.
    final List<_RevenueUser> visibleUsers = focusedIndices.isEmpty
        ? users
        : users
              .asMap()
              .entries
              .where(
                (MapEntry<int, _RevenueUser> e) =>
                    focusedIndices.contains(e.key),
              )
              .map((MapEntry<int, _RevenueUser> e) => e.value)
              .toList();

    final List<List<double>> rawNumericSeries = visibleUsers
        .map(
          (_RevenueUser e) => e.series
              .where(
                (RevenuePoint p) =>
                    dateRange == null ||
                    (_dateOnly(p.time).isAfter(
                          dateRange.start.subtract(const Duration(days: 1)),
                        ) &&
                        _dateOnly(
                          p.time,
                        ).isBefore(dateRange.end.add(const Duration(days: 1)))),
              )
              .map((RevenuePoint p) => p.value)
              .toList(),
        )
        .toList();
    final double interval = _yInterval(rawNumericSeries);
    final double maxY = _maxY(rawNumericSeries, interval);

    // find index of today (if it's inside the x-axis values)
    final int todayIndex = xValues.indexWhere(
      (DateTime d) => _dateOnly(d) == _dateOnly(DateTime.now()),
    );

    // Build line bars as contiguous segments per user so the line is NOT
    // drawn across dates where a user has no data (gap), while the x-axis
    // still shows all dates from `xValues`.
    final List<LineChartBarData> lineBarsData = <LineChartBarData>[];
    // Map each user index to the list of bar indices in `lineBarsData`
    // that belong to that user (segments). Used later for tooltip lookup.
    final List<List<int>> userBarIndices = List<List<int>>.generate(
      lineCount,
      (_) => <int>[],
    );

    for (int index = 0; index < lineCount; index++) {
      final List<RevenuePoint> series = users[index].series
          .where(
            (RevenuePoint p) =>
                dateRange == null ||
                (_dateOnly(p.time).isAfter(
                      dateRange.start.subtract(const Duration(days: 1)),
                    ) &&
                    _dateOnly(
                      p.time,
                    ).isBefore(dateRange.end.add(const Duration(days: 1)))),
          )
          .toList();

      final Map<DateTime, double> valueByDate = <DateTime, double>{
        for (final RevenuePoint p in series) _dateOnly(p.time): p.value,
      };

      final bool hasActiveSelection = focusedIndices.isNotEmpty;
      final bool isFocused = focusedIndices.contains(index);

      // When at least one user is selected, hide all non-selected users from the chart
      if (hasActiveSelection && !isFocused) {
        // leave userBarIndices[index] empty so tooltip will show 0 for hidden users
        continue;
      }

      final Color baseColor = users[index].color;
      final Color lineColor = baseColor;

      // Build contiguous segments of FlSpots where data exists; missing
      // dates create gaps because no spot is emitted for that x index.
      List<FlSpot> currentSegment = <FlSpot>[];
      for (int xi = 0; xi < xValues.length; xi++) {
        final DateTime dt = xValues[xi];
        if (valueByDate.containsKey(dt)) {
          currentSegment.add(FlSpot(xi.toDouble(), valueByDate[dt]!));
        } else {
          if (currentSegment.isNotEmpty) {
            userBarIndices[index].add(lineBarsData.length);
            lineBarsData.add(
              LineChartBarData(
                spots: List<FlSpot>.from(currentSegment),
                isCurved: true,
                preventCurveOverShooting: true,
                color: lineColor,
                barWidth: isFocused ? 3.5 : 2.5,
                dotData: FlDotData(
                  show: true,
                  getDotPainter:
                      (
                        FlSpot spot,
                        double _percent,
                        LineChartBarData __,
                        int __index,
                      ) {
                        if (spot.x.toInt() == todayIndex) {
                          return FlDotCirclePainter(
                            radius: isFocused ? 4.0 : 3.0,
                            color: baseColor,
                            strokeWidth: 1,
                            strokeColor: context.appColors.surface,
                          );
                        }
                        return FlDotCirclePainter(
                          radius: 0,
                          color: Colors.transparent,
                        );
                      },
                ),
              ),
            );
            currentSegment = <FlSpot>[];
          }
        }
      }

      if (currentSegment.isNotEmpty) {
        userBarIndices[index].add(lineBarsData.length);
        lineBarsData.add(
          LineChartBarData(
            spots: List<FlSpot>.from(currentSegment),
            isCurved: true,
            preventCurveOverShooting: true,
            color: lineColor,
            barWidth: isFocused ? 3.5 : 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter:
                  (
                    FlSpot spot,
                    double _percent,
                    LineChartBarData __,
                    int __index,
                  ) {
                    if (spot.x.toInt() == todayIndex) {
                      return FlDotCirclePainter(
                        radius: isFocused ? 4.0 : 3.0,
                        // color: baseColor,
                        strokeWidth: 1,
                        strokeColor: context.appColors.surface,
                      );
                    }
                    return FlDotCirclePainter(
                      radius: 0,
                      color: Colors.transparent,
                    );
                  },
            ),
          ),
        );
      }
    }

    final List<ShowingTooltipIndicators> showingIndicators =
        tooltipXIndex == null
        ? <ShowingTooltipIndicators>[]
        : List<ShowingTooltipIndicators>.generate(lineBarsData.length, (
            int barIndex,
          ) {
            final LineChartBarData bar = lineBarsData[barIndex];
            final List<LineBarSpot> spotsAtX = bar.spots
                .where((FlSpot spot) => spot.x.toInt() == tooltipXIndex)
                .map((FlSpot spot) => LineBarSpot(bar, barIndex, spot))
                .toList();
            return ShowingTooltipIndicators(spotsAtX);
          });

    return LineChartData(
      // ensure the chart's X-axis covers the full computed domain so
      // bottom titles render even when there are gaps/no spots at some
      // x indices (we keep xValues as the authoritative domain)
      minX: 0,
      maxX: xValues.isEmpty ? 0 : (xValues.length - 1).toDouble(),
      minY: 0,
      maxY: maxY,
      extraLinesData: todayIndex >= 0
          ? ExtraLinesData(
              verticalLines: <VerticalLine>[
                VerticalLine(
                  x: todayIndex.toDouble(),
                  color: context.appColors.onSurface.withValues(alpha: 0.08),
                  strokeWidth: 1,
                  dashArray: <int>[4, 4],
                ),
              ],
            )
          : const ExtraLinesData(),
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      lineTouchData: LineTouchData(
        enabled: true,
        // enable built-in touches so the chart renders the tooltip reliably on tap
        handleBuiltInTouches: true,
        // allow tapping anywhere vertically — resolve nearest X by horizontal distance
        touchSpotThreshold: 1000,
        distanceCalculator: (Offset touchPoint, Offset spotPoint) =>
            (touchPoint.dx - spotPoint.dx).abs(),
        touchTooltipData: LineTouchTooltipData(
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipColor: (_) => context.appColors.surface,
          getTooltipItems: (List<LineBarSpot> touchedSpots) {
            if (touchedSpots.isEmpty) {
              return <LineTooltipItem>[];
            }

            // determine the touched x index (date)
            final int dateIndex = touchedSpots.first.x.toInt();
            final String dateTitle =
                (dateIndex >= 0 && dateIndex < xValues.length)
                ? xValues[dateIndex]
                      .formatDate(
                        dateFormat: dateFormat,
                        languageCode: languageCode,
                      )
                      .replaceArabicNumbersWithEnglish
                : '';

            // Build a value list for ALL users (default to 0 when no spot at that x).
            // Because each user may be split into multiple bar segments, scan
            // the segments assigned to that user to find a matching spot.
            final List<Map<String, Object>> rows = <Map<String, Object>>[];
            for (int userIndex = 0; userIndex < users.length; userIndex++) {
              double value = 0.0;
              if (userIndex < userBarIndices.length) {
                for (final int barIdx in userBarIndices[userIndex]) {
                  if (barIdx >= 0 && barIdx < lineBarsData.length) {
                    final LineChartBarData bar = lineBarsData[barIdx];
                    final List<FlSpot> matches = bar.spots
                        .where((FlSpot s) => s.x.toInt() == dateIndex)
                        .toList();
                    if (matches.isNotEmpty) {
                      value = matches.first.y;
                      break;
                    }
                  }
                }
              }
              rows.add(<String, Object>{'index': userIndex, 'value': value});
            }

            // sort descending by value
            rows.sort(
              (a, b) => (b['value'] as double).compareTo(a['value'] as double),
            );

            // Build enhanced tooltip:
            // - date header
            // - color-coded rows for each user

            final TextStyle headerStyle =
                context.textTheme.bodySmall?.copyWith(
                  color: context.appColors.onSurface,
                  fontWeight: FontWeight.w700,
                ) ??
                TextStyle(color: context.appColors.onSurface, fontWeight: FontWeight.w700);

            final TextStyle rowTextStyle =
                context.textTheme.bodySmall?.copyWith(
                  color: context.appColors.onSurface,
                  fontWeight: FontWeight.w500,
                ) ??
                TextStyle(color: context.appColors.onSurface, fontWeight: FontWeight.w500);

            final StringBuffer textBuffer = StringBuffer()..writeln(dateTitle);

            final List<TextSpan> children = <TextSpan>[];

            for (int i = 0; i < rows.length; i++) {
              final int userIndex = rows[i]['index'] as int;
              final double value = rows[i]['value'] as double;
              final _RevenueUser user = users[userIndex];
              final Color bulletColor = value <= 0
                  ? user.color.withValues(alpha: 0.5)
                  : user.color;
              final String valueText = _formatTooltipAmount(value);
              children.add(
                TextSpan(
                  text: '● ',
                  style: rowTextStyle.copyWith(color: bulletColor),
                ),
              );
              children.add(
                TextSpan(
                  text: '${user.name}: ',
                  style: rowTextStyle.copyWith(color: context.appColors.onSurface),
                ),
              );
              children.add(
                TextSpan(
                  text: valueText,
                  style: rowTextStyle.copyWith(color: context.appColors.onSurface),
                ),
              );
              if (i != rows.length - 1) {
                children.add(const TextSpan(text: '\n'));
              }
            }

            final List<LineTooltipItem> items = <LineTooltipItem>[
              LineTooltipItem(
                textBuffer.toString(),
                headerStyle,
                children: children,
              ),
            ];

            // Keep list length compatible with touched spots to avoid
            // renderer edge-cases in some fl_chart versions.
            for (int i = 1; i < touchedSpots.length; i++) {
              items.add(
                LineTooltipItem(
                  '',
                  headerStyle.copyWith(color: Colors.transparent),
                ),
              );
            }

            return items;
          },
        ),
        touchCallback: (FlTouchEvent event, LineTouchResponse? response) {
          // only react to valid responses with spots; avoid clearing tooltip on intermediate events
          if (response == null ||
              response.lineBarSpots == null ||
              response.lineBarSpots!.isEmpty) {
            if (_tooltipXIndex != null) setState(() => _tooltipXIndex = null);
            return;
          }

          final int newIndex = response.lineBarSpots!.first.x.toInt();
          if (_tooltipXIndex != newIndex)
            setState(() => _tooltipXIndex = newIndex);
        },
      ),
      titlesData: FlTitlesData(
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: interval,
            reservedSize: 44,
            getTitlesWidget: (double value, TitleMeta meta) => Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                _formatAmount(value),
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.appColors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: (double value, TitleMeta meta) {
              final List<DateTime> xValues = _collectXValues(users, dateRange);
              final int index = value.toInt();
              if (index < 0 || index >= xValues.length) {
                return const SizedBox.shrink();
              }
              // Show only selected bottom labels to avoid overcrowding
              if (!bottomLabelIndices.contains(index)) {
                return const SizedBox.shrink();
              }
              final DateTime dt = xValues[index];
              // If the visible range is 7 days or less, show short weekday names
              final bool showWeekdayShort =
                  dateRange != null && dateRange.duration.inDays <= 7;
              final String label = showWeekdayShort
                  ? dt
                        .formatDate(
                          dateFormat: 'E', // Short weekday (Mon, Tue, etc.)
                          languageCode: languageCode,
                        )
                        .replaceArabicNumbersWithEnglish
                  : dt
                        .formatDate(
                          dateFormat:
                              'dd MMM', // Day and month (01 Jan, 02 Jan, etc.)
                          languageCode: languageCode,
                        )
                        .replaceArabicNumbersWithEnglish;

              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  label,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.appColors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      showingTooltipIndicators: showingIndicators,
      lineBarsData: lineBarsData,
    );
  }

  List<DateTime> _collectXValues(
    List<_RevenueUser> users,
    DateTimeRange? dateRange,
  ) {
    final Set<DateTime> set = <DateTime>{};

    if (dateRange != null) {
      final DateTime start = _dateOnly(dateRange.start);
      final DateTime end = _dateOnly(dateRange.end);
      final int totalDays = end.difference(start).inDays;
      for (int i = 0; i <= totalDays; i++) {
        set.add(start.add(Duration(days: i)));
      }
    }

    for (final _RevenueUser u in users) {
      for (final RevenuePoint p in u.series) {
        final DateTime key = _dateOnly(p.time);
        if (dateRange == null ||
            (!key.isBefore(dateRange.start) && !key.isAfter(dateRange.end))) {
          set.add(key);
        }
      }
    }
    final List<DateTime> list = set.toList()
      ..sort((DateTime a, DateTime b) => a.compareTo(b));
    return list;
  }

  List<_RevenueUser> _resolveUsers(
    AppColors colors,
    List<RevenueUserData> revenueUsers,
  ) {
    final List<Color> palette = <Color>[
      colors.primary,
      colors.error,
      colors.tertiary,
      colors.secondary,
      colors.primaryContainer,
      colors.outlineVariant,
    ];

    if (revenueUsers.isNotEmpty) {
      // Keep original list unchanged — operate on a local mutable copy.
      final List<RevenueUserData> ordered = List<RevenueUserData>.from(
        revenueUsers,
      );

      // Move explicit salon entry (if present) to the front so it appears
      // first in UI and receives the first palette color.
      final int salonIndex = ordered.indexWhere(
        (RevenueUserData r) => r.isSalon,
      );

      if (salonIndex > 0) {
        final RevenueUserData salonItem = ordered.removeAt(salonIndex);
        ordered.insert(0, salonItem);
      }

      return List<_RevenueUser>.generate(ordered.length, (int index) {
        final RevenueUserData u = ordered[index];
        return _RevenueUser(
          name: u.user.name,
          color: palette[index % palette.length],
          avatar: u.user.imgUrl,
          series: u.series,
        );
      });
    }

    return <_RevenueUser>[];
  }

  double _maxY(List<List<double>> series, double interval) {
    double maxValue = 0;
    for (final List<double> line in series) {
      for (final double value in line) {
        if (value > maxValue) {
          maxValue = value;
        }
      }
    }

    if (maxValue <= 0) {
      return interval * 4; // reasonable fallback
    }

    // Round up to the nearest interval to make chart ticks align nicely
    final double steps = (maxValue / interval).ceilToDouble();
    return math.max(steps * interval, interval * 4);
  }

  double _yInterval(List<List<double>> series) {
    // Compute a "nice" interval based on the data magnitude and desired steps
    double maxValue = 0;
    for (final List<double> line in series) {
      for (final double value in line) {
        if (value > maxValue) {
          maxValue = value;
        }
      }
    }

    if (maxValue <= 0) {
      return 1;
    }

    const double targetSteps = 4;
    final double raw = maxValue / targetSteps;

    // Nice number algorithm: use 1, 2, 5, or 10 multipliers of a power of ten
    final double exponent = math.pow(10, math.log(raw) ~/ math.ln10).toDouble();
    final double fraction = raw / exponent;
    double niceFraction;
    if (fraction <= 1) {
      niceFraction = 1;
    } else if (fraction <= 2) {
      niceFraction = 2;
    } else if (fraction <= 5) {
      niceFraction = 5;
    } else {
      niceFraction = 10;
    }

    return niceFraction * exponent;
  }

  String _formatAmount(double value) {
    if (value >= 1000) {
      final double k = value / 1000;
      final String formatted = k % 1 == 0
          ? k.toStringAsFixed(0)
          : k.toStringAsFixed(1);
      return '${formatted}K';
    }
    return value.toStringAsFixed(0);
  }

  String _formatTooltipAmount(double value) {
    final bool hasFraction = value != value.truncateToDouble();
    final String raw = hasFraction
        ? value.toStringAsFixed(2)
        : value.toStringAsFixed(0);
    final List<String> parts = raw.split('.');
    final String whole = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (Match _) => ',',
    );
    if (parts.length == 1 || parts[1] == '00') {
      return whole;
    }
    return '$whole.${parts[1]}';
  }
}

class _RevenueUser {
  final String name;
  final Color color;
  final List<RevenuePoint> series;
  final String? avatar;

  const _RevenueUser({
    required this.name,
    required this.color,
    required this.series,
    this.avatar,
  });

  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1)
      return parts.first.characters.take(2).toString().toUpperCase();
    return (parts[0].characters.first + parts[1].characters.first)
        .toUpperCase();
  }
}

class _UserAvatarChip extends StatelessWidget {
  final _RevenueUser user;
  final bool isFocused;
  final VoidCallback? onTap;

  const _UserAvatarChip({
    required this.user,
    required this.isFocused,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String? specialistAvatar = user.avatar;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Opacity(
        opacity: isFocused ? 1.0 : 0.6,
        child: Avatar(
          size: 36,
          backgroundColor: context.appColors.surface,
          imageUrl: specialistAvatar,
          border: Border.all(color: user.color, width: 3),
          name: user.name,
          textStyle: context.appTextStyles.bodyLarge.copyWith(
            color: context.appColors.onSurface,
          ),
        ),
      ),
    );
  }
}
