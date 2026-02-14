/// Environment configuration for the app
enum Environment {
  development,
  staging,
  production,
}

class EnvironmentConfig {
  static Environment _currentEnvironment = Environment.development;

  static Environment get current => _currentEnvironment;

  static void setEnvironment(Environment env) {
    _currentEnvironment = env;
  }

  static bool get isDevelopment => _currentEnvironment == Environment.development;
  static bool get isStaging => _currentEnvironment == Environment.staging;
  static bool get isProduction => _currentEnvironment == Environment.production;

  static String get baseUrl {
    switch (_currentEnvironment) {
      case Environment.development:
        return 'https://dev-api.playo.com/v1';
      case Environment.staging:
        return 'https://staging-api.playo.com/v1';
      case Environment.production:
        return 'https://api.playo.com/v1';
    }
  }

  static String get websocketUrl {
    switch (_currentEnvironment) {
      case Environment.development:
        return 'wss://dev-ws.playo.com';
      case Environment.staging:
        return 'wss://staging-ws.playo.com';
      case Environment.production:
        return 'wss://ws.playo.com';
    }
  }

  static bool get enableLogging => !isProduction;
  static bool get enableCrashlytics => isProduction;
}
