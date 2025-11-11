// lib/env/env.dart
import 'package:envied/envied.dart';

part 'env_dev.g.dart';

@Envied(obfuscate: true, path: '.env.dev')
final class EnvDev {
  EnvDev._();

  @EnviedField(varName: 'SENTRY_URL')
  static String sentryUrl = _EnvDev.sentryUrl;

  @EnviedField(varName: 'API_URL')
  static String apiUrl = _EnvDev.apiUrl;

  @EnviedField(varName: 'ONE_SIGNAL_KEY')
  static String oneSignalKey = _EnvDev.oneSignalKey;

  @EnviedField(varName: 'GOOGLE_MAPS_API_KEY')
  static String googleMapsApiKey = _EnvDev.googleMapsApiKey;

  @EnviedField(varName: 'GOOGLE_MAPS_PLACES_KEY_ANDROID')
  static String googleMapsPlacesKeyAndroid = _EnvDev.googleMapsPlacesKeyAndroid;

  @EnviedField(varName: 'GOOGLE_MAPS_PLACES_KEY_WEB')
  static String googleMapsPlacesKeyWeb = _EnvDev.googleMapsPlacesKeyWeb;

  @EnviedField(varName: 'GOOGLE_CLOUD_PROJECT_NUMBER')
  static int googleCloudProjectNumber = _EnvDev.googleCloudProjectNumber;

  @EnviedField(varName: 'POSTHOG_API_KEY')
  static String postHogApiKey = _EnvDev.postHogApiKey;

  @EnviedField(varName: 'POSTHOG_HOST')
  static String postHogHost = _EnvDev.postHogHost;

  @EnviedField(varName: 'MIXPANEL_TOKEN')
  static String mixpanelToken = _EnvDev.mixpanelToken;

  // Feedback Environment
  @EnviedField(varName: 'FEEDBACK_API_URL')
  static String feedbackApiUrl = _EnvDev.feedbackApiUrl;

  @EnviedField(varName: 'FEEDBACK_API_KEY')
  static String feedbackApiKey = _EnvDev.feedbackApiKey;

  //
  // @EnviedField(varName: 'GEOCODING_KEY')
  // static String geocodingKey = _Env.geocodingKey;
  //
  // @EnviedField(varName: 'PLACE_DETAILS_KEY')
  // static String placeDetailsKey = _Env.placeDetailsKey;
}
