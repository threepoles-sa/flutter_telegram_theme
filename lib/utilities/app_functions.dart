/// This file contains the implementation of various utility functions for the app.
library;
import 'dart:async';
import 'package:geocoding/geocoding.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';

/// A class containing various utility functions for the app.
class AppFunctions {
  AppFunctions._();

  /// Retrieves the city name based on the provided latitude and longitude.
  static Future<String> getCityName({
    required double long,
    required double lat,
  }) async {
    List<Placemark> placemarks =
        await placemarkFromCoordinates(lat, long, localeIdentifier: 'en');
    return placemarks[0].locality!;
  }

  /// Modifies the phone number based on the selected country in the IntlPhoneField.
  static String onIntlPhoneFieldCountryChanged({
    required Country country,
    required String phoneNumber,
  }) =>
      country.dialCode +
      phoneNumber.substring(
        phoneNumber.length - (phoneNumber.length - country.dialCode.length),
      );

  /// Validates the phone number entered in the IntlPhoneField.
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
