import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied()
abstract class Env {
  @EnviedField(varName: 'SENTRY_URL')
  static const String SENTRY_URL = _Env.SENTRY_URL;
}
