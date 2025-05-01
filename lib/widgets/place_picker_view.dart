import 'package:auto_route/annotations.dart';
import 'package:dart_geohash/dart_geohash.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_apis/places.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/helper/date_time_utils.dart';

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
          apiKey: Env.googleMapsApiKeyAndroid,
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
              final PlacesDetailsResponse details = await GoogleMapsPlaces(
                apiKey: Env.googleMapsApiKeyAndroid,
                baseUrl: mapsBaseUrl,
                apiHeaders: <String, String>{
                  'Content-Type': 'application/json',
                },
              ).getDetailsByPlaceId(
                pickedData.placeId ?? '',
                language: currentLanguageCode,
              );
              // Extract opening hours from place details if is it exists
              final List<PlaceOpeningHoursPeriod>? periods =
                  details.result?.openingHours?.periods ??
                      <PlaceOpeningHoursPeriod>[];

              // loop for each weekday
              for (int i = 0; i < 7; i++) {
                List<PlaceOpeningHoursPeriod> openDay = periods
                        ?.where(
                            (PlaceOpeningHoursPeriod day) => day.open.day == i)
                        .toList() ??
                    <PlaceOpeningHoursPeriod>[];
                List<Period> openPeriods = <Period>[];

                for (PlaceOpeningHoursPeriod element in openDay) {
                  if (element.close != null) {
                    logger.i('element.open!.time: ${element.open.time}');
                    logger.i('element.close!.time: ${element.close?.time}');
                    logger.i(
                      '-is equals-${element.open.time}' == element.close?.time,
                    );
                    openPeriods.add(
                      Period(
                        from: DateTimeUtils.parseGoogleMapsPeriod(
                          element.open.time,
                        ),
                        to: DateTimeUtils.parseGoogleMapsPeriod(
                          element.close?.time ?? '0600',
                        ),
                      ),
                    );
                  }
                }

                // if the day is open 24 hours
                if ((details.result?.openingHours
                            ?.weekdayText?[i == 0 ? 6 : i - 1]
                            .contains('Open 24 hours') ??
                        false) &&
                    openPeriods.isEmpty) {
                  logger.i('x:$i');

                  openPeriods.add(
                    Period(
                      from: DateTime.parse('2023-01-01 06:00:00'),
                      to: DateTime.parse('2023-01-01 04:00:00'),
                    ),
                  );
                }

                // if openDay ==
                //     null mean is closed, because google api will skip the day
                pickedWeekDays[i] =
                    pickedWeekDays[i].copyWith(periods: openPeriods);
              }

              // Extract geo hash from lat & lng
              GeoHasher geoHasher = GeoHasher();
              final String geohash = geoHasher.encode(
                details.result?.geometry?.location.lng ?? 0,
                details.result?.geometry?.location.lat ?? 0,
              );
              onPlacePicked?.call(<String, dynamic>{
                'opening_hours': pickedWeekDays,
                'placemark': Placemark(
                  name: details.result?.name,
                  locality: details.result?.name,
                  street: details.result?.addressComponents?.first.longName,
                ),
                'placeGeometry': PlaceGeometry(
                  geohash: geohash,
                  latitude: details.result?.geometry?.location.lat ?? 0,
                  longitude: details.result?.geometry?.location.lng ?? 0,
                  cityCode: details.result?.addressComponents?.first.shortName,
                  countryCode:
                      details.result?.addressComponents?.last.shortName,
                  address: details.result?.formattedAddress,
                  addressAr: details.result?.formattedAddress,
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
