import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_response.dart';
import '../../models/user_model.dart';
import '../../models/game_model.dart';
import '../../models/venue_model.dart';
import '../../models/chat_model.dart';
import '../models/notification_model.dart';
import '../models/review_model.dart';

// Re-export models for convenience
export '../../models/user_model.dart';
export '../../models/game_model.dart';
export '../../models/venue_model.dart';
export '../../models/chat_model.dart';

/// API Service for making API calls
/// This service wraps the ApiClient and provides type-safe methods
class ApiService {
  final ApiClient _client;

  ApiService({ApiClient? client}) : _client = client ?? ApiClient();

  /// Set auth token
  void setAuthToken(String? token) => _client.setAuthToken(token);

  /// Clear auth token
  void clearAuthToken() => _client.clearAuthToken();

  // ============ Auth APIs ============

  /// Login with phone number
  Future<ApiResponse<Map<String, dynamic>>> login(String phone) async {
    return _client.post(ApiConstants.login, body: {'phone': phone});
  }

  /// Verify OTP
  Future<ApiResponse<Map<String, dynamic>>> verifyOtp(
    String phone,
    String otp,
  ) async {
    return _client.post(
      ApiConstants.verifyOtp,
      body: {'phone': phone, 'otp': otp},
    );
  }

  /// Resend OTP
  Future<ApiResponse<void>> resendOtp(String phone) async {
    return _client.post(ApiConstants.resendOtp, body: {'phone': phone});
  }

