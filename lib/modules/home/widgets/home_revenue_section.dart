import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:intl/intl.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

class HomeRevenueSection extends StatefulWidget {
  final List<RevenueUserData> users;

  const HomeRevenueSection({this.users = const <RevenueUserData>[], super.key});

  @override
  State<HomeRevenueSection> createState() => _HomeRevenueSectionState();
}

class _HomeRevenueSectionState extends State<HomeRevenueSection> {
  int? _focusedUserIndex;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<_RevenueUser> users = _resolveUsers(colors);
    final int lineCount = users.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          HomeSectionHeader(title: LocaleKeys.revenue.tr()),

          SizedBox(
            height: 200,
            child: LineChart(
              _lineChartData(context, users: users, lineCount: lineCount),
            ),
          ),

          Center(
            child: SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: lineCount,
                shrinkWrap: true,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (BuildContext context, int index) {
                  final _RevenueUser user = users[index];
                  final bool isFocused = _focusedUserIndex == index;
                  return _UserAvatarChip(
                    user: user,
                    isFocused: isFocused,
                    onTap: () {
                      setState(() {
                        _focusedUserIndex = isFocused ? null : index;
                      });
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  LineChartData _lineChartData(
    BuildContext context, {
    required List<_RevenueUser> users,
    required int lineCount,
  }) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final List<DateTime> xValues = _collectXValues(users);
    final Map<DateTime, int> xIndex = <DateTime, int>{
      for (int i = 0; i < xValues.length; i++) xValues[i]: i,
    };

    final List<List<double>> rawNumericSeries = users
        .map((e) => e.series.map((p) => p.value).toList())
        .toList();
    final double interval = _yInterval(rawNumericSeries);
    final double maxY = _maxY(rawNumericSeries, interval);

    return LineChartData(
      minY: 0,
      maxY: maxY,
      gridData: FlGridData(show: false),
      borderData: FlBorderData(show: false),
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
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurface.withOpacity(0.6),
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
              final List<DateTime> xValues = _collectXValues(users);
              final int index = value.toInt();
              if (index < 0 || index >= xValues.length) {
                return const SizedBox.shrink();
              }
              final DateTime dt = xValues[index];
              final String label = DateFormat.MMM().format(dt);
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface.withOpacity(0.7),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      lineBarsData: List<LineChartBarData>.generate(lineCount, (int index) {
        final List<RevenuePoint> series = users[index].series;
        final List<FlSpot> spots = <FlSpot>[];
        for (final RevenuePoint p in series) {
          final int? xi = xIndex[p.time];
          if (xi == null) continue;
          spots.add(FlSpot(xi.toDouble(), p.value));
        }
        final bool hasFocus = _focusedUserIndex != null;
        final bool isFocused = _focusedUserIndex == index;
        final Color baseColor = users[index].color;
        final Color lineColor = hasFocus && !isFocused
            ? baseColor.withOpacity(0.2)
            : baseColor;

        return LineChartBarData(
          spots: spots,
          isCurved: true,
          color: lineColor,
          barWidth: isFocused ? 3.5 : 2.5,
          dotData: FlDotData(show: false),
        );
      }),
    );
  }

  List<DateTime> _collectXValues(List<_RevenueUser> users) {
    final Set<DateTime> set = <DateTime>{};
    for (final _RevenueUser u in users) {
      for (final RevenuePoint p in u.series) {
        set.add(p.time);
      }
    }
    final List<DateTime> list = set.toList()
      ..sort((DateTime a, DateTime b) => a.compareTo(b));
    return list;
  }

  List<_RevenueUser> _resolveUsers(ColorScheme colors) {
    final List<Color> palette = <Color>[
      colors.primary,
      colors.error,
      colors.tertiary,
      colors.secondary,
      colors.primaryContainer,
      colors.outline,
    ];

    if (widget.users.isNotEmpty) {
      return List<_RevenueUser>.generate(widget.users.length, (int index) {
        final RevenueUserData u = widget.users[index];
        return _RevenueUser(
          name: u.name,
          color: palette[index % palette.length],
          avatar: u.avatarUrl,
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

class _UserAvatarChip extends StatelessWidget {
  final _RevenueUser user;
  final bool isFocused;
  final VoidCallback onTap;

  const _UserAvatarChip({
    required this.user,
    required this.isFocused,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String? specialistAvatar = user.avatar;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Opacity(
        opacity: isFocused ? 1.0 : 0.6,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: user.color, width: 1.5),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: colors.surface,
                backgroundImage: specialistAvatar.isBlank
                    ? kPersonPlaceholder.image
                    : CachedNetworkImageProvider(specialistAvatar!),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              user.name,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isFocused
                    ? colors.onSurface
                    : colors.onSurface.withOpacity(0.6),
                fontWeight: isFocused ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
