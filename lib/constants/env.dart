import 'package:salon_template/constants/env_dev.dart';
import 'package:salon_template/constants/env_prod.dart';
import 'package:salon_template/constants/env_staging.dart';
import 'package:salon_template/global.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';

final class Env {
  Env._();

  static T _get<T>({
    required T Function() dev,
    required T Function() staging,
    required T Function() prod,
  }) {
    switch (flavor) {
      case Flavor.dev:
        return dev();
      case Flavor.staging:
        return staging();
      case Flavor.production:
        return prod();
    }
  }

  static String get sentryUrl => _get(
    dev: () => EnvDev.sentryUrl,
    staging: () => EnvStaging.sentryUrl,
    prod: () => EnvProd.sentryUrl,
  );

  static String get apiUrl => _get(
    dev: () => EnvDev.apiUrl,
    staging: () => EnvStaging.apiUrl,
    prod: () => EnvProd.apiUrl,
  );

  static String get oneSignalKey => _get(
    dev: () => EnvDev.oneSignalKey,
    staging: () => EnvStaging.oneSignalKey,
    prod: () => EnvProd.oneSignalKey,
  );

  static String get googleMapsApiKey => _get(
    dev: () => EnvDev.googleMapsApiKey,
    staging: () => EnvStaging.googleMapsApiKey,
    prod: () => EnvProd.googleMapsApiKey,
  );

  static String get googleMapsPlacesKeyAndroid => _get(
    dev: () => EnvDev.googleMapsPlacesKeyAndroid,
    staging: () => EnvStaging.googleMapsPlacesKeyAndroid,
    prod: () => EnvProd.googleMapsPlacesKeyAndroid,
  );

  static String get googleMapsPlacesKeyWeb => _get(
    dev: () => EnvDev.googleMapsPlacesKeyWeb,
    staging: () => EnvStaging.googleMapsPlacesKeyWeb,
    prod: () => EnvProd.googleMapsPlacesKeyWeb,
  );

  static int get googleCloudProjectNumber => _get(
    dev: () => EnvDev.googleCloudProjectNumber,
    staging: () => EnvStaging.googleCloudProjectNumber,
    prod: () => EnvProd.googleCloudProjectNumber,
  );

  static String get postHogApiKey => _get(
    dev: () => EnvDev.postHogApiKey,
    staging: () => EnvStaging.postHogApiKey,
    prod: () => EnvProd.postHogApiKey,
  );

  static String get postHogHost => _get(
    dev: () => EnvDev.postHogHost,
    staging: () => EnvStaging.postHogHost,
    prod: () => EnvProd.postHogHost,
  );

  static String get mixpanelToken => _get(
    dev: () => EnvDev.mixpanelToken,
    staging: () => EnvStaging.mixpanelToken,
    prod: () => EnvProd.mixpanelToken,
  );

  // Feedback Environment
  static String get feedbackApiUrl => _get(
    dev: () => EnvDev.feedbackApiUrl,
    staging: () => EnvStaging.feedbackApiUrl,
    prod: () => EnvProd.feedbackApiUrl,
  );

  static String get feedbackApiKey => _get(
    dev: () => EnvDev.feedbackApiKey,
    staging: () => EnvStaging.feedbackApiKey,
    prod: () => EnvProd.feedbackApiKey,
  );

  //
  // @EnviedField(varName: 'GEOCODING_KEY')
  // static String geocodingKey = _Env.geocodingKey;
  //
  // @EnviedField(varName: 'PLACE_DETAILS_KEY')
  // static String placeDetailsKey = _Env.placeDetailsKey;

  // Payment redirect environment identifier (sent to backend for redirect URL construction)
  static String get paymentRedirectEnv => _get(
    dev: () => 'local',
    staging: () => 'staging',
    prod: () => 'prod',
  );
}
