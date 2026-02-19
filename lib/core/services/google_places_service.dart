
import 'package:dio/dio.dart';
import 'package:salon_template/constants/env.dart';

class GooglePlacesService {
  final Dio _dio = Dio();
  static const String _baseUrl = 'https://places.googleapis.com/v1';

  GooglePlacesService() {
    _dio.options.validateStatus = (status) => true;
  }

  Future<Map<String, dynamic>?> getPlaceDetails(String placeId) async {
    try {
      final response = await _dio.get(
        '$_baseUrl/places/$placeId',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': Env.googleMapsApiKey,
            'X-Goog-FieldMask': 'id,displayName,formattedAddress',
          },
        ),
      );
      if (response.statusCode == 200) {
        return response.data;
      } else {
        print('GooglePlacesService Error: ${response.data}');
      }
    } catch (e) {
      print('GooglePlacesService Exception: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>?> searchPlace(String query) async {
    try {
      final response = await _dio.post(
        '$_baseUrl/places:searchText',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': Env.googleMapsApiKey,
            'X-Goog-FieldMask': 'places.id,places.displayName,places.formattedAddress',
          },
        ),
        data: {'textQuery': query},
      );

      if (response.statusCode == 200 && response.data['places'] != null) {
        final List places = response.data['places'];
        if (places.isNotEmpty) return places.first;
      }
    } catch (e) {
      print('GooglePlacesService Search Exception: $e');
    }
    return null;
  }
}
