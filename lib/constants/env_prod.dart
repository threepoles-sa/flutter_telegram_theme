// lib/env/env.dart
import 'package:envied/envied.dart';

part 'env_prod.g.dart';

@Envied(obfuscate: true, path: '.env.prod')
final class EnvProd {
  EnvProd._();

  @EnviedField(varName: 'SENTRY_URL')
  static String sentryUrl = _EnvProd.sentryUrl;

  @EnviedField(varName: 'API_URL')
  static String apiUrl = _EnvProd.apiUrl;

  @EnviedField(varName: 'ONE_SIGNAL_KEY')
  static String oneSignalKey = _EnvProd.oneSignalKey;

  @EnviedField(varName: 'GOOGLE_MAPS_API_KEY')
  static String googleMapsApiKey = _EnvProd.googleMapsApiKey;

  @EnviedField(varName: 'GOOGLE_MAPS_PLACES_KEY_ANDROID')
  static String googleMapsPlacesKeyAndroid =
      _EnvProd.googleMapsPlacesKeyAndroid;

  @EnviedField(varName: 'GOOGLE_MAPS_PLACES_KEY_WEB')
  static String googleMapsPlacesKeyWeb = _EnvProd.googleMapsPlacesKeyWeb;

  @EnviedField(varName: 'GOOGLE_CLOUD_PROJECT_NUMBER')
  static int googleCloudProjectNumber = _EnvProd.googleCloudProjectNumber;

  @EnviedField(varName: 'POSTHOG_API_KEY')
  static String postHogApiKey = _EnvProd.postHogApiKey;

  @EnviedField(varName: 'POSTHOG_HOST')
  static String postHogHost = _EnvProd.postHogHost;

  @EnviedField(varName: 'MIXPANEL_TOKEN')
  static String mixpanelToken = _EnvProd.mixpanelToken;

  // Feedback Environment
  @EnviedField(varName: 'FEEDBACK_API_URL')
  static String feedbackApiUrl = _EnvProd.feedbackApiUrl;
  @EnviedField(varName: 'FEEDBACK_API_KEY')
  static String feedbackApiKey = _EnvProd.feedbackApiKey;

  //
  // @EnviedField(varName: 'GEOCODING_KEY')
  // static String geocodingKey = _Env.geocodingKey;
  //
  // @EnviedField(varName: 'PLACE_DETAILS_KEY')
  // static String placeDetailsKey = _Env.placeDetailsKey;
}
