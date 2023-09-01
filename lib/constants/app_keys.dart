import 'package:flutter_dotenv/flutter_dotenv.dart';

/// This class contains all application keys
abstract class AppKeys {
  AppKeys._();

  String get appName => dotenv.env['APP_NAME'] ?? 'null';
}
