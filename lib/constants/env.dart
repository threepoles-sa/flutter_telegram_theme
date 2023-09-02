// lib/env/env.dart
import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(obfuscate: true)
final class Env {
  Env._();

  @EnviedField(varName: 'SENTRY_URL')
  static String sentryUrl = _Env.sentryUrl;
}
