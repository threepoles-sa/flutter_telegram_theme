import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';

class GoogleCloudRepository {
  final ApiBaseHelper _apiBaseHelper;

  GoogleCloudRepository(this._apiBaseHelper);

  /// Returns a list of places ids from latitude and longitude.
  /// - [latLng] is the latitude and longitude of the user.
  Future<Either<ApiException, List<String>>> getPlaces(LatLng latLng) async {
    try {
      final List<String> places = <String>[];

      await _apiBaseHelper.requestCustom(
        method: RequestMethod.get,
        url: 'https://maps.googleapis.com/maps/api/geocode/json',
        queryParams: <String, dynamic>{
          'latlng': '${latLng.latitude},${latLng.longitude}',
          'key': Env.googleMapsApiKeyAndroid,
          'language': 'ar',
        },
      ).then((Response<Map<String, dynamic>> value) {
        final Map<String, dynamic> response = value.data ?? <String, dynamic>{};

        if (response['results'] != null) {
          for (final Map<String, dynamic> item in response['results']) {
            final List<String> types = List<String>.from(item['types']);

            // If types contains 'hair_care' value then add their place_id to the list.
            if (types.contains('hair_care')) {
              places.add(item['place_id']);
            }
          }
        }
      });

      return Right<ApiException, List<String>>(places);
    } on ApiException catch (error) {
      return Left<ApiException, List<String>>(error);
    } catch (error) {
      return Left<ApiException, List<String>>(
        UnknownException(
          message: error.toString(),
          url: 'https://maps.googleapis.com/maps/api/geocode/json',
        ),
      );
    }
  }

  // TODO: New method to get place details.
}
