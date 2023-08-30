import 'package:geocoding/geocoding.dart';

class AppFunctions {
  AppFunctions._();

  static Future<String> getCityName(
      {required double long, required double lat}) async {
    List<Placemark> placemarks =
        await placemarkFromCoordinates(lat, long, localeIdentifier: 'en');
    return placemarks[0].locality!;
  }
}
