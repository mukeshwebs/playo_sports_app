/// API endpoint constants
class ApiConstants {
  ApiConstants._();

  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resendOtp = '/auth/resend-otp';
  static const String refreshToken = '/auth/refresh-token';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // User Endpoints
  static const String users = '/users';
  static const String userProfile = '/users/profile';
  static const String updateProfile = '/users/profile';
  static const String uploadProfileImage = '/users/profile/image';
  static const String userConnections = '/users/connections';
  static const String connectionRequests = '/users/connection-requests';

  // Game Endpoints
  static const String games = '/games';
  static const String myGames = '/games/my-games';
  static const String joinedGames = '/games/joined';
  static const String hostedGames = '/games/hosted';
  static const String joinGame = '/games/{id}/join';
  static const String leaveGame = '/games/{id}/leave';
  static const String cancelGame = '/games/{id}/cancel';
  static const String gameParticipants = '/games/{id}/participants';

  // Venue Endpoints
  static const String venues = '/venues';
  static const String venueDetails = '/venues/{id}';
  static const String venueSlots = '/venues/{id}/slots';
  static const String venueReviews = '/venues/{id}/reviews';
  static const String nearbyVenues = '/venues/nearby';

  // Booking Endpoints
  static const String bookings = '/bookings';
  static const String myBookings = '/bookings/my-bookings';
  static const String bookingDetails = '/bookings/{id}';
  static const String cancelBooking = '/bookings/{id}/cancel';

  // Chat Endpoints
  static const String chats = '/chats';
  static const String chatMessages = '/chats/{id}/messages';
  static const String sendMessage = '/chats/{id}/messages';
  static const String markAsRead = '/chats/{id}/read';

  // Notification Endpoints
  static const String notifications = '/notifications';
  static const String markNotificationRead = '/notifications/{id}/read';
  static const String markAllNotificationsRead = '/notifications/read-all';
  static const String registerFcmToken = '/notifications/fcm-token';

  // Review Endpoints
  static const String reviews = '/reviews';
  static const String playerReviews = '/reviews/player/{id}';
  static const String venueReviewsEndpoint = '/reviews/venue/{id}';

  // Search Endpoints
  static const String searchGames = '/search/games';
  static const String searchVenues = '/search/venues';
  static const String searchPlayers = '/search/players';

  // Misc Endpoints
  static const String sports = '/sports';
  static const String cities = '/cities';
  static const String appConfig = '/config';

  /// Replace path parameters in endpoint
  static String withParams(String endpoint, Map<String, String> params) {
    String result = endpoint;
    params.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }
}
