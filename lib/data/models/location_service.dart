import 'package:geolocator/geolocator.dart';

class LocationService {
  Position? _userLocation;
  bool? _serviceEnabled;
  LocationPermission? _permission;
  String _currentUserCity = '';

  Position? get userLocation => _userLocation;
  bool? get serviceEnabled => _serviceEnabled;
  LocationPermission? get permission => _permission;
  String? get currentUserCity => _currentUserCity;

  void setUserCity(String city) {
    _currentUserCity = city;
  }

  void setUserLocation(Position? position) {
    _userLocation = position;
  }
}