  /// Register new user
  Future<ApiResponse<UserModel>> register({
    required String name,
    required String email,
    required String phone,
    required List<String> sports,
    required String skillLevel,
    required String city,
  }) async {
    return _client.post<UserModel>(
      ApiConstants.register,
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'sports': sports,
        'skillLevel': skillLevel,
        'city': city,
      },
      fromJson: (json) => UserModel.fromJson(json),
    );
  }

  /// Refresh token
  Future<ApiResponse<Map<String, dynamic>>> refreshToken(
    String refreshToken,
  ) async {
    return _client.post(
      ApiConstants.refreshToken,
      body: {'refresh_token': refreshToken},
    );
  }

  /// Logout
  Future<ApiResponse<void>> logout() async {
    return _client.post(ApiConstants.logout);
  }

  // ============ User APIs ============

  /// Get current user profile
  Future<ApiResponse<UserModel>> getCurrentUser() async {
    return _client.get<UserModel>(
      ApiConstants.userProfile,
      fromJson: (json) => UserModel.fromJson(json),
    );
  }

  /// Update user profile
  Future<ApiResponse<UserModel>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    return _client.put<UserModel>(
      ApiConstants.updateProfile,
      body: data,
      fromJson: (json) => UserModel.fromJson(json),
    );
  }

  /// Get user by ID
  Future<ApiResponse<UserModel>> getUserById(String userId) async {
    return _client.get<UserModel>(
      '${ApiConstants.users}/$userId',
      fromJson: (json) => UserModel.fromJson(json),
    );
  }

  /// Get all players
  Future<ApiResponse<List<UserModel>>> getPlayers({
    int page = 1,
    int perPage = 20,
    String? sport,
    String? skillLevel,
    String? city,
  }) async {
    return _client.get<List<UserModel>>(
      ApiConstants.users,
      queryParams: {
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (sport != null) 'sport': sport,
        if (skillLevel != null) 'skill_level': skillLevel,
        if (city != null) 'city': city,
      },
      fromJson: (json) => (json as List)
          .map((e) => UserModel.fromJson(e))
          .toList(),
    );
  }

  // ============ Game APIs ============

  /// Get all games
  Future<ApiResponse<List<GameModel>>> getGames({
    int page = 1,
    int perPage = 20,
    String? sport,
    String? skillLevel,
    String? city,
    DateTime? date,
  }) async {
    return _client.get<List<GameModel>>(
      ApiConstants.games,
      queryParams: {
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (sport != null) 'sport': sport,
        if (skillLevel != null) 'skill_level': skillLevel,
        if (city != null) 'city': city,
        if (date != null) 'date': date.toIso8601String().split('T')[0],
      },
      fromJson: (json) => (json as List)
          .map((e) => GameModel.fromJson(e))
          .toList(),
    );
  }

  /// Get game by ID
  Future<ApiResponse<GameModel>> getGameById(String gameId) async {
    return _client.get<GameModel>(
      '${ApiConstants.games}/$gameId',
      fromJson: (json) => GameModel.fromJson(json),
    );
  }

  /// Create game
  Future<ApiResponse<GameModel>> createGame(Map<String, dynamic> data) async {
    return _client.post<GameModel>(
      ApiConstants.games,
      body: data,
      fromJson: (json) => GameModel.fromJson(json),
    );
  }

  /// Update game
  Future<ApiResponse<GameModel>> updateGame(
    String gameId,
    Map<String, dynamic> data,
  ) async {
    return _client.put<GameModel>(
      '${ApiConstants.games}/$gameId',
      body: data,
      fromJson: (json) => GameModel.fromJson(json),
    );
  }

  /// Join game
  Future<ApiResponse<GameModel>> joinGame(String gameId) async {
    return _client.post<GameModel>(
      ApiConstants.withParams(ApiConstants.joinGame, {'id': gameId}),
      fromJson: (json) => GameModel.fromJson(json),
    );
  }

  /// Leave game
  Future<ApiResponse<void>> leaveGame(String gameId) async {
    return _client.post(
      ApiConstants.withParams(ApiConstants.leaveGame, {'id': gameId}),
    );
  }

  /// Cancel game
  Future<ApiResponse<void>> cancelGame(String gameId) async {
    return _client.post(
      ApiConstants.withParams(ApiConstants.cancelGame, {'id': gameId}),
    );
  }

  /// Get my games
  Future<ApiResponse<List<GameModel>>> getMyGames() async {
    return _client.get<List<GameModel>>(
      ApiConstants.myGames,
      fromJson: (json) => (json as List)
          .map((e) => GameModel.fromJson(e))
          .toList(),
    );
  }

  // ============ Venue APIs ============

  /// Get all venues
  Future<ApiResponse<List<VenueModel>>> getVenues({
    int page = 1,
    int perPage = 20,
    String? sport,
    String? city,
    double? latitude,
    double? longitude,
    double? radius,
  }) async {
    return _client.get<List<VenueModel>>(
      ApiConstants.venues,
      queryParams: {
        'page': page.toString(),
        'per_page': perPage.toString(),
        if (sport != null) 'sport': sport,
        if (city != null) 'city': city,
        if (latitude != null) 'lat': latitude.toString(),
        if (longitude != null) 'lng': longitude.toString(),
        if (radius != null) 'radius': radius.toString(),
      },
      fromJson: (json) => (json as List)
          .map((e) => VenueModel.fromJson(e))
          .toList(),
    );
  }

  /// Get venue by ID
  Future<ApiResponse<VenueModel>> getVenueById(String venueId) async {
    return _client.get<VenueModel>(
      ApiConstants.withParams(ApiConstants.venueDetails, {'id': venueId}),
      fromJson: (json) => VenueModel.fromJson(json),
    );
  }

  /// Get venue slots
  Future<ApiResponse<Map<String, List<String>>>> getVenueSlots(
    String venueId,
    DateTime date,
  ) async {
    return _client.get(
      ApiConstants.withParams(ApiConstants.venueSlots, {'id': venueId}),
      queryParams: {'date': date.toIso8601String().split('T')[0]},
    );
  }

  // ============ Booking APIs ============

  /// Create booking
  Future<ApiResponse<BookingModel>> createBooking(
    Map<String, dynamic> data,
  ) async {
    return _client.post<BookingModel>(
      ApiConstants.bookings,
      body: data,
      fromJson: (json) => BookingModel.fromJson(json),
    );
  }

  /// Get my bookings
  Future<ApiResponse<List<BookingModel>>> getMyBookings() async {
    return _client.get<List<BookingModel>>(
      ApiConstants.myBookings,
      fromJson: (json) => (json as List)
          .map((e) => BookingModel.fromJson(e))
          .toList(),
    );
  }

  /// Cancel booking
  Future<ApiResponse<void>> cancelBooking(String bookingId) async {
    return _client.post(
      ApiConstants.withParams(ApiConstants.cancelBooking, {'id': bookingId}),
    );
  }

  // ============ Chat APIs ============

  /// Get all chats
  Future<ApiResponse<List<ChatModel>>> getChats() async {
    return _client.get<List<ChatModel>>(
      ApiConstants.chats,
      fromJson: (json) => (json as List)
          .map((e) => ChatModel.fromJson(e))
          .toList(),
    );
  }

  /// Get chat messages
  Future<ApiResponse<List<MessageModel>>> getChatMessages(
    String chatId, {
    int page = 1,
    int perPage = 50,
  }) async {
    return _client.get<List<MessageModel>>(
      ApiConstants.withParams(ApiConstants.chatMessages, {'id': chatId}),
      queryParams: {
        'page': page.toString(),
        'per_page': perPage.toString(),
      },
      fromJson: (json) => (json as List)
          .map((e) => MessageModel.fromJson(e))
          .toList(),
    );
  }

  /// Send message
  Future<ApiResponse<MessageModel>> sendMessage(
    String chatId,
    Map<String, dynamic> data,
  ) async {
    return _client.post<MessageModel>(
      ApiConstants.withParams(ApiConstants.sendMessage, {'id': chatId}),
      body: data,
      fromJson: (json) => MessageModel.fromJson(json),
    );
  }

  /// Mark chat as read
  Future<ApiResponse<void>> markChatAsRead(String chatId) async {
    return _client.post(
      ApiConstants.withParams(ApiConstants.markAsRead, {'id': chatId}),
    );
  }

  // ============ Notification APIs ============

  /// Get notifications
  Future<ApiResponse<List<NotificationModel>>> getNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    return _client.get<List<NotificationModel>>(
      ApiConstants.notifications,
      queryParams: {
        'page': page.toString(),
        'per_page': perPage.toString(),
      },
      fromJson: (json) => (json as List)
          .map((e) => NotificationModel.fromJson(e))
          .toList(),
    );
  }

  /// Mark notification as read
  Future<ApiResponse<void>> markNotificationAsRead(String notificationId) async {
    return _client.post(
      ApiConstants.withParams(
        ApiConstants.markNotificationRead,
        {'id': notificationId},
      ),
    );
  }

  /// Mark all notifications as read
  Future<ApiResponse<void>> markAllNotificationsAsRead() async {
    return _client.post(ApiConstants.markAllNotificationsRead);
  }

  // ============ Review APIs ============

  /// Get venue reviews
  Future<ApiResponse<List<ReviewModel>>> getVenueReviews(
    String venueId, {
    int page = 1,
    int perPage = 20,
  }) async {
    return _client.get<List<ReviewModel>>(
      ApiConstants.withParams(ApiConstants.venueReviewsEndpoint, {'id': venueId}),
      queryParams: {
        'page': page.toString(),
        'per_page': perPage.toString(),
      },
      fromJson: (json) => (json as List)
          .map((e) => ReviewModel.fromJson(e))
          .toList(),
    );
  }

  /// Create review
  Future<ApiResponse<ReviewModel>> createReview(
    Map<String, dynamic> data,
  ) async {
    return _client.post<ReviewModel>(
      ApiConstants.reviews,
      body: data,
      fromJson: (json) => ReviewModel.fromJson(json),
    );
  }

  // ============ Connection APIs ============

  /// Get user connections
  Future<ApiResponse<List<UserModel>>> getConnections() async {
    return _client.get<List<UserModel>>(
      ApiConstants.userConnections,
      fromJson: (json) => (json as List)
          .map((e) => UserModel.fromJson(e))
          .toList(),
    );
  }

  /// Get connection requests
  Future<ApiResponse<List<ConnectionRequest>>> getConnectionRequests() async {
    return _client.get<List<ConnectionRequest>>(
      ApiConstants.connectionRequests,
      fromJson: (json) => (json as List)
          .map((e) => ConnectionRequest.fromJson(e))
          .toList(),
    );
  }

  /// Send connection request
  Future<ApiResponse<void>> sendConnectionRequest(
    String userId, {
    String? message,
  }) async {
    return _client.post(
      ApiConstants.connectionRequests,
      body: {
        'user_id': userId,
        if (message != null) 'message': message,
      },
    );
  }

  /// Accept connection request
  Future<ApiResponse<void>> acceptConnectionRequest(String requestId) async {
    return _client.post(
      '${ApiConstants.connectionRequests}/$requestId/accept',
    );
  }

  /// Reject connection request
  Future<ApiResponse<void>> rejectConnectionRequest(String requestId) async {
    return _client.post(
      '${ApiConstants.connectionRequests}/$requestId/reject',
    );
  }

  /// Dispose client
  void dispose() => _client.dispose();
}
