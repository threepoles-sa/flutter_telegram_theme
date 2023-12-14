import 'package:dartz/dartz.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:salon_template/data/models/location_service.dart';
import 'package:salon_template/data/repositories/error_handler/faliures.dart';

class LocationRepository {
  final LocationService locationService;

  LocationRepository({required this.locationService});

  Future<Either<Failure, bool>> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, next time you could try
        // requesting permissions again (this is also where
        // Android's shouldShowRequestPermissionRationale
        // returned true. According to Android guidelines
        // your App should show an explanatory UI now.

        return const Left<Failure, bool>(
          LocationFailure(message: 'Location permissions are denied'),
        );
      }
    }
    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return const Left<Failure, bool>(
        LocationFailure(
          message:
              'Location permissions are permanently denied, we cannot request permissions.',
        ),
      );
    }

    return const Right<Failure, bool>(true);
  }

  Future<Either<Failure, bool>> getCurrentLocation() async {
    // Test if location services are enabled.
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // accessing the position and request users of the
      // App to enable the location services.
      return Future<Either<Failure, bool>>.error(
        'Location services are disabled.',
      );
    }

    Either<Failure, bool> permission = await requestPermission();
    if (permission.isLeft()) {
      return const Left<Failure, bool>(
        LocationFailure(message: 'there is a problem with the location'),
      );
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.

    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      final String cityName =
          await getCityName(long: position.longitude, lat: position.latitude);
      if (locationService.userLocation == null) {
        locationService.setUserLocation(position);
      }
      if (locationService.currentUserCity!.isEmpty) {
        locationService.setUserCity(cityName);
      }

      return const Right<Failure, bool>(true);
    } catch (err) {
      return const Left<Failure, bool>(
        LocationFailure(
          message: 'Something went wrong with getting location',
        ),
      );
    }
  }

  Future<bool> openLocationSettings() async {
    final bool response = await Geolocator.openLocationSettings();
    return response;
  }

  Future<String> getCityName({
    required double long,
    required double lat,
  }) async {
    List<Placemark> placemarks =
        await placemarkFromCoordinates(lat, long, localeIdentifier: 'en');
    return placemarks[0].locality!;
  }
}
