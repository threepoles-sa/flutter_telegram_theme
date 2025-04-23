// lib/env/env.dart
import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(obfuscate: true)
final class Env {
  Env._();

  @EnviedField(varName: 'SENTRY_URL')
  static String sentryUrl = _Env.sentryUrl;

  @EnviedField(varName: 'API_URL')
  static String apiUrl = _Env.apiUrl;

  @EnviedField(varName: 'ONE_SIGNAL_KEY')
  static String oneSignalKey = _Env.oneSignalKey;

  @EnviedField(varName: 'GOOGLE_MAPS_API_KEY_ANDROID')
  static String googleMapsApiKeyAndroid = _Env.googleMapsApiKeyAndroid;
  //
  // @EnviedField(varName: 'GEOCODING_KEY')
  // static String geocodingKey = _Env.geocodingKey;
  //
  // @EnviedField(varName: 'PLACE_DETAILS_KEY')
  // static String placeDetailsKey = _Env.placeDetailsKey;
}
