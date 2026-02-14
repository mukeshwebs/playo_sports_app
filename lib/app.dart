import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/core.dart';
import 'providers/auth_provider.dart';
import 'providers/venue_provider.dart';
import 'providers/game_provider.dart';
import 'providers/player_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/location_provider.dart';
import 'providers/social_provider.dart';
import 'data/services/local_storage_service.dart';

import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/otp_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/games/game_details_screen.dart';
import 'screens/games/create_game_screen.dart';
import 'screens/games/rate_game_screen.dart';
import 'screens/players/player_details_screen.dart';
import 'screens/chat/chats_screen.dart';
import 'screens/chat/chat_detail_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/social/create_buddy_post_screen.dart';
import 'screens/social/buddy_posts_screen.dart';

import 'screens/games/games_screen.dart';
import 'screens/players/players_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/my_games_screen.dart';
import 'screens/profile/settings_screen.dart';
import 'models/game_model.dart';

/// Main application widget - District-inspired dark theme
class PlayoApp extends StatelessWidget {
  final LocalStorageService localStorage;

  const PlayoApp({
    super.key,
    required this.localStorage,
  });

  @override
  Widget build(BuildContext context) {
    // Set system UI overlay style for dark theme
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF16162A),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    return MultiProvider(
      providers: [
        // Core services
        Provider<LocalStorageService>.value(value: localStorage),
        
        // State providers
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => VenueProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => SocialProvider()),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        
        // Theme configuration - Dark theme as default
        theme: AppTheme.dark,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        
        // Navigation
        initialRoute: AppRoutes.splash,
        routes: _buildRoutes(),
        
        // Builder for global configurations
        builder: (context, child) {
          return MediaQuery(
            // Prevent text scaling issues
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.noScaling,
            ),
            child: GestureDetector(
              // Dismiss keyboard on tap outside
              onTap: () => FocusScope.of(context).unfocus(),
              child: child,
            ),
          );
        },
      ),
    );
  }

  /// Build route map
  Map<String, WidgetBuilder> _buildRoutes() {
    return {
      // Auth routes
      AppRoutes.splash: (context) => const SplashScreen(),
      AppRoutes.login: (context) => const LoginScreen(),
      AppRoutes.otp: (context) => const OtpScreen(),
      AppRoutes.signup: (context) => const SignupScreen(),
      
      // Main routes
      AppRoutes.home: (context) => const HomeScreen(),
      
      // Game routes
      AppRoutes.games: (context) => const GamesScreen(),
      AppRoutes.gameDetails: (context) => const GameDetailsScreen(),
      AppRoutes.createGame: (context) => const CreateGameScreen(),
      
      // Player routes
      AppRoutes.players: (context) => const PlayersScreen(),
      AppRoutes.playerDetails: (context) => const PlayerDetailsScreen(),
      
      // Profile routes
      AppRoutes.profile: (context) => const ProfileScreen(),
      AppRoutes.editProfile: (context) => const EditProfileScreen(),
      AppRoutes.settings: (context) => const SettingsScreen(),
      '/my-games': (context) => const MyGamesScreen(),
      
      // Chat routes
      AppRoutes.chats: (context) => const ChatsScreen(),
      AppRoutes.chatDetail: (context) => const ChatDetailScreen(),
      
      // Notifications
      AppRoutes.notifications: (context) => const NotificationsScreen(),
      
      // Rate game
      '/rate-game': (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;
        return RateGameScreen(
          game: args['game'] as GameModel,
          players: List<Map<String, dynamic>>.from(args['players']),
        );
      },
      
      // Social routes
      '/create-buddy-post': (context) => const CreateBuddyPostScreen(),
      '/buddy-posts': (context) => const BuddyPostsScreen(),
    };
  }
}
