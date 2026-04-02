import 'dart:convert';

import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart'
    as places_sdk;
import 'package:http/http.dart' as http;
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/models/place_result.dart';

final class PlacesService {
  PlacesService._();

  static final PlacesService instance = PlacesService._();

  late final places_sdk.FlutterGooglePlacesSdk _placesSdk = _initializeSdk();

  static places_sdk.FlutterGooglePlacesSdk _initializeSdk() {
    final String apiKey = Env.googleMapsApiKey;
    return places_sdk.FlutterGooglePlacesSdk(apiKey);
  }

  Future<List<places_sdk.AutocompletePrediction>> searchPlaces(
    String query,
  ) async {
    final String normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return <places_sdk.AutocompletePrediction>[];
    }

    try {
      final places_sdk.FindAutocompletePredictionsResponse response =
          await _placesSdk.findAutocompletePredictions(
            normalizedQuery,
            newSessionToken: true,
          );
      return response.predictions;
    } catch (e, _) {
      rethrow;
    }
  }

  Future<PlaceResult> getPlaceDetails(
    String placeId, {
    bool includeOpeningHours = true,
  }) async {
    try {
      final List<places_sdk.PlaceField> fields = <places_sdk.PlaceField>[
        places_sdk.PlaceField.Id,
        places_sdk.PlaceField.Name,
        places_sdk.PlaceField.Address,
        places_sdk.PlaceField.Location,
      ];

      if (includeOpeningHours) {
        fields.add(places_sdk.PlaceField.OpeningHours);
      }

      final places_sdk.FetchPlaceResponse response = await _placesSdk
          .fetchPlace(placeId, fields: fields);

      final places_sdk.Place? place = response.place;
      final places_sdk.LatLng? latLng = place?.latLng;

      if (place == null || latLng == null || place.id == null) {
        throw StateError(
          'Failed to fetch place details: place=$place, latLng=$latLng, id=${place?.id}',
        );
      }

      final PlaceResult result = PlaceResult(
        placeId: place.id!,
        name: place.name?.trim().isNotEmpty == true
            ? place.name!.trim()
            : place.address?.trim().isNotEmpty == true
            ? place.address!.trim()
            : place.id!,
        address: place.address?.trim() ?? '',
        latitude: latLng.lat,
        longitude: latLng.lng,
        openingHours: place.openingHours,
      );
      return result;
    } catch (e, _) {
      rethrow;
    }
  }

  Future<String?> getPlaceIdFromLatLng(double lat, double lng) async {
    try {
      final Uri url = Uri.https(
        'maps.googleapis.com',
        '/maps/api/geocode/json',
        <String, String>{'latlng': '$lat,$lng', 'key': Env.googleMapsApiKey},
      );


      final http.Response response = await http.get(url);
      if (response.statusCode != 200) {
        return null;
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final String status = data['status'] as String? ?? 'UNKNOWN';
      if (status != 'OK') {
        return null;
      }

      final List<dynamic> results =
          data['results'] as List<dynamic>? ?? <dynamic>[];
      if (results.isEmpty) {
        return null;
      }

      final Map<String, dynamic> firstResult =
          results.first as Map<String, dynamic>;
      final String? placeId = firstResult['place_id'] as String?;

      return placeId;
    } catch (e, _) {
      return null;
    }
  }
}
