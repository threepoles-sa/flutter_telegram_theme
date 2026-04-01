import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/widgets/empty_state.dart';
import 'package:salon_template/widgets/premium_overlay.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class HomeMonthlyReportsSection extends StatefulWidget {
  const HomeMonthlyReportsSection({super.key});

  @override
  State<HomeMonthlyReportsSection> createState() =>
      _HomeMonthlyReportsSectionState();
}

class _HomeMonthlyReportsSectionState extends State<HomeMonthlyReportsSection> {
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

  // Return the user's dateFormat with any day-of-month tokens removed.
  // Preserves separators and order so the resulting format matches the
  // user's locale preference but without the day component (e.g. "MMM yyyy").
  String _stripDayFromFormat(String inputFormat) {
    try {
      // Split into letter-token or non-letter-token groups (preserve separators)
      final RegExp tokenRe = RegExp(r'([A-Za-z]+|[^A-Za-z]+)');
      final List<String> parts = tokenRe
          .allMatches(inputFormat)
          .map((Match m) => m.group(0)!)
          .toList();

      final List<String> kept = <String>[];
      for (final String p in parts) {
        // drop tokens that represent day-of-month (e.g. d, dd)
        if (RegExp(r'^[dD]+$').hasMatch(p)) {
          continue;
        }
        kept.add(p);
      }

      // Trim leading/trailing separators left after removing day token
      while (kept.isNotEmpty && RegExp(r'^[^A-Za-z]+$').hasMatch(kept.first)) {
        kept.removeAt(0);
      }
      while (kept.isNotEmpty && RegExp(r'^[^A-Za-z]+$').hasMatch(kept.last)) {
        kept.removeLast();
      }

      final String result = kept.join();
      return result.isEmpty ? 'MMM yyyy' : result;
    } catch (_) {
      return 'MMM yyyy';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (HomeState previous, HomeState current) =>
          previous.purchasesUsers != current.purchasesUsers ||
          previous.isLoadingPurchasesData != current.isLoadingPurchasesData,
      builder: (BuildContext context, HomeState state) {
        final bool isLoading = state.isLoadingPurchasesData;

        // Use user's preferred date format for chart tooltips/labels
        final String dateFormat = context.select<UserSettingsCubit, String>(
          (UserSettingsCubit c) => c.state.userPreferences.dateFormat,
        );

        // Use dummy data during loading, real data otherwise
        final List<RevenueUserData> dataToShow =
            isLoading && state.purchasesUsers.isEmpty
            ? _dummyRevenueUsers()
            : state.purchasesUsers;

        final List<_RevenueUser> users = _resolveUsers(context.appColors, dataToShow);
        final int lineCount = users.length;

        final DateTime now = DateTime.now();
        final DateTimeRange activeRange = DateTimeRange(
          start: DateTime(now.year, 1, 1),
          end: DateTime(now.year, 12, 31),
        );

        return Skeletonizer(
          enabled: isLoading && state.purchasesUsers.isEmpty,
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
                    title: LocaleKeys.performance_monthly.tr(),
                  ),
                ),
                SizedBox(
                  height: 200,
                  child: lineCount == 0 && !isLoading
                      ? EmptyState(title: LocaleKeys.there_is_no_data.tr())
                      : Skeleton.leaf(
                          child: LineChart(
                            _lineChartData(
                              context,
                              users: users,
                              lineCount: lineCount,
                              dateRange: activeRange,
                              tooltipXIndex: _tooltipXIndex,
                              dateFormat: dateFormat,
                            ),
                          ),
                        ).withPremiumOverlay(),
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
    required String dateFormat,
    DateTimeRange? dateRange,
    int? tooltipXIndex,
  }) {
    final String languageCode = context.locale.languageCode;
    final List<DateTime> xValues = _collectXValues(users, dateRange);

    // Limit bottom axis labels to at most 4 evenly spaced titles to avoid overflow
    const int maxBottomTitles = 6;
    final int xCount = xValues.length;
    final Set<int> bottomLabelIndices = <int>{};
    if (xCount > 0) {
      if (xCount <= maxBottomTitles) {
        for (int i = 0; i < xCount; i++) {
          bottomLabelIndices.add(i);
        }
      } else {
        bottomLabelIndices.add(0);
        bottomLabelIndices.add(xCount - 1);
        final double step = (xCount - 1) / (maxBottomTitles - 1);
        for (int i = 1; i < maxBottomTitles - 1; i++) {
          bottomLabelIndices.add((i * step).round().clamp(0, xCount - 1));
        }
      }
    }

    final List<List<double>> rawNumericSeries = users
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

    // mark current month (if present in xValues)
    final DateTime now = DateTime.now();
    final int currentMonthIndex = xValues.indexWhere(
      (DateTime d) => d.year == now.year && d.month == now.month,
    );

    // Build line bars as contiguous segments per user so missing months
    // produce gaps in the drawn line while preserving the full x-axis.
    final List<LineChartBarData> lineBarsData = <LineChartBarData>[];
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

      final Color baseColor = users[index].color;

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
                color: baseColor,
                barWidth: 2.5,
                dotData: FlDotData(
                  show: true,
                  getDotPainter:
                      (FlSpot spot, double _p, LineChartBarData __, int __i) {
                        if (spot.x.toInt() == currentMonthIndex) {
                          return FlDotCirclePainter(
                            radius: 3.5,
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
            color: baseColor,
            barWidth: 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter:
                  (FlSpot spot, double _p, LineChartBarData __, int __i) {
                    if (spot.x.toInt() == currentMonthIndex) {
                      return FlDotCirclePainter(
                        radius: 3.5,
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
      // Fix: force X domain to full xValues range so bottom axis labels
      // are rendered even when some x positions have no spots.
      minX: 0,
      maxX: xValues.isEmpty ? 0 : (xValues.length - 1).toDouble(),
      minY: 0,
      maxY: maxY,
      extraLinesData: currentMonthIndex >= 0
          ? ExtraLinesData(
              verticalLines: <VerticalLine>[
                VerticalLine(
                  x: currentMonthIndex.toDouble(),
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
        handleBuiltInTouches: true,
        touchSpotThreshold: 1000,
        distanceCalculator: (Offset touchPoint, Offset spotPoint) {
          // Prioritize nearest X so tapping anywhere vertically on the chart
          // still resolves to the closest month/point.
          return (touchPoint.dx - spotPoint.dx).abs();
        },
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
            // Use the same `dateFormat` provided by user settings for
            // consistency with other date labels/tooltips in the app.
            final String dateTitle =
                (dateIndex >= 0 && dateIndex < xValues.length)
                ? xValues[dateIndex]
                      .formatDate(
                        dateFormat: _stripDayFromFormat(dateFormat),
                        languageCode: languageCode,
                      )
                      .replaceArabicNumbersWithEnglish
                : '';

            // Build a value list for users that have an actual point at this X.
            // Skip users with no data at the touched month (don’t show 0s).
            final List<Map<String, Object>> rows = <Map<String, Object>>[];
            for (int userIndex = 0; userIndex < users.length; userIndex++) {
              double? value;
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
              if (value != null) {
                rows.add(<String, Object>{'index': userIndex, 'value': value});
              }
            }

            // sort descending by value
            rows.sort(
              (Map<String, Object> a, Map<String, Object> b) =>
                  (b['value'] as double).compareTo(a['value'] as double),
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
                  style: rowTextStyle.copyWith(color: context.appColors.onSurfaceSecondary),
                ),
              );
              children.add(
                TextSpan(
                  text: valueText,
                  style: rowTextStyle.copyWith(color: context.appColors.onSurfaceSecondary),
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
          if (_tooltipXIndex != newIndex) {
            setState(() => _tooltipXIndex = newIndex);
          }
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
              // For purchases chart we show month names only on the bottom axis
              // (e.g. Jan, Feb). This keeps the axis readable for month-by-month data.
              final String label = dt
                  .formatDate(
                    dateFormat: 'MMM', // Short month name (Jan, Feb, etc.)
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
      DateTime cursor = DateTime(
        dateRange.start.year,
        dateRange.start.month,
        1,
      );
      final DateTime endMonth = DateTime(
        dateRange.end.year,
        dateRange.end.month,
        1,
      );
      while (!cursor.isAfter(endMonth)) {
        set.add(cursor);
        cursor = DateTime(cursor.year, cursor.month + 1, 1);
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
      return List<_RevenueUser>.generate(revenueUsers.length, (int index) {
        final RevenueUserData u = revenueUsers[index];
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
    if (parts.isEmpty) {
      return '';
    }
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return (parts[0].characters.first + parts[1].characters.first)
        .toUpperCase();
  }
}
