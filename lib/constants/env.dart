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

  @EnviedField(varName: 'APPSFLYER_KEY')
  static String appsFlyerKey = _Env.appsFlyerKey;

}
