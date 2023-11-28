import 'dart:async';

import 'package:geocoding/geocoding.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';

class AppFunctions {
  AppFunctions._();

  static Future<String> getCityName({
    required double long,
    required double lat,
  }) async {
    List<Placemark> placemarks =
        await placemarkFromCoordinates(lat, long, localeIdentifier: 'en');
    return placemarks[0].locality!;
  }

  static String onIntlPhoneFieldCountryChanged({
    required Country country,
    required String phoneNumber,
  }) =>
      country.dialCode +
      phoneNumber.substring(
        phoneNumber.length - (phoneNumber.length - country.dialCode.length),
      );

  static FutureOr<String?> intlPhoneFieldValidator(
    PhoneNumber? value, {
    required String phoneNumberErrorMessage,
  }) {
    if (value == null || value.number.isEmpty || value.number.length < 9) {
      return phoneNumberErrorMessage;
    }
    return null;
  }
}
