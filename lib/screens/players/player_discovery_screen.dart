import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/user_model.dart';
import '../../core/constants/app_colors.dart';

class PlayerDiscoveryScreen extends StatefulWidget {
  const PlayerDiscoveryScreen({super.key});

  @override
  State<PlayerDiscoveryScreen> createState() => _PlayerDiscoveryScreenState();
}

class _PlayerDiscoveryScreenState extends State<PlayerDiscoveryScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  Offset _cardOffset = Offset.zero;
  double _cardRotation = 0;
  late AnimationController _matchAnimationController;
  bool _showMatchAnimation = false;
  UserModel? _matchedPlayer;

  @override
  void initState() {
    super.initState();
    _matchAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void dispose() {
    _matchAnimationController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _cardOffset += details.delta;
      _cardRotation = _cardOffset.dx / 300 * 0.4;
    });
  }

  void _onPanEnd(DragEndDetails details, UserModel player) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (_cardOffset.dx > screenWidth * 0.3) {
      // Swiped right - Connect
      _handleConnect(player);
    } else if (_cardOffset.dx < -screenWidth * 0.3) {
      // Swiped left - Skip
      _handleSkip();
    } else {
      // Return to center
      setState(() {
        _cardOffset = Offset.zero;
        _cardRotation = 0;
      });
    }
  }

  void _handleConnect(UserModel player) async {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUserId = authProvider.currentUser?.id ?? '';

    // Animate card off screen
    setState(() {
      _cardOffset = Offset(MediaQuery.of(context).size.width * 1.5, 0);
    });

    await Future.delayed(const Duration(milliseconds: 200));

    // Send connection request
    final currentUser = authProvider.currentUser;
    await playerProvider.sendConnectionRequest(
      currentUserId,
      currentUser?.name ?? 'User',
      currentUser?.profileImage,
      player.id,
    );

    // Check if it's a match (mock - randomly match 30% of the time)
    final isMatch = DateTime.now().millisecond % 3 == 0;

    if (isMatch) {
      _showMatch(player);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Connection request sent to ${player.name}!'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }

    _moveToNextCard();
  }

  void _handleSkip() async {
    setState(() {
      _cardOffset = Offset(-MediaQuery.of(context).size.width * 1.5, 0);
    });

    await Future.delayed(const Duration(milliseconds: 200));
    _moveToNextCard();
  }

  void _moveToNextCard() {
    setState(() {
      _currentIndex++;
      _cardOffset = Offset.zero;
      _cardRotation = 0;
    });
  }

  void _showMatch(UserModel player) {
    setState(() {
      _matchedPlayer = player;
      _showMatchAnimation = true;
    });
    _matchAnimationController.forward(from: 0);
  }

  void _dismissMatch() {
    setState(() {
      _showMatchAnimation = false;
      _matchedPlayer = null;
    });
  }

  void _startChatWithMatch() {
    if (_matchedPlayer == null) return;

    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    chatProvider.startChat(
      participantId: _matchedPlayer!.id,
      participantName: _matchedPlayer!.name,
      participantImage: _matchedPlayer!.profileImage,
    );

    _dismissMatch();

    Navigator.pushNamed(context, '/chat-detail', arguments: {
      'participantId': _matchedPlayer!.id,
      'participantName': _matchedPlayer!.name,
      'participantImage': _matchedPlayer!.profileImage,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Location Selector Header
                _buildLocationHeader(),
                
                // Main Content
                Expanded(
                  child: Consumer<PlayerProvider>(
                    builder: (context, playerProvider, _) {
                      if (playerProvider.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final players = playerProvider.players;
                      if (players.isEmpty) {
                        return _buildEmptyState();
                      }

                      if (_currentIndex >= players.length) {
                        return _buildNoMorePlayers();
                      }

                      return _buildSwipeCards(players);
                    },
                  ),
                ),
              ],
            ),

            // Match Animation Overlay
            if (_showMatchAnimation && _matchedPlayer != null)
              _buildMatchOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationHeader() {
    return Consumer<LocationProvider>(
      builder: (context, locationProvider, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => _showLocationPicker(context, locationProvider),
                  child: Row(
                    children: [
                      Text(
                        locationProvider.locationDisplay,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/chats'),
                icon: Consumer<ChatProvider>(
                  builder: (context, chatProvider, _) {
                    final unreadCount = chatProvider.totalUnreadCount;
                    return Badge(
                      isLabelVisible: unreadCount > 0,
                      label: Text('$unreadCount'),
                      child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                    );
                  },
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/notifications'),
                icon: const Icon(Icons.notifications_outlined, color: Colors.white),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLocationPicker(BuildContext context, LocationProvider locationProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📍 Select Location',
              style: GoogleFonts.varelaRound(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text('🏙️ City', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600, color: Colors.white)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: locationProvider.cities.map((city) {
                final isSelected = locationProvider.selectedCity == city;
                return ChoiceChip(
                  key: ValueKey('city_$city'),
                  label: Text(city),
                  selected: isSelected,
                  onSelected: (_) {
                    locationProvider.setCity(city);
                    Navigator.pop(context);
                  },
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.cardBackgroundLight,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.white,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('📍 Area', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600, color: Colors.white)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: locationProvider.currentAreas.map((area) {
                final isSelected = locationProvider.selectedArea == area;
                return ChoiceChip(
                  key: ValueKey('area_$area'),
                  label: Text(area),
                  selected: isSelected,
                  onSelected: (_) {
                    locationProvider.setArea(area);
                    Navigator.pop(context);
                  },
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.cardBackgroundLight,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.white,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeCards(List<UserModel> players) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Background card (next)
        if (_currentIndex + 1 < players.length)
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Transform.scale(
                scale: 0.95,
                child: _PlayerSwipeCard(
                  player: players[_currentIndex + 1],
                  onConnect: () {},
                  onSkip: () {},
                  onMessage: () {},
                ),
              ),
            ),
          ),

        // Current card
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: GestureDetector(
              onPanUpdate: _onPanUpdate,
              onPanEnd: (details) => _onPanEnd(details, players[_currentIndex]),
              child: Transform.translate(
                offset: _cardOffset,
                child: Transform.rotate(
                  angle: _cardRotation,
                  child: Stack(
                    children: [
                      _PlayerSwipeCard(
                        player: players[_currentIndex],
                        onConnect: () => _handleConnect(players[_currentIndex]),
                        onSkip: _handleSkip,
                        onMessage: () => _openChat(players[_currentIndex]),
                      ),
                      // Like indicator
                      if (_cardOffset.dx > 50)
                        Positioned(
                          top: 40,
                          left: 20,
                          child: Transform.rotate(
                            angle: -0.3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.success,
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'CONNECT',
                                style: TextStyle(
                                  color: AppColors.success,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      // Nope indicator
                      if (_cardOffset.dx < -50)
                        Positioned(
                          top: 40,
                          right: 20,
                          child: Transform.rotate(
                            angle: 0.3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColors.error,
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'SKIP',
                                style: TextStyle(
                                  color: AppColors.error,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Action buttons at bottom
        Positioned(
          bottom: 30,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Skip button
              _ActionButton(
                icon: Icons.close,
                color: AppColors.error,
                onTap: _handleSkip,
                size: 60,
              ),
              const SizedBox(width: 20),
              // Message button
              _ActionButton(
                icon: Icons.chat_bubble,
                color: Colors.blue,
                onTap: () => _openChat(players[_currentIndex]),
                size: 50,
              ),
              const SizedBox(width: 20),
              // Connect button
              _ActionButton(
                icon: Icons.favorite,
                color: AppColors.success,
                onTap: () => _handleConnect(players[_currentIndex]),
                size: 60,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openChat(UserModel player) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    chatProvider.startChat(
      participantId: player.id,
      participantName: player.name,
      participantImage: player.profileImage,
    );

    Navigator.pushNamed(context, '/chat-detail', arguments: {
      'participantId': player.id,
      'participantName': player.name,
      'participantImage': player.profileImage,
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '👤',
            style: GoogleFonts.varelaRound(fontSize: 80),
          ),
          const SizedBox(height: 16),
          Text(
            'No players nearby',
            style: GoogleFonts.varelaRound(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Try changing your location',
            style: GoogleFonts.varelaRound(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildNoMorePlayers() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, size: 80, color: AppColors.success),
          const SizedBox(height: 16),
          Text(
            '🎉 You\'ve seen everyone!',
            style: GoogleFonts.varelaRound(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for new players',
            style: GoogleFonts.varelaRound(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              setState(() => _currentIndex = 0);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text('Start Over', style: GoogleFonts.varelaRound()),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchOverlay() {
    return AnimatedBuilder(
      animation: _matchAnimationController,
      builder: (context, child) {
        return RepaintBoundary(
          child: Container(
            color: Colors.black.withValues(alpha: 0.9),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: CurvedAnimation(
                      parent: _matchAnimationController,
                      curve: Curves.elasticOut,
                    ),
                    child: const Text(
                      "🎉 IT'S A MATCH!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        final user = authProvider.currentUser;
                        return CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            user?.name.isNotEmpty == true ? user!.name[0] : 'Y',
                            style: const TextStyle(
                              fontSize: 40,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Icon(
                        Icons.favorite,
                        color: AppColors.error,
                        size: 40,
                      ),
                    ),
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.accent,
                      backgroundImage: _matchedPlayer?.profileImage != null
                          ? NetworkImage(_matchedPlayer!.profileImage!)
                          : null,
                      child: _matchedPlayer?.profileImage == null
                          ? Text(
                              _matchedPlayer?.name.isNotEmpty == true ? _matchedPlayer!.name[0] : 'P',
                              style: const TextStyle(
                                fontSize: 40,
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '🎮 You and ${_matchedPlayer?.name} want to play together!',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton(
                      onPressed: _dismissMatch,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: const Text('Keep Swiping'),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _startChatWithMatch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: const Text('Send Message'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ),
        );
      },
    );
  }
}

class _PlayerSwipeCard extends StatelessWidget {
  final UserModel player;
  final VoidCallback onConnect;
  final VoidCallback onSkip;
  final VoidCallback onMessage;

  const _PlayerSwipeCard({
    required this.player,
    required this.onConnect,
    required this.onSkip,
    required this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.8),
                      AppColors.primaryDark,
                    ],
                  ),
                ),
              ),

              // Profile image placeholder
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: MediaQuery.of(context).size.height * 0.35,
                child: Container(
                  color: Colors.white.withValues(alpha: 0.1),
                  child: player.profileImage != null
                      ? Image.network(
                          player.profileImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _buildInitials(),
                        )
                      : _buildInitials(),
                ),
              ),

              // Player info
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '👤 ${player.name}',
                                      style: GoogleFonts.varelaRound(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (player.isVerified)
                                      const Padding(
                                        padding: EdgeInsets.only(left: 8),
                                        child: Icon(
                                          Icons.verified,
                                          color: Colors.blue,
                                          size: 24,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      color: Colors.white70,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '📍 ${player.location} • 2.5 km away',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '⭐ ${player.rating.toStringAsFixed(1)}',
                                  style: GoogleFonts.varelaRound(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _InfoChip(
                            icon: Icons.sports,
                            label: '🏆 ${player.skillLevel}',
                          ),
                          const SizedBox(width: 8),
                          _InfoChip(
                            icon: Icons.emoji_events,
                            label: '🎮 ${player.gamesPlayed} games',
                          ),
                          const SizedBox(width: 8),
                          _InfoChip(
                            icon: Icons.thumb_up,
                            label: '❤️ ${player.karmaPoints} karma',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '🏆 Sports',
                        style: GoogleFonts.varelaRound(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: player.favoriteSports.take(4).toList().asMap().entries.map((entry) {
                          final sport = entry.value;
                          return Container(
                            key: ValueKey(sport),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              sport,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 80), // Space for action buttons
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitials() {
    return Center(
      child: Text(
        player.name.isNotEmpty ? player.name[0] : '?',
        style: TextStyle(
          fontSize: 80,
          fontWeight: FontWeight.bold,
          color: Colors.white.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final double size;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(icon, color: color, size: size * 0.5),
      ),
    );
  }
}
