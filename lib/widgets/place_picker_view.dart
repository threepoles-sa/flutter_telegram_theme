import 'package:auto_route/annotations.dart';
import 'package:dart_geohash/dart_geohash.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_google_maps_webservices/src/places.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/global.dart';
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
    final TextTheme textTheme = context.textTheme;
    final String currentLanguageCode = context.languageCode;
    final bool isCurrentLocaleAr = currentLanguageCode == 'ar';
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
    PickResult? pickedResult;

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.pick_the_place.tr()),
      ),
      body: SafeArea(
        child: PlacePicker(
          apiKey: Env.googleMapsApiKeyAndroid,
          initialPosition:
              initialPosition ?? const LatLng(24.713843, 46.762483),
          // enableMyLocationButton: false,
          enableMapTypeButton: false,
          useCurrentLocation: initialPosition == null ? true : false,
          initialMapType: MapType.terrain,
          autocompleteLanguage: currentLanguageCode,
          hidePlaceDetailsWhenDraggingPin: false,
          usePlaceDetailSearch: true,
          forceSearchOnZoomChanged: true,
          resizeToAvoidBottomInset: false,
          hideBackButton: true,
          hintText: LocaleKeys.please_enter_your_salon_name.tr(),
          autocompletePadding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          autocompleteContentPadding:
              const EdgeInsetsDirectional.only(start: 6),
          autocompleteElevation: 0,
          autocompleteBorderRadius: kDefaultRadius,
          autocompleteOnTrailingWhitespace: true,

          autocompletePrefixIcon: null,

          selectedPlaceWidgetBuilder: (
            BuildContext context,
            PickResult? pickResult,
            SearchingState state,
            bool isSearchBarFocused,
          ) {
            pickedResult = pickResult;

            // Extract opening hours from place details if is it exists
            if (pickResult != null) {
              final List<OpeningHoursPeriod>? periods =
                  pickResult.openingHours?.periods;

              // loop for each weekday
              for (int i = 0; i < 7; i++) {
                List<OpeningHoursPeriod> openDay = periods
                        ?.where((OpeningHoursPeriod day) => day.open?.day == i)
                        .toList() ??
                    <OpeningHoursPeriod>[];
                List<Period> openPeriods = <Period>[];

                for (OpeningHoursPeriod element in openDay) {
                  if (element.close != null) {
                    logger.i('element.open!.time: ${element.open?.time}');
                    logger.i('element.close!.time: ${element.close?.time}');
                    logger.i(
                      '-is equals-${element.open?.time}' == element.close?.time,
                    );
                    openPeriods.add(
                      Period(
                        from: DateTimeUtils.parseGoogleMapsPeriod(
                          element.open?.time ?? '0600',
                        ),
                        to: DateTimeUtils.parseGoogleMapsPeriod(
                          element.close?.time ?? '0600',
                        ),
                      ),
                    );
                  }
                }

                // if the day is open 24 hours
                if ((pickResult.openingHours?.weekdayText[i == 0 ? 6 : i - 1]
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
            }

            // Extract geo hash from lat & lng
            GeoHasher geoHasher = GeoHasher();
            final String geohash = geoHasher.encode(
              pickResult?.geometry?.location.lng ?? 0,
              pickResult?.geometry?.location.lat ?? 0,
            );
            return Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: MediaQuery.of(context).size.width,
                height: 170,
                padding: const EdgeInsets.all(6),
                color: kWhiteColor,
                alignment: Alignment.bottomCenter,
                child: pickResult == null
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          FutureBuilder<List<Placemark>>(
                            future: PlaceGeometry(
                              geohash: geohash,
                              latitude: pickResult.geometry?.location.lat ?? 0,
                              longitude: pickResult.geometry?.location.lng ?? 0,
                              address: pickResult.formattedAddress,
                            ).getPlacemark(currentLanguageCode),
                            builder: (
                              BuildContext context,
                              AsyncSnapshot<List<Placemark>> snapshot,
                            ) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Padding(
                                  padding: EdgeInsets.only(top: 20.0),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              final Placemark? placemark = snapshot.data?.first;
                              logger.i(
                                'Placemark: ${pickResult.geometry?.location.lat}, ${pickResult.geometry?.location.lng}',
                              );

                              return ListTile(
                                title: Text(
                                  pickedResult?.name ??
                                      placemark?.locality ??
                                      '',
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  placemark?.street ?? '',
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kDarkWhiteColor500,
                                  ),
                                ),
                              );
                            },
                          ),

                          // Submit button
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ElevatedButton(
                              onPressed: () async {
                                await setLocaleIdentifier('en_US');
                                final Placemark placemarkEn =
                                    await placemarkFromCoordinates(
                                  pickResult.geometry?.location.lat ?? 0,
                                  pickResult.geometry?.location.lng ?? 0,
                                ).then((List<Placemark> value) => value.first);

                                await setLocaleIdentifier('ar_SA');
                                final Placemark placemarkAr =
                                    await placemarkFromCoordinates(
                                  pickResult.geometry?.location.lat ?? 0,
                                  pickResult.geometry?.location.lng ?? 0,
                                ).then((List<Placemark> value) => value.first);

                                onPlacePicked?.call(<String, dynamic>{
                                  'opening_hours': pickedWeekDays,
                                  'placemark': isCurrentLocaleAr
                                      ? placemarkAr
                                      : placemarkEn,
                                  'placeGeometry': PlaceGeometry(
                                    geohash: geohash,
                                    latitude:
                                        pickResult.geometry?.location.lat ?? 0,
                                    longitude:
                                        pickResult.geometry?.location.lng ?? 0,
                                    cityCode: placemarkEn.locality,
                                    countryCode: placemarkEn.isoCountryCode,
                                    addressAr: placemarkAr.street,

                                    // Address in current device locale
                                    address: pickResult.formattedAddress,
                                  ),
                                });

                                if (context.mounted) {
                                  await context.appRouter.maybePop();
                                }
                              },
                              child: SizedBox(
                                width: double.infinity,
                                height: 45,
                                child: Center(
                                  child: Text(
                                    LocaleKeys.location_confirmation.tr(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
