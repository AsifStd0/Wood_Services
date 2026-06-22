enum Environment { development, production }

class Config {
  static const Environment currentEnvironment = Environment.development;

  static const String _devBaseUrl = 'http://3.27.171.3';
  static const String _prodBaseUrl = 'https://api.woodservice.com';

  static String get baseUrl {
    switch (currentEnvironment) {
      case Environment.development:
        return _devBaseUrl;
      case Environment.production:
        return _prodBaseUrl;
    }
  }

  static const String apiPath = '/api';
  static String get apiBaseUrl => '$baseUrl$apiPath';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  static bool get isDevelopment =>
      currentEnvironment == Environment.development;
  static bool get isProduction => currentEnvironment == Environment.production;

  static String get environmentName {
    switch (currentEnvironment) {
      case Environment.development:
        return 'Development';
      case Environment.production:
        return 'Production';
    }
  }
}
