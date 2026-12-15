import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  const AppConfig._();

  static const _defaultApiBaseUrl = 'http://localhost:8080/api/v1';
  static const _defaultGoogleWebClientId =
      '731941916866-ddbasncoom4l5s6bl88rl48pe2l7f1cd.apps.googleusercontent.com';

  static String get apiBaseUrl {
    if (dotenv.isInitialized) {
      final value = dotenv.env['API_BASE_URL'];
      if (value != null && value.isNotEmpty) return value;
    }
    return const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: _defaultApiBaseUrl,
    );
  }

  static String get googleWebClientId {
    if (dotenv.isInitialized) {
      final value = dotenv.env['GOOGLE_CLIENT_ID_WEB'];
      if (value != null && value.isNotEmpty) return value;
    }
    return const String.fromEnvironment(
      'GOOGLE_CLIENT_ID_WEB',
      defaultValue: _defaultGoogleWebClientId,
    );
  }

  static String get googleServerClientId {
    if (dotenv.isInitialized) {
      final value = dotenv.env['GOOGLE_SERVER_CLIENT_ID'];
      if (value != null && value.isNotEmpty) return value;
    }
    return const String.fromEnvironment(
      'GOOGLE_SERVER_CLIENT_ID',
      defaultValue: _defaultGoogleWebClientId,
    );
  }
}
