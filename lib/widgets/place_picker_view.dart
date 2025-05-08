import 'dart:developer';

import 'package:auto_route/annotations.dart';
import 'package:dart_geohash/dart_geohash.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_apis/places_new.dart' as new_places;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/week_day.dart';

@RoutePage()
class PlacePickerView extends StatelessWidget {
  final LatLng? initialPosition;
  final bool isPickOpeningHours;
  final void Function(Map<String, dynamic> result)? onPlacePicked;

  const PlacePickerView({
    super.key,
    this.initialPosition,
    this.isPickOpeningHours = false,
    this.onPlacePicked,
  });

  @override
  Widget build(BuildContext context) {
    final String currentLanguageCode = context.languageCode;
    List<WeekDay> pickedWeekDays = <WeekDay>[
      const WeekDay(
        index: 0,
        name: LocaleKeys.sunday,
        periods: <Period>[],
      ),
      const WeekDay(
        index: 1,
        name: LocaleKeys.monday,
        periods: <Period>[],
      ),
      const WeekDay(
        index: 2,
        name: LocaleKeys.thursday,
        periods: <Period>[],
      ),
      const WeekDay(
        index: 3,
        name: LocaleKeys.wednesday,
        periods: <Period>[],
      ),
      const WeekDay(
        index: 4,
        name: LocaleKeys.tuesday,
        periods: <Period>[],
      ),
      const WeekDay(
        index: 5,
        name: LocaleKeys.friday,
        periods: <Period>[],
      ),
      const WeekDay(
        index: 6,
        name: LocaleKeys.saturday,
        periods: <Period>[],
      ),
    ];

    String mapsBaseUrl = kIsWeb
        ? 'https://cors-anywhere.herokuapp.com/https://maps.googleapis.com/maps/api/'
        : 'https://maps.googleapis.com/maps/api/';
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.pick_the_place.tr()),
      ),
      body: SafeArea(
        child: PlacePicker(
          mapsBaseUrl: mapsBaseUrl,
          apiKey: Env.googleMapsApiKey,
          enableNearbyPlaces: false,
          initialLocation:
              initialPosition ?? const LatLng(24.713843, 46.762483),
          minMaxZoomPreference: const MinMaxZoomPreference(1, 19),
          zoomGesturesEnabled: true,
          usePinPointingSearch: true,
          localizationConfig: LocalizationConfig(
            languageCode: currentLanguageCode,
            findingPlace: LocaleKeys.finding_place.tr(),
            noResultsFound: LocaleKeys.no_results_found.tr(),
            unnamedLocation: LocaleKeys.unnamed_location.tr(),
            nearBy: LocaleKeys.near_by.tr(),
            selectActionLocation: LocaleKeys.select_action_location.tr(),
          ),
          myLocationButtonEnabled: true,
          myLocationFABConfig: const MyLocationFABConfig(
            bottom: 72,
            right: 10,
            mini: true,
          ),
          zoomControlsEnabled: false,
          searchInputConfig: const SearchInputConfig(
            padding: EdgeInsets.all(24),
          ),
          onPlacePicked: (LocationResult pickedData) async {
            if (context.mounted) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (BuildContext context) => AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(LocaleKeys.loading.tr()),
                    ],
                  ),
                ),
              );
            }

            try {
              final new_places.GoogleHTTPResponse<new_places.Place?> details =
                  await new_places.PlacesAPINew(
                apiKey: kIsWeb
                    ? Env.googleMapsPlacesKeyWeb
                    : Env.googleMapsPlacesKeyAndroid,
              ).getDetails(
                id: pickedData.placeId ?? '',
                allFields: true,
              );

              log('**//** Place details: ${details.body?.name}');
              log('**//** Opening hours: ${details.body?.currentOpeningHours}');

              extractOpeningHours(details.body, pickedWeekDays);

              GeoHasher geoHasher = GeoHasher();
              final String geohash = geoHasher.encode(
                details.body?.location?.longitude ?? 0,
                details.body?.location?.latitude ?? 0,
              );

              onPlacePicked?.call(<String, dynamic>{
                'opening_hours': pickedWeekDays,
                'placemark': Placemark(
                  name: details.body?.displayName?.text,
                  locality: details.body?.displayName?.text,
                  street: details.body?.formattedAddress,
                ),
                'placeGeometry': PlaceGeometry(
                  geohash: geohash,
                  latitude: details.body?.location?.latitude ?? 0,
                  longitude: details.body?.location?.longitude ?? 0,
                  cityCode: getAddressComponentShortText(
                    details.body?.addressComponents,
                    'locality',
                  ),
                  countryCode: getAddressComponentShortText(
                    details.body?.addressComponents,
                    'country',
                  ),
                  address: details.body?.formattedAddress,
                  addressAr: details.body?.formattedAddress,
                ),
              });
            } finally {
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            }

            if (context.mounted) {
              await context.appRouter.maybePop();
            }
          },
        ),
      ),
    );
  }

  String getAddressComponentShortText(
    List<new_places.AddressComponent>? components,
    String type,
  ) {
    if (components == null) {
      return '';
    }
    try {
      return components
              .firstWhere(
                (new_places.AddressComponent c) =>
                    c.types != null && c.types!.contains(type),
              )
              .shortText ??
          '';
    } catch (e) {
      return '';
    }
  }

  void extractOpeningHours(
    new_places.Place? placeDetails,
    List<WeekDay> pickedWeekDays,
  ) {
    if (placeDetails == null) {
      return;
    }

    final new_places.OpeningHours? openingHours =
        placeDetails.currentOpeningHours;

    for (int i = 0; i < pickedWeekDays.length; i++) {
      pickedWeekDays[i] = pickedWeekDays[i].copyWith(
        periods: <Period>[],
        isOpen: false,
      );
    }

    if (openingHours?.periods != null && openingHours!.periods!.isNotEmpty) {
      for (final new_places.Period period in openingHours.periods!) {
        final new_places.Point? openDetail = period.open;
        final new_places.Point? closeDetail = period.close;

        if (openDetail == null ||
            closeDetail == null ||
            openDetail.day == null ||
            closeDetail.day == null ||
            openDetail.hour == null ||
            openDetail.minute == null ||
            closeDetail.hour == null ||
            closeDetail.minute == null) {
          continue;
        }

        int openDay = openDetail.day!;
        int closeDay = closeDetail.day!;

        DateTime openTime = parseTime(openDetail.hour!, openDetail.minute!);
        DateTime closeTime = parseTime(closeDetail.hour!, closeDetail.minute!);

        if (openDay == closeDay) {
          if (closeTime.isAfter(openTime)) {
            addPeriodToDay(pickedWeekDays, openDay, openTime, closeTime);
          }
        } else {
          if (openTime.hour < 23 || openTime.minute < 59) {
            addPeriodToDay(
              pickedWeekDays,
              openDay,
              openTime,
              parseTime(23, 59),
            );
          }

          if (closeTime.hour > 0 || closeTime.minute > 0) {
            addPeriodToDay(
              pickedWeekDays,
              closeDay,
              parseTime(0, 0),
              closeTime,
            );
          }
        }
      }

      for (int i = 0; i < pickedWeekDays.length; i++) {
        if (pickedWeekDays[i].periods.length > 1) {
          List<Period> sortedPeriods =
              List<Period>.from(pickedWeekDays[i].periods)
                ..sort((Period a, Period b) => a.from.compareTo(b.from));

          List<Period> nonOverlappingPeriods = <Period>[];

          for (Period period in sortedPeriods) {
            if (period.from.isAfter(period.to)) {
              continue;
            }

            if (nonOverlappingPeriods.isEmpty ||
                period.from.isAfter(nonOverlappingPeriods.last.to)) {
              nonOverlappingPeriods.add(period);
            } else if (period.to.isAfter(nonOverlappingPeriods.last.to)) {
              Period lastPeriod = nonOverlappingPeriods.last;
              nonOverlappingPeriods.removeLast();
              nonOverlappingPeriods.add(
                Period(
                  from: lastPeriod.from,
                  to: period.to,
                ),
              );
            }
          }

          pickedWeekDays[i] = pickedWeekDays[i].copyWith(
            periods: nonOverlappingPeriods,
            isOpen: nonOverlappingPeriods.isNotEmpty,
          );
        }
      }
    }
    if (openingHours?.weekdayDescriptions != null) {
      for (int i = 0;
          i < openingHours!.weekdayDescriptions!.length && i < 7;
          i++) {
        String dayText = openingHours.weekdayDescriptions![i].toLowerCase();

        if (dayText.contains('open 24 hours')) {
          pickedWeekDays[i] = pickedWeekDays[i].copyWith(
            isOpen: true,
            periods: <Period>[
              Period(
                from: parseTime(6, 0),
                to: parseTime(23, 0),
              ),
            ],
          );
        } else if (dayText.contains('closed')) {
          pickedWeekDays[i] = pickedWeekDays[i].copyWith(
            isOpen: false,
            periods: <Period>[],
          );
        }
      }
    }
  }

  void addPeriodToDay(
    List<WeekDay> weekDays,
    int dayIndex,
    DateTime fromTime,
    DateTime toTime,
  ) {
    if (fromTime.isBefore(toTime)) {
      final List<Period> existingPeriods =
          List<Period>.from(weekDays[dayIndex].periods);
      existingPeriods.add(
        Period(
          from: fromTime,
          to: toTime,
        ),
      );
      weekDays[dayIndex] = weekDays[dayIndex].copyWith(
        periods: existingPeriods,
        isOpen: true,
      );
    }
  }

  DateTime parseTime(int hours, int minutes) =>
      DateTime(2000, 1, 1, hours, minutes);
}
