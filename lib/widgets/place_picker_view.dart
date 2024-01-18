import 'package:auto_route/annotations.dart';
import 'package:dart_geohash/dart_geohash.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

@RoutePage()
class PlacePickerView extends StatelessWidget {
  final LatLng? initialPosition;

  const PlacePickerView({
    super.key,
    this.initialPosition,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final String currentLanguageCode = context.languageCode;
    final bool isCurrentLocaleAr = currentLanguageCode == 'ar';

    return PlacePicker(
      apiKey: Env.googleMapsApiKeyAndroid,
      initialPosition: initialPosition ?? const LatLng(24.713843, 46.762483),
      enableMyLocationButton: false,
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
      autocompleteContentPadding: const EdgeInsetsDirectional.only(start: 6),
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

                          return ListTile(
                            title: Text(
                              placemark?.locality ?? '',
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
                            final Placemark placemarkAr =
                                await placemarkFromCoordinates(
                              pickResult.geometry?.location.lat ?? 0,
                              pickResult.geometry?.location.lng ?? 0,
                              localeIdentifier: 'ar',
                            ).then((List<Placemark> value) => value.first);

                            final Placemark placemarkEn =
                                await placemarkFromCoordinates(
                              pickResult.geometry?.location.lat ?? 0,
                              pickResult.geometry?.location.lng ?? 0,
                              localeIdentifier: 'en',
                            ).then((List<Placemark> value) => value.first);

                            await context.appRouter.pop(<String, dynamic>{
                              'placemark':
                                  isCurrentLocaleAr ? placemarkAr : placemarkEn,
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
      // onPlacePicked: (PickResult pickResult) async {
      //   // Print all pickResult data
      //   logger.i(pickResult.id);
      //   logger.i(pickResult.name);
      //   logger.i(pickResult.formattedAddress);
      //   logger.i(pickResult.geometry);
      //   logger.i(pickResult.adrAddress);
      //   logger.i('Opening hours: ${pickResult.openingHours?.periods}');
      //   logger.i(pickResult.icon);
      //   logger.i(pickResult.internationalPhoneNumber);
      //   logger.i(pickResult.photos);
      //   logger.i(pickResult.placeId);
      //   logger.i(pickResult.rating);
      //   logger.i(pickResult.reference);
      //   logger.i(pickResult.types);
      //   logger.i(pickResult.url);
      //   logger.i(pickResult.utcOffset);
      //   logger.i(pickResult.vicinity);
      //   logger.i(pickResult.website);
      //
      //   // context.appRouter.pop(
      //   //   PlaceGeometry(
      //   //     latitude: pickResult.geometry?.location.lat ?? 0,
      //   //     longitude: pickResult.geometry?.location.lng ?? 0,
      //   //     address: pickResult.formattedAddress,
      //   //   ),
      //   // );
      // },
    );
  }
}
