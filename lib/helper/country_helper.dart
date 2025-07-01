import 'package:country_picker/country_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/user.dart';

class CountryHelper {
  CountryHelper._();

  static Country getCurrentUserCountry({String fallbackCountryCode = 'EG'}) {
    try {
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
