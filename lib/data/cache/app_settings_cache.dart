import 'dart:convert';

import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/user_preferences.dart';

class AppSettingsCache {
  final String _userId;

  final CacheBase _cacheBase;

  AppSettingsCache(
    this._cacheBase, {
    String? userId,
  }) : _userId = userId ?? '';

  AppSettingsCache copyWith({
    String? userId,
  }) =>
      AppSettingsCache(
        _cacheBase,
        userId: userId ?? _userId,
      );

  bool isUserSpecialist() => _cacheBase.getBool('is_user_specialist');

  Future<void> putUserType({required bool isUserSpecialist}) async =>
      _cacheBase.putBool('is_user_specialist', isUserSpecialist);

  AppSettings getAppSettings({String? userId}) => AppSettings.fromMap(
        _cacheBase.getMap('${userId ?? _userId}-app_settings'),
      );

  Future<void> putAppSettings(
    AppSettings appSettings, {
    String? userId,
  }) async =>
      _cacheBase.putMap(
        '${userId ?? _userId}-app_settings',
        appSettings.toMap(),
      );

  UserPreferences getUserPreferences({String? userId}) =>
      UserPreferences.fromMap(
        _cacheBase.getMap('${userId ?? _userId}-user_preferences'),
      );

  Future<void> putUserPreferences(
    UserPreferences userPreferences, {
    String? userId,
  }) async =>
      _cacheBase.putMap(
        '${userId ?? _userId}-user_preferences',
        userPreferences.toMap(),
      );

  Future<void> clearSwitchSettings() async =>
      _cacheBase.removeKey('switch_settings');

  Future<void> putTempCache(Map<String, dynamic> tempCache) async =>
      _cacheBase.putMap('temp_cache', tempCache);

  Map<String, dynamic> getTempCache() => _cacheBase.getMap('temp_cache');

  /// Saving list of reservation
  ///
  Future<void> putReservationList(List<Reservation> reservationList) async =>
      _cacheBase.putStringList('reservation_list', reservationList.map((Reservation item) => jsonEncode(item.toMap())).toList());

  /// Getting list of reservation
  ///
  List<Reservation> getReservationList() {
    final List<String> reservationList = _cacheBase.getStringList('reservation_list');
    if (reservationList.isBlank) {
      return <Reservation>[];
    }

    return reservationList.map((String item) => Reservation.fromMap(jsonDecode(item))).toList();
  }

  /// Saving list of purchases
  ///
  Future<void> putPurchasesList(List<Reservation> reservationList) async =>
      _cacheBase.putStringList('purchases_list', reservationList.map((Reservation item) => jsonEncode(item.toMap())).toList());

  /// Getting list of purchases
  ///
  List<Reservation> getPurchasesList() {
    final List<String> purchasesList = _cacheBase.getStringList('purchases_list');
    if (purchasesList.isBlank) {
      return <Reservation>[];
    }

    return purchasesList.map((String item) => Reservation.fromMap(jsonDecode(item))).toList();
  }
}
