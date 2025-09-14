import 'package:collection/collection.dart';
import 'package:flutter_terminal_sdk/flutter_terminal_sdk.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';

extension PosProfileX on PosProfile {

  /// Returns the [Country] associated with the [countryCode] of the [PosProfile].
  Country? get nearPayCountry => countryCode == null
      ? null
      : Country.values.firstWhereOrNull(
          (Country country) => country.name == countryCode,
        );
}
