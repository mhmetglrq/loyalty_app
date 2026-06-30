import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract class AppConfig {
  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? '';
  static String get apiKey => dotenv.env['API_KEY'] ?? '';
  static String get appEnv => dotenv.env['APP_ENV'] ?? 'development';
  static String get sentryDsn => dotenv.env['SENTRY_DSN'] ?? '';
  static bool get isProduction => appEnv == 'production';
}
