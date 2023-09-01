import 'package:flutter_dotenv/flutter_dotenv.dart';

/// This class contains all application keys
class AppKeys {
  AppKeys._();

  static String get sentryUrl => dotenv.env['SENTRY_URL'] ?? 'null';
}
