class WebGeocodingResult {
  const WebGeocodingResult({
    required this.name,
    required this.address,
    this.placeId,
  });

  final String name;
  final String address;
  final String? placeId;
}

Future<WebGeocodingResult?> reverseGeocodeWeb(double lat, double lng) async =>
    null;
