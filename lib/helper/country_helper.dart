import 'package:country_picker/country_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class CountryHelper {
  CountryHelper._();

  static String? countryCode;

  static Future<String?> getCountryCode() async {
    try {
      if (countryCode != null) {
        return countryCode;
      }

      final Response response = await Dio().get('https://ipapi.co/country/');

      if (response.statusCode == 200) {
        countryCode = response.data.toString();
        return countryCode;
      } else {
        return null;
      }
    } catch (_) {}
    return null;
  }

  static Country getInitialPhoneCountry({String fallbackCountryCode = 'EG'}) {
    try {
      if (countryCode != null && countryCode!.isNotEmpty) {
        return Country.parse(countryCode!);
      }
      if (GetIt.I.isRegistered<AppServices>()) {
        final AppServices appServices = GetIt.I<AppServices>();

        final User? currentUser = appServices.user;

        if (currentUser != null &&
            currentUser.dialCode != null &&
            currentUser.dialCode!.isNotEmpty) {
          final Country? parsedCountry =
              CountryParser.tryParsePhoneCode(currentUser.dialCode!);
          if (parsedCountry != null) {
            return parsedCountry;
          }
        }
      }
    } catch (_) {}

    return Country.parse(fallbackCountryCode);
  }
}
