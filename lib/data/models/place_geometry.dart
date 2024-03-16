import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_google_maps_webservices/src/places.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:salon_template/data/models/period.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';

part 'freezed/place_geometry.freezed.dart';

part 'place_geometry.g.dart';

@unfreezed
class PlaceGeometry with _$PlaceGeometry {
  factory PlaceGeometry({
    required String geohash,
    required double latitude,
    required double longitude,

    /// The country code is a two letter value.
    /// Example: SA
    String? countryCode,

    /// The name of the city.
    /// Example: Riyadh
    String? cityCode,

    /// The address in the language of the user device locale.
    String? address,

    /// The address in Arabic. It is used to send place geometry to the server.
    String? addressAr,
  }) = _PlaceGeometry;

  bool get isCompleted =>
      geohash.isNotEmpty &&
      address != '' &&
      countryCode != null &&
      cityCode != null;

  const PlaceGeometry._();

  factory PlaceGeometry.fromJson(Map<String, Object?> json) =>
      _$PlaceGeometryFromJson(json);

  factory PlaceGeometry.fromString(String placeGeometry) {
    final List<String> placeGeometryList = placeGeometry.split(',');
    if (placeGeometryList.length != 6) {
      logger.e('PlaceGeometry.fromString: placeGeometryList.length != 6\n'
          'placeGeometry: $placeGeometry');
      return PlaceGeometry(
        geohash: '',
        latitude: 0.0,
        longitude: 0.0,
      );
    } else {
      return PlaceGeometry(
        latitude: double.tryParse(placeGeometryList[0]) ?? 0.0,
        longitude: double.tryParse(placeGeometryList[1]) ?? 0.0,
        geohash: placeGeometryList[2],
        countryCode: placeGeometryList[3],
        cityCode: placeGeometryList[4],
        address: placeGeometryList[5],
      );
    }
  }

  LatLng get getLatLng => LatLng(latitude, longitude);

  Future<String?> getReadableAddress(String languageCode) async {
    if (address != '') {
      return address;
    }

    List<Placemark> placemarks = await placemarkFromCoordinates(
      latitude,
      longitude,
      // localeIdentifier: languageCode,
    );
    address =
        '${(placemarks)[0].subLocality!}, ${(placemarks)[0].thoroughfare!}, ${(placemarks)[0].subThoroughfare!}';

    return address;
  }

  Future<List<Placemark>> getPlacemark(String languageCode) =>
      placemarkFromCoordinates(
        latitude,
        longitude,
        // localeIdentifier: languageCode,
      );

  Future<void> fillOpeningHoursFromMap({required PickResult pickResult}) async {
    List<OpeningHoursPeriod> periods = pickResult.openingHours!.periods;
    final List<WeekDay> setUpWeekDays = <WeekDay>[
      WeekDay(
        index: 0,
        name: LocaleKeys.sunday.tr(),
        periods: const <Period>[],
      ),
      WeekDay(
        index: 1,
        name: LocaleKeys.monday.tr(),
        periods: const <Period>[],
      ),
      WeekDay(
        index: 2,
        name: LocaleKeys.thursday.tr(),
        periods: const <Period>[],
      ),
      WeekDay(
        index: 3,
        name: LocaleKeys.wednesday.tr(),
        periods: const <Period>[],
      ),
      WeekDay(
        index: 4,
        name: LocaleKeys.tuesday.tr(),
        periods: const <Period>[],
      ),
      WeekDay(
        index: 5,
        name: LocaleKeys.friday.tr(),
        periods: const <Period>[],
      ),
      WeekDay(
        index: 6,
        name: LocaleKeys.saturday.tr(),
        periods: const <Period>[],
      ),
    ];

    logger.i('periods.length: ${periods.length}');
    logger
        .i('openingHours.weekdayText: ${pickResult.openingHours!.weekdayText}');
    logger.i(
      'openingHours.weekdayText: ${pickResult.openingHours!.weekdayText.length}',
    );
    for (String element in pickResult.openingHours!.weekdayText) {
      logger.i('Week day: $element');
    }

    // loop for each weekday
    for (int i = 0; i < 7; i++) {
      List<OpeningHoursPeriod> openDay = periods
          .where((OpeningHoursPeriod day) => day.open!.day == i)
          .toList();
      List<Period> openPeriods = <Period>[];

      for (OpeningHoursPeriod element in openDay) {
        if (element.close != null) {
          logger.i('element.open!.time: ${element.open!.time}');
          logger.i('element.close!.time: ${element.close!.time}');
          logger.i('-is equals-${element.open!.time}' == element.close!.time);

          openPeriods.add(
            Period(
              from: DateTime.parse(element.open!.time),
              to: DateTime.parse(element.close!.time),
            ),
          );
        }
      }

      if (pickResult.openingHours!.weekdayText[i == 0 ? 6 : i - 1]
              .contains('Open 24 hours') &&
          openPeriods.isEmpty) {
        logger.i('x:$i');

        openPeriods.add(
          Period(
            from: DateTime.parse('2023-01-01 06:00:00'),
            to: DateTime.parse('2023-01-01 04:00:00'),
          ),
        );
      }

      // if openDay == null mean is closed, because google api will skip the day
      setUpWeekDays[i] = setUpWeekDays[i].copyWith(periods: openPeriods);
    }
  }
}
