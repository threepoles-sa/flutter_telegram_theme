import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityHelper {
  static ConnectivityHelper? _instance;
  static final Connectivity _connectivity = Connectivity();

  ConnectivityHelper._();

  static ConnectivityHelper get instance {
    _instance ??= ConnectivityHelper._();
    return _instance!;
  }

  Stream<List<ConnectivityResult>> get connectivityStream =>
      _connectivity.onConnectivityChanged;

  Future<bool> isConnected() async {
    try {
      final List<ConnectivityResult> results =
          await _connectivity.checkConnectivity();
      return results.isNotEmpty && !results.contains(ConnectivityResult.none);
    } catch (e) {
      return false;
    }
  }
}
