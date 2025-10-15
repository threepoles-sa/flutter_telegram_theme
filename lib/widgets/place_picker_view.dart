import 'package:auto_route/annotations.dart';
import 'package:collection/collection.dart';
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
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';

@RoutePage()
class PlacePickerView extends StatefulWidget {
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
  State<PlacePickerView> createState() => _PlacePickerViewState();
}

class _PlacePickerViewState extends State<PlacePickerView> {
  @override
  void initState() {
    super.initState();

    AppPermissionHelper.requestPermission(
      appPermission: AppPermission.location,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentLanguageCode = context.languageCode;
    List<WeekDay> pickedWeekDays = <WeekDay>[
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

    String mapsBaseUrl = kIsWeb
        ? 'https://cors-anywhere.herokuapp.com/https://maps.googleapis.com/maps/api/'
        : 'https://maps.googleapis.com/maps/api/';
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.pick_the_place.tr())),
      body: SafeArea(
        child: PlacePicker(
          mapsBaseUrl: mapsBaseUrl,
          apiKey: Env.googleMapsApiKey,
          enableNearbyPlaces: false,
          initialLocation:
              widget.initialPosition ?? const LatLng(24.713843, 46.762483),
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
          myLocationEnabled: true,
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
                  ).getDetails(id: pickedData.placeId ?? '', allFields: true);
              _extractOpeningHours(details.body, pickedWeekDays);

              GeoHasher geoHasher = GeoHasher();
              final String geohash = geoHasher.encode(
                details.body?.location?.longitude ?? 0,
                details.body?.location?.latitude ?? 0,
              );

              final String? countryCode = details.body?.addressComponents
                  ?.firstWhereOrNull(
                    (new_places.AddressComponent element) =>
                        element.types?.contains(new_places.PlaceType.country) ??
                        false,
                  )
                  ?.shortText;

              final String? city =
                  details.body?.addressComponents
                      ?.firstWhereOrNull(
                        (new_places.AddressComponent element) =>
                            element.types?.contains(
                              new_places.PlaceType.locality,
                            ) ==
                            true,
                      )
                      ?.shortText ??
                  details.body?.addressComponents
                      ?.firstWhereOrNull(
                        (new_places.AddressComponent element) =>
                            element.types?.contains(
                              new_places.PlaceType.administrativeAreaLevel1,
                            ) ==
                            true,
                      )
                      ?.shortText ??
                  details.body?.addressComponents
                      ?.firstWhereOrNull(
                        (new_places.AddressComponent element) =>
                            element.types?.contains(
                              new_places.PlaceType.administrativeAreaLevel2,
                            ) ==
                            true,
                      )
                      ?.shortText ??
                  details.body?.addressComponents
                      ?.firstWhereOrNull(
                        (new_places.AddressComponent element) =>
                            element.types?.contains(
                              new_places.PlaceType.postalTown,
                            ) ==
                            true,
                      )
                      ?.shortText ??
                  details.body?.displayName?.text ??
                  details.body?.formattedAddress;
              logger.i('Extracted city: $city');

              logger.i(
                'details.body?.addressComponents: ${details.body?.addressComponents}',
              );

              widget.onPlacePicked?.call(<String, dynamic>{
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
                  countryCode: countryCode,
                  cityCode: city,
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

  DateTime _time(int hour, int minute) =>
      DateTime.now().copyWith(hour: hour, minute: minute);

  void _extractOpeningHours(
    new_places.Place? placeDetails,
    List<WeekDay> pickedWeekDays,
  ) {
    Map<int, WeekDay> workingDaysMap = <int, WeekDay>{
      for (WeekDay wd in pickedWeekDays)
        wd.index: wd.copyWith(periods: <Period>[], isOpen: false),
    };

    final new_places.OpeningHours? openingHours =
        placeDetails?.currentOpeningHours;
    if (openingHours == null ||
        openingHours.periods == null ||
        openingHours.periods!.isEmpty) {
      for (int i = 0; i < pickedWeekDays.length; i++) {
        pickedWeekDays[i] = workingDaysMap[pickedWeekDays[i].index]!;
      }
      return;
    }

    // Check for common 24/7 patterns if there's only one period entry
    if (openingHours.periods!.length == 1) {
      final new_places.Period gPeriod = openingHours.periods!.first;
      if (gPeriod.open?.day != null &&
          gPeriod.open?.hour == 0 &&
          gPeriod.open?.minute == 0) {
        bool is247 = false;
        // Pattern 1: Open Day D 00:00, Close is null (always open from this point)
        if (gPeriod.close?.day == null &&
            gPeriod.close?.hour == null &&
            gPeriod.close?.minute == null) {
          is247 = true;
        }
        // Pattern 2: Open Day D 00:00, Close Day (D+6)%7 23:59
        else if (gPeriod.close?.day != null &&
            gPeriod.close?.hour == 23 &&
            gPeriod.close?.minute == 59 &&
            gPeriod.close!.day == (gPeriod.open!.day! + 6) % 7) {
          is247 = true;
        }

        if (is247) {
          for (int dayIndexKey in workingDaysMap.keys) {
            workingDaysMap[dayIndexKey] = workingDaysMap[dayIndexKey]!.copyWith(
              periods: <Period>[Period(from: _time(0, 0), to: _time(23, 59))],
              isOpen: true,
            );
          }
          for (int i = 0; i < pickedWeekDays.length; i++) {
            pickedWeekDays[i] = workingDaysMap[pickedWeekDays[i].index]!;
          }
          return; // Processed as 24/7
        }
      }
    }

    // Process potentially multiple periods or complex schedules
    for (final new_places.Period gPeriod in openingHours.periods!) {
      if (gPeriod.open?.day == null ||
          gPeriod.open?.hour == null ||
          gPeriod.open?.minute == null) {
        continue;
      }

      if (gPeriod.close?.day == null ||
          gPeriod.close?.hour == null ||
          gPeriod.close?.minute == null) {
        if (gPeriod.open!.hour == 0 && gPeriod.open!.minute == 0) {
          WeekDay? dayState = workingDaysMap[gPeriod.open!.day!];
          if (dayState != null) {
            if (!dayState.periods.any(
              (Period p) =>
                  p.from.hour == 0 &&
                  p.from.minute == 0 &&
                  p.to.hour == 23 &&
                  p.to.minute == 59,
            )) {
              List<Period> newPeriods = <Period>[
                Period(from: _time(0, 0), to: _time(23, 59)),
              ];
              workingDaysMap[gPeriod.open!.day!] = dayState.copyWith(
                periods: newPeriods,
                isOpen: true,
              );
            } else {
              workingDaysMap[gPeriod.open!.day!] = dayState.copyWith(
                isOpen: true,
              );
            }
          }
        }
        continue;
      }

      int startDay = gPeriod.open!.day!;
      int startHour = gPeriod.open!.hour!;
      int startMinute = gPeriod.open!.minute!;

      int endDay = gPeriod.close!.day!;
      int endHour = gPeriod.close!.hour!;
      int endMinute = gPeriod.close!.minute!;

      int currentDay = startDay;
      DateTime currentPeriodStart = _time(startHour, startMinute);

      for (int loopGuard = 0; loopGuard < 8; loopGuard++) {
        DateTime currentPeriodEnd;
        bool isLastDayOfGPeriodLoop = (currentDay == endDay);

        if (isLastDayOfGPeriodLoop) {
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

        WeekDay? dayState = workingDaysMap[currentDay];
        if (dayState != null) {
          if (currentPeriodStart == currentPeriodEnd &&
              !(currentPeriodStart.hour == 0 &&
                  currentPeriodStart.minute == 0 &&
                  currentPeriodEnd.hour == 23 &&
                  currentPeriodEnd.minute == 59)) {
          } else {
            List<Period> newPeriods = List.from(dayState.periods);
            bool isAddingFull24h =
                currentPeriodStart.hour == 0 &&
                currentPeriodStart.minute == 0 &&
                currentPeriodEnd.hour == 23 &&
                currentPeriodEnd.minute == 59;

            bool dayIsAlreadyMarked24h = newPeriods.any(
              (Period p) =>
                  p.from.hour == 0 &&
                  p.from.minute == 0 &&
                  p.to.hour == 23 &&
                  p.to.minute == 59,
            );

            if (isAddingFull24h) {
              if (!dayIsAlreadyMarked24h) {
                newPeriods = <Period>[
                  Period(from: currentPeriodStart, to: currentPeriodEnd),
                ];
              }
            } else {
              bool alreadyHasThisExactPeriod = newPeriods.any(
                (Period p) =>
                    p.from == currentPeriodStart && p.to == currentPeriodEnd,
              );
              if (!dayIsAlreadyMarked24h && !alreadyHasThisExactPeriod) {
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

        if (isLastDayOfGPeriodLoop) {
          break;
        }

        currentDay = (currentDay + 1) % 7;
        currentPeriodStart = _time(0, 0);
      }
    }

    for (int i = 0; i < pickedWeekDays.length; i++) {
      WeekDay dayToUpdate = workingDaysMap[pickedWeekDays[i].index]!;
      List<Period> sortedPeriods = List.from(dayToUpdate.periods);

      if (sortedPeriods.isNotEmpty) {
        final Set<String> uniquePeriodSignatures = <String>{};
        List<Period> uniquePeriods = <Period>[];
        for (Period p in sortedPeriods) {
          String signature =
              '${p.from.hour}:${p.from.minute}-${p.to.hour}:${p.to.minute}';
          if (uniquePeriodSignatures.add(signature)) {
            uniquePeriods.add(p);
          }
        }
        sortedPeriods = uniquePeriods;
      }

      sortedPeriods.sort((Period a, Period b) => a.from.compareTo(b.from));

      pickedWeekDays[i] = dayToUpdate.copyWith(
        periods: sortedPeriods,
        isOpen: sortedPeriods.isNotEmpty,
      );
    }
  }
}
