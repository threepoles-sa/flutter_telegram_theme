// lib/env/env.dart
import 'package:envied/envied.dart';

part 'env_staging.g.dart';

@Envied(obfuscate: true, path: '.env.staging')
final class EnvStaging {
  EnvStaging._();

  @EnviedField(varName: 'SENTRY_URL')
  static String sentryUrl = _EnvStaging.sentryUrl;

  @EnviedField(varName: 'API_URL')
  static String apiUrl = _EnvStaging.apiUrl;

  @EnviedField(varName: 'ONE_SIGNAL_KEY')
  static String oneSignalKey = _EnvStaging.oneSignalKey;

  @EnviedField(varName: 'GOOGLE_MAPS_API_KEY')
  static String googleMapsApiKey = _EnvStaging.googleMapsApiKey;

  @EnviedField(varName: 'GOOGLE_MAPS_PLACES_KEY_ANDROID')
  static String googleMapsPlacesKeyAndroid =
      _EnvStaging.googleMapsPlacesKeyAndroid;

  @EnviedField(varName: 'GOOGLE_MAPS_PLACES_KEY_WEB')
  static String googleMapsPlacesKeyWeb = _EnvStaging.googleMapsPlacesKeyWeb;

  @EnviedField(varName: 'GOOGLE_CLOUD_PROJECT_NUMBER')
  static int googleCloudProjectNumber = _EnvStaging.googleCloudProjectNumber;

  @EnviedField(varName: 'POSTHOG_API_KEY')
  static String postHogApiKey = _EnvStaging.postHogApiKey;

  @EnviedField(varName: 'POSTHOG_HOST')
  static String postHogHost = _EnvStaging.postHogHost;

  @EnviedField(varName: 'MIXPANEL_TOKEN')
  static String mixpanelToken = _EnvStaging.mixpanelToken;

  // Feedback Environment
  @EnviedField(varName: 'FEEDBACK_API_URL')
  static String feedbackApiUrl = _EnvStaging.feedbackApiUrl;
  @EnviedField(varName: 'FEEDBACK_API_KEY')
  static String feedbackApiKey = _EnvStaging.feedbackApiKey;
  //
  // @EnviedField(varName: 'GEOCODING_KEY')
  // static String geocodingKey = _Env.geocodingKey;
  //
  // @EnviedField(varName: 'PLACE_DETAILS_KEY')
  // static String placeDetailsKey = _Env.placeDetailsKey;
}
