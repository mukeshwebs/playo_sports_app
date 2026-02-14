import 'package:flutter/material.dart';

/// Route names constants
class AppRoutes {
  AppRoutes._();

  // Auth Routes
  static const String splash = '/splash';
  static const String login = '/login';
  static const String otp = '/otp';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';

  // Main Routes
  static const String home = '/home';
  static const String search = '/search';
  static const String notifications = '/notifications';

  // Game Routes
  static const String games = '/games';
  static const String gameDetails = '/game-details';
  static const String createGame = '/create-game';
  static const String editGame = '/edit-game';
  static const String gameParticipants = '/game-participants';

  // Venue Routes
  static const String venues = '/venues';
  static const String venueDetails = '/venue-details';
  static const String bookVenue = '/book-venue';
  static const String venueReviews = '/venue-reviews';

  // Player Routes
  static const String players = '/players';
  static const String playerDetails = '/player-details';
  static const String connections = '/connections';

  // Chat Routes
  static const String chats = '/chats';
  static const String chatDetail = '/chat-detail';

  // Profile Routes
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String bookings = '/bookings';
  static const String bookingDetails = '/booking-details';
}

/// Route arguments for type-safe navigation
class GameDetailsArgs {
  final String gameId;
  final dynamic game; // GameModel

  const GameDetailsArgs({required this.gameId, this.game});
}

class VenueDetailsArgs {
  final String venueId;
  final dynamic venue; // VenueModel

  const VenueDetailsArgs({required this.venueId, this.venue});
}

class PlayerDetailsArgs {
  final String playerId;
  final dynamic player; // UserModel

  const PlayerDetailsArgs({required this.playerId, this.player});
}

class ChatDetailArgs {
  final String chatId;
  final String participantId;
  final String participantName;
  final String? participantImage;

  const ChatDetailArgs({
    required this.chatId,
    required this.participantId,
    required this.participantName,
    this.participantImage,
  });
}

class OtpScreenArgs {
  final String phoneNumber;
  final bool isSignup;

  const OtpScreenArgs({
    required this.phoneNumber,
    this.isSignup = false,
  });
}

/// App Router for generating routes
class AppRouter {
  AppRouter._();

  /// Generate route based on settings
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      // Auth routes will be handled by screens themselves
      // Add more routes as needed
      default:
        return _errorRoute(settings.name);
    }
  }

  /// Error route when route not found
  static Route<dynamic> _errorRoute(String? routeName) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Route "$routeName" not found',
                style: const TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Navigate with fade transition
  static Route<T> fadeRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  /// Navigate with slide transition
  static Route<T> slideRoute<T>(Widget page, {SlideDirection direction = SlideDirection.right}) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        Offset begin;
        switch (direction) {
          case SlideDirection.right:
            begin = const Offset(1.0, 0.0);
            break;
          case SlideDirection.left:
            begin = const Offset(-1.0, 0.0);
            break;
          case SlideDirection.up:
            begin = const Offset(0.0, 1.0);
            break;
          case SlideDirection.down:
            begin = const Offset(0.0, -1.0);
            break;
        }
        return SlideTransition(
          position: Tween<Offset>(begin: begin, end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutQuart),
          ),
          child: child,
        );
      },
    );
  }

  /// Navigate with scale transition
  static Route<T> scaleRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.8, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutQuart),
          ),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}

/// Slide direction for slide transitions
enum SlideDirection { right, left, up, down }

/// Navigation extension for cleaner navigation calls
extension NavigationExtension on BuildContext {
  /// Navigate to game details
  Future<T?> goToGameDetails<T>(GameDetailsArgs args) {
    return Navigator.of(this).pushNamed<T>(
      AppRoutes.gameDetails,
      arguments: args,
    );
  }

  /// Navigate to venue details
  Future<T?> goToVenueDetails<T>(VenueDetailsArgs args) {
    return Navigator.of(this).pushNamed<T>(
      AppRoutes.venueDetails,
      arguments: args,
    );
  }

  /// Navigate to player details
  Future<T?> goToPlayerDetails<T>(PlayerDetailsArgs args) {
    return Navigator.of(this).pushNamed<T>(
      AppRoutes.playerDetails,
      arguments: args,
    );
  }

  /// Navigate to chat detail
  Future<T?> goToChatDetail<T>(ChatDetailArgs args) {
    return Navigator.of(this).pushNamed<T>(
      AppRoutes.chatDetail,
      arguments: args,
    );
  }

  /// Navigate to create game
  Future<T?> goToCreateGame<T>() {
    return Navigator.of(this).pushNamed<T>(AppRoutes.createGame);
  }

  /// Navigate to home and clear stack
  Future<T?> goToHome<T>() {
    return Navigator.of(this).pushNamedAndRemoveUntil<T>(
      AppRoutes.home,
      (route) => false,
    );
  }

  /// Navigate to login and clear stack
  Future<T?> goToLogin<T>() {
    return Navigator.of(this).pushNamedAndRemoveUntil<T>(
      AppRoutes.login,
      (route) => false,
    );
  }
}
