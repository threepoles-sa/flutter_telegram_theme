import 'dart:convert';

import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/global.dart';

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
      _cacheBase.putStringList(
        AppStrings.reservationList(_userId),
        reservationList
            .map((Reservation item) => jsonEncode(item.toMap()))
            .toList(),
      );

  /// Getting list of reservation
  ///
  List<Reservation> getReservationList() {
    final List<String> reservationList =
        _cacheBase.getStringList(AppStrings.reservationList(_userId));

    if (reservationList.isBlank) {
      return <Reservation>[];
    }

    return reservationList
        .map((String item) => Reservation.fromMap(jsonDecode(item)))
        .toList();
  }

  /// Adding a new reservation to the list
  Future<bool> addReservation(Reservation reservation) async {
    try {
      final List<Reservation> reservationList = getReservationList();
      reservationList.add(reservation);
      await putReservationList(reservationList);
      return true;
    } catch (e) {
      logger.e('Error adding reservation: $e');
      return false;
    }
  }

  /// Saving list of purchases
  /// [purchasesList] is the list of purchases to be saved.
  Future<void> putPurchasesList(List<Purchase> purchasesList) async =>
      _cacheBase.putStringList(
        AppStrings.purchasesList(_userId),
        purchasesList
            .map((Purchase item) => jsonEncode(item.toMap()))
            .toList(),
      );

  /// Getting list of purchases
  ///
  List<Purchase> getPurchasesList() {
    final List<String> purchasesList =
        _cacheBase.getStringList(AppStrings.purchasesList(_userId));
    if (purchasesList.isBlank) {
      return <Purchase>[];
    }

    return purchasesList
        .map((String item) => Purchase.fromMap(jsonDecode(item)))
        .toList();
  }

  /// Adding a new purchase to the list
  /// [purchase] is the purchase to be added.
  Future<bool> addPurchase(Purchase purchase) async {
    try {
      final List<Purchase> purchasesList = getPurchasesList();
      purchasesList.add(purchase);
      await putPurchasesList(purchasesList);
      return true;
    } catch (e) {
      logger.e('Error adding purchase: $e');
      return false;
    }
  }
}
