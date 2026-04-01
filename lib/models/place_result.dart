import 'package:dart_geohash/dart_geohash.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart'
    as places_sdk;
import 'package:geocoding/geocoding.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/week_day.dart';

class PlaceResult extends Equatable {
  const PlaceResult({
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.openingHours,
  });

  final String placeId;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final places_sdk.OpeningHours? openingHours;

  List<String>? get weekdayTexts => openingHours?.weekdayText;

  bool isOpenNow([DateTime? now]) {
    final DateTime currentDateTime = now ?? DateTime.now();
    final int currentDayIndex = currentDateTime.weekday % 7;
    final int currentMinutes =
        (currentDateTime.hour * 60) + currentDateTime.minute;

    final List<WeekDay> weekDays = toWeekDays();
    if (weekDays.isEmpty) {
      return false;
    }

    WeekDay? currentDay;
    for (final WeekDay day in weekDays) {
      if (day.index == currentDayIndex) {
        currentDay = day;
        break;
      }
    }

    if (currentDay == null ||
        !currentDay.isOpen ||
        currentDay.periods.isEmpty) {
      return false;
    }

    for (final Period period in currentDay.periods) {
      final int startMinutes = _minutesOfDay(period.from);
      final int endMinutes = _minutesOfDay(period.to);
      if (currentMinutes >= startMinutes && currentMinutes <= endMinutes) {
        return true;
      }
    }

    return false;
  }

