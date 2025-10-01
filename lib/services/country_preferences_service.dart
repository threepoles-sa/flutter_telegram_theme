import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CountryPreferencesService extends ChangeNotifier {
  static const String _key = 'favorite_countries';

  static final CountryPreferencesService instance =
      CountryPreferencesService._();
  CountryPreferencesService._();

  static const List<String> _defaults = <String>[
    'SA',
    'EG',
    'MA',
    'YE',
    'TN',
    'SD',
    'PH',
    'IN',
    'BD',
    'IQ',
    'SY',
    'LB',
    'JO',
    'TR',
  ];

  List<String> _countries = List<String>.from(_defaults);

  List<String> get favoriteCountries => List<String>.from(_countries);

  Future<void> initialize() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String>? saved = prefs.getStringList(_key);
      if (saved != null && saved.isNotEmpty) {
        _countries = saved;
      }
    } catch (_) {}
  }

  Future<void> moveToTop(String countryCode) async {
    _countries.remove(countryCode);
    _countries.insert(0, countryCode);
    notifyListeners();

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, _countries);
    } catch (_) {}
  }
}
