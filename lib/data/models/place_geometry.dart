import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:geocoding/geocoding.dart';

part 'freezed/place_geometry.freezed.dart';

part 'place_geometry.g.dart';

@unfreezed
class PlaceGeometry with _$PlaceGeometry {

  factory PlaceGeometry({
    required String geohash,
    required double latitude,
    required double longitude,
    String? address,
  }) = _PlaceGeometry;
  const PlaceGeometry._();

  factory PlaceGeometry.fromJson(Map<String, Object?> json) =>
      _$PlaceGeometryFromJson(json);

  Future<String?> getReadableAddress() async {
    if (address != "") {
      return address;
    }

    List<Placemark> placemarks = await placemarkFromCoordinates(
      latitude,
      longitude,
      localeIdentifier: 'en',
    );
    address =
        "${(placemarks)[0].subLocality!}, ${(placemarks)[0].thoroughfare!}, ${(placemarks)[0].subThoroughfare!}";

    return address;
  }
}
