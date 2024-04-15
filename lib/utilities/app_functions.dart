/// This file contains the implementation of various utility functions for the app.
library;

import 'dart:async';
import 'package:geocoding/geocoding.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:salon_template/global.dart';

/// A class containing various utility functions for the app.
class AppFunctions {
  AppFunctions._();

  /// Retrieves the city name based on the provided latitude and longitude.
  static Future<String> getCityName({
    required double long,
    required double lat,
  }) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(
      lat,
      long,
      // localeIdentifier: 'en',
    );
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

  /// Validates the phone number in the IntlPhoneField.
  /// explanation:
  /// 1. if the value is null or empty or the length is less than 9, then return the error message.
  /// 2. else return null.
  ///
  /// params:
  /// - [phoneNumber]: the phone number value.
  /// - [phoneNumberErrorMessage]: the error message to be displayed.
  ///

  static FutureOr<String?> intlPhoneFieldValidator(
    PhoneNumber? phoneNumber, {
    required String phoneNumberErrorMessage,
  }) {
    if (phoneNumber == null ||
        phoneNumber.number.isEmpty ||
        phoneNumber.number.length < 9) {
      return phoneNumberErrorMessage;
    }
    return null;
  }

  /// Get random integer
  static int extractNumbersFromString(String input) {
    RegExp regExp = RegExp(r'\d+'); // Match one or more digits
    Iterable<Match> matches = regExp.allMatches(input);

    String concatenatedNumbers = matches.map((match) => match.group(0)).join();
    return BigInt.tryParse(concatenatedNumbers)?.toInt() ?? 0;
  }
}