  Future<Placemark> resolvePlacemark() async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (placemarks.isNotEmpty) {
        return placemarks.first;
      }
    } catch (_) {}

    return Placemark(name: name, locality: name, street: address);
  }

  PlaceGeometry toPlaceGeometry({Placemark? placemark}) {
    final GeoHasher geoHasher = GeoHasher();
    final String city =
        placemark?.locality ??
        placemark?.subAdministrativeArea ??
        placemark?.administrativeArea ??
        name;
    final String resolvedAddress =
        (placemark?.street?.trim().isNotEmpty ?? false)
        ? placemark!.street!.trim()
        : address;

    return PlaceGeometry(
      geohash: geoHasher.encode(longitude, latitude),
      latitude: latitude,
      longitude: longitude,
      countryCode: placemark?.isoCountryCode,
      cityCode: city,
      address: resolvedAddress,
      addressAr: resolvedAddress,
    );
  }

  Future<Map<String, dynamic>> toLegacyMap() async {
    final Placemark placemark = await resolvePlacemark();
    return <String, dynamic>{
      'opening_hours': toWeekDays(),
      'placemark': placemark,
      'placeGeometry': toPlaceGeometry(placemark: placemark),
    };
  }

  List<WeekDay> toWeekDays() {
    final List<WeekDay> weekDays = _buildEmptyWeekDays();
    final places_sdk.OpeningHours? details = openingHours;

    final Map<int, WeekDay> workingDaysMap = <int, WeekDay>{
      for (final WeekDay weekDay in weekDays)
        weekDay.index: weekDay.copyWith(periods: <Period>[], isOpen: false),
    };

    if (details == null || details.periods.isEmpty) {
      return weekDays
          .map((WeekDay weekDay) => workingDaysMap[weekDay.index]!)
          .toList();
    }

    if (details.periods.length == 1) {
      final places_sdk.Period period = details.periods.first;
      final int startDay = _dayIndex(period.open.day);
      final int startHour = period.open.time.hours;
      final int startMinute = period.open.time.minutes;

      if (startHour == 0 && startMinute == 0) {
        bool is247 = false;

        if (period.close == null) {
          is247 = true;
        } else {
          final int endDay = _dayIndex(period.close!.day);
          final int endHour = period.close!.time.hours;
          final int endMinute = period.close!.time.minutes;
          if (endHour == 23 &&
              endMinute == 59 &&
              endDay == (startDay + 6) % 7) {
            is247 = true;
          }
        }

        if (is247) {
          for (final int dayIndex in workingDaysMap.keys) {
            workingDaysMap[dayIndex] = workingDaysMap[dayIndex]!.copyWith(
              periods: <Period>[Period(from: _time(0, 0), to: _time(23, 59))],
              isOpen: true,
            );
          }
          return weekDays
              .map((WeekDay weekDay) => workingDaysMap[weekDay.index]!)
              .toList();
        }
      }
    }

    for (final places_sdk.Period period in details.periods) {
      final int startDay = _dayIndex(period.open.day);
      final int startHour = period.open.time.hours;
      final int startMinute = period.open.time.minutes;

      if (period.close == null) {
        if (startHour == 0 && startMinute == 0) {
          final WeekDay? dayState = workingDaysMap[startDay];
          if (dayState != null) {
            final bool alreadyOpen24 = dayState.periods.any(
              (Period p) =>
                  p.from.hour == 0 &&
                  p.from.minute == 0 &&
                  p.to.hour == 23 &&
                  p.to.minute == 59,
            );

            if (!alreadyOpen24) {
              workingDaysMap[startDay] = dayState.copyWith(
                periods: <Period>[Period(from: _time(0, 0), to: _time(23, 59))],
                isOpen: true,
              );
            } else {
              workingDaysMap[startDay] = dayState.copyWith(isOpen: true);
            }
          }
        }
        continue;
      }

      final int endDay = _dayIndex(period.close!.day);
      final int endHour = period.close!.time.hours;
      final int endMinute = period.close!.time.minutes;

      int currentDay = startDay;
      DateTime currentPeriodStart = _time(startHour, startMinute);

      for (int loopGuard = 0; loopGuard < 8; loopGuard++) {
        final bool isLastDay = currentDay == endDay;
        DateTime currentPeriodEnd;

        if (isLastDay) {
          currentPeriodEnd = _time(endHour, endMinute);

          if (startDay == endDay &&
              startHour == 0 &&
              startMinute == 0 &&
              endHour == 0 &&
              endMinute == 0) {
            currentPeriodEnd = _time(23, 59);
          } else if (endHour == 0 && endMinute == 0) {
            if (!(startDay == endDay && startHour == 0 && startMinute == 0)) {
              break;
            }
          }
        } else {
          currentPeriodEnd = _time(23, 59);
        }

        final WeekDay? dayState = workingDaysMap[currentDay];
        if (dayState != null) {
          if (currentPeriodStart == currentPeriodEnd &&
              !(currentPeriodStart.hour == 0 &&
                  currentPeriodStart.minute == 0 &&
                  currentPeriodEnd.hour == 23 &&
                  currentPeriodEnd.minute == 59)) {
            // Skip zero-length period.
          } else {
            List<Period> newPeriods = List<Period>.from(dayState.periods);

            final bool isAdding24h =
                currentPeriodStart.hour == 0 &&
                currentPeriodStart.minute == 0 &&
                currentPeriodEnd.hour == 23 &&
                currentPeriodEnd.minute == 59;
            final bool dayAlready24h = newPeriods.any(
              (Period p) =>
                  p.from.hour == 0 &&
                  p.from.minute == 0 &&
                  p.to.hour == 23 &&
                  p.to.minute == 59,
            );

            if (isAdding24h) {
              if (!dayAlready24h) {
                newPeriods = <Period>[
                  Period(from: currentPeriodStart, to: currentPeriodEnd),
                ];
              }
            } else {
              final bool alreadyExists = newPeriods.any(
                (Period p) =>
                    p.from == currentPeriodStart && p.to == currentPeriodEnd,
              );
              if (!dayAlready24h && !alreadyExists) {
                newPeriods.add(
                  Period(from: currentPeriodStart, to: currentPeriodEnd),
                );
              }
            }

            workingDaysMap[currentDay] = dayState.copyWith(
              periods: newPeriods,
              isOpen: newPeriods.isNotEmpty || dayState.isOpen,
            );
          }
        }

        if (isLastDay) {
          break;
        }

        currentDay = (currentDay + 1) % 7;
        currentPeriodStart = _time(0, 0);
      }
    }

    for (int i = 0; i < weekDays.length; i++) {
      final WeekDay day = workingDaysMap[weekDays[i].index]!;
      List<Period> sortedPeriods = List<Period>.from(day.periods);

      if (sortedPeriods.isNotEmpty) {
        final Set<String> uniqueSignatures = <String>{};
        final List<Period> uniquePeriods = <Period>[];
        for (final Period period in sortedPeriods) {
          final String signature =
              '${period.from.hour}:${period.from.minute}-${period.to.hour}:${period.to.minute}';
          if (uniqueSignatures.add(signature)) {
            uniquePeriods.add(period);
          }
        }
        sortedPeriods = uniquePeriods;
      }

      sortedPeriods.sort((Period a, Period b) {
        final int fromCompare = _minutesOfDay(
          a.from,
        ).compareTo(_minutesOfDay(b.from));
        if (fromCompare != 0) {
          return fromCompare;
        }
        return _minutesOfDay(a.to).compareTo(_minutesOfDay(b.to));
      });

      weekDays[i] = day.copyWith(
        periods: sortedPeriods,
        isOpen: sortedPeriods.isNotEmpty,
      );
    }

    return weekDays;
  }

  static int _minutesOfDay(DateTime value) => (value.hour * 60) + value.minute;

  static DateTime _time(int hour, int minute) =>
      DateTime(1970, 1, 1, hour, minute);

  static int _dayIndex(places_sdk.DayOfWeek day) {
    switch (day) {
      case places_sdk.DayOfWeek.Sunday:
        return 0;
      case places_sdk.DayOfWeek.Monday:
        return 1;
      case places_sdk.DayOfWeek.Tuesday:
        return 2;
      case places_sdk.DayOfWeek.Wednesday:
        return 3;
      case places_sdk.DayOfWeek.Thursday:
        return 4;
      case places_sdk.DayOfWeek.Friday:
        return 5;
      case places_sdk.DayOfWeek.Saturday:
        return 6;
    }
  }

  static List<WeekDay> _buildEmptyWeekDays() => <WeekDay>[
    const WeekDay(
      index: 0,
      name: LocaleKeys.sunday,
      isOpen: false,
      periods: <Period>[],
    ),
    const WeekDay(
      index: 1,
      name: LocaleKeys.monday,
      isOpen: false,
      periods: <Period>[],
    ),
    const WeekDay(
      index: 2,
      name: LocaleKeys.tuesday,
      isOpen: false,
      periods: <Period>[],
    ),
    const WeekDay(
      index: 3,
      name: LocaleKeys.wednesday,
      isOpen: false,
      periods: <Period>[],
    ),
    const WeekDay(
      index: 4,
      name: LocaleKeys.thursday,
      isOpen: false,
      periods: <Period>[],
    ),
    const WeekDay(
      index: 5,
      name: LocaleKeys.friday,
      isOpen: false,
      periods: <Period>[],
    ),
    const WeekDay(
      index: 6,
      name: LocaleKeys.saturday,
      isOpen: false,
      periods: <Period>[],
    ),
  ];

  @override
  List<Object?> get props => <Object?>[
    placeId,
    name,
    address,
    latitude,
    longitude,
    openingHours,
  ];
}
