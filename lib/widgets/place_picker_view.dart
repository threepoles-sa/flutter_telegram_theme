import 'dart:developer';

import 'package:auto_route/annotations.dart';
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
import 'package:three_poles_core_app/global.dart';
import 'package:dart_geohash/dart_geohash.dart';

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
      // ignore: prefer_const_constructors
      WeekDay(
        index: 0,
        name: LocaleKeys.sunday,
        periods: <Period>[],
      ),
      // ignore: prefer_const_constructors
      WeekDay(
        index: 1,
        name: LocaleKeys.monday,
        periods: <Period>[],
      ),
      // ignore: prefer_const_constructors
      WeekDay(
        index: 2,
        name: LocaleKeys.thursday,
        periods: <Period>[],
      ),
      // ignore: prefer_const_constructors
      WeekDay(
        index: 3,
        name: LocaleKeys.wednesday,
        periods: <Period>[],
      ),
      // ignore: prefer_const_constructors
      WeekDay(
        index: 4,
        name: LocaleKeys.tuesday,
        periods: <Period>[],
      ),
      // ignore: prefer_const_constructors
      WeekDay(
        index: 5,
        name: LocaleKeys.friday,
        periods: <Period>[],
      ),
      // ignore: prefer_const_constructors
      WeekDay(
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
          minMaxZoomPreference: const MinMaxZoomPreference(1, 18),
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
            // Show loading dialog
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

              log('**//** 1 ${details.body?.currentOpeningHours}');
              log('**//** 2 ${details.body?.currentSecondaryOpeningHours}');
              log('**//** 3 ${details.body?.name}');
              log('**//** 4 ${details.body?.formattedAddress}');
              log('**//** 5 ${details.body?.displayName?.text}');
              // Extract opening hours from place details if is it exists
              final List<new_places.Period> periods =
                  details.body?.currentOpeningHours?.periods ??
                      <new_places.Period>[];

              for (new_places.Period period in periods) {
                final int day = period.open?.day ?? 0;
                final int openHour = period.open?.hour ?? 0;
                final int openMinute = period.open?.minute ?? 0;
                final int closeHour = period.close?.hour ?? 0;
                final int closeMinute = period.close?.minute ?? 0;

                pickedWeekDays[day].periods.add(
                      Period(
                        from: DateTime.utc(2025, 1, day, openHour, openMinute),
                        to: DateTime.utc(
                          2025,
                          1,
                          day,
                          closeHour,
                          closeMinute,
                        ),
                      ),
                    );
              }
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
                  cityCode: details.body?.addressComponents?.first.shortText,
                  countryCode: details.body?.addressComponents?.last.shortText,
                  address: details.body?.formattedAddress,
                  addressAr: details.body?.formattedAddress,
                ),
              });
            } finally {
              // Close loading dialog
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
}
