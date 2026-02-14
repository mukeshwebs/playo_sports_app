/// Application configuration constants
class AppConfig {
  AppConfig._();

  // App Info
  static const String appName = 'Playo';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration cacheTimeout = Duration(minutes: 5);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 32;
  static const int otpLength = 6;
  static const int phoneLength = 10;

  // Game Settings
  static const int minPlayersPerGame = 2;
  static const int maxPlayersPerGame = 30;
  static const int minGameDuration = 30; // minutes
  static const int maxGameDuration = 480; // minutes (8 hours)

  // Image Settings
  static const int maxImageSizeInBytes = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png', 'webp'];
  static const int maxImagesPerVenue = 10;
  static const int maxProfileImages = 1;

  // Cache Keys
  static const String userCacheKey = 'cached_user';
  static const String tokenCacheKey = 'auth_token';
  static const String refreshTokenCacheKey = 'refresh_token';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String themeModeKey = 'theme_mode';
  static const String languageKey = 'language';

  // Feature Flags
  static const bool enableChatFeature = true;
  static const bool enablePaymentFeature = true;
  static const bool enablePushNotifications = true;
  static const bool enableLocationServices = true;
}
