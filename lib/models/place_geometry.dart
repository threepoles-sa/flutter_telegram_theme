import 'dart:convert';
import 'package:geocoding/geocoding.dart';

class PlaceGeometry {
  final String geohash;
  String? address = "";
  final double latitude;
  final double longitude;

  PlaceGeometry({
    required this.geohash,
    required this.latitude,
    required this.longitude,
    this.address = "",
  });

  PlaceGeometry copyWith({
    String? address,
    String? geohash,
    double? latitude,
    double? longitude,
  }) {
    return PlaceGeometry(
      address: address ?? this.address,
      geohash: geohash ?? this.geohash,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  Future<String?> getReadableAddress() async {
    if (address != "") {
      return address;
    }

    List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude, longitude,
        localeIdentifier: 'en');
    address = (placemarks)[0].subLocality! +
        ", " +
        (placemarks)[0].thoroughfare! +
        ", " +
        (placemarks)[0].subThoroughfare!;

    return address;
  }

  String toJson() => json.encode(toMap());

  factory PlaceGeometry.fromJson(String source) => json.decode(source);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaceGeometry &&
          runtimeType == other.runtimeType &&
          geohash == other.geohash &&
          address == other.address &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode =>
      geohash.hashCode ^
      address.hashCode ^
      latitude.hashCode ^
      longitude.hashCode;

  Map<String, dynamic> toMap() {
    return {
      'geohash': this.geohash,
      'address': this.address,
      'latitude': this.latitude,
      'longitude': this.longitude,
    };
  }

  factory PlaceGeometry.fromMap(Map<String, dynamic> map) {
    return PlaceGeometry(
      geohash: map['geohash'] as String,
      address: map['address'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
    );
  }
}
