import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/social_provider.dart';
import '../../models/user_model.dart';
import '../../models/game_model.dart';
import '../../models/buddy_post_model.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/stories_widget.dart';
import '../social/sport_detail_screen.dart';

/// Home screen focused on finding sports people nearby
class DiscoverHomeScreen extends StatefulWidget {
  const DiscoverHomeScreen({super.key});

  @override
  State<DiscoverHomeScreen> createState() => _DiscoverHomeScreenState();
}

class _DiscoverHomeScreenState extends State<DiscoverHomeScreen> {
  bool _isLoading = true;
  late PageController _heroPageController;
  int _currentHeroPage = 0;
  Timer? _autoScrollTimer;

  // Hero carousel items (removed venues)
  static const List<Map<String, dynamic>> _heroItems = [
    {
      'emoji': '🤝',
      'title': 'Find Buddies',
      'subtitle': 'Connect with sports partners near you',
      'color': Color(0xFF00D9FF),
      'action': '/players',
    },
    {
      'emoji': '🎮',
      'title': 'Join Games',
      'subtitle': 'Jump into live matches happening now',
      'color': Color(0xFFA855F7),
      'action': '/games',
    },
    {
      'emoji': '📸',
      'title': 'Share Moments',
      'subtitle': 'Post your sports experiences & achievements',
      'color': Color(0xFFFF9F43),
      'action': '/stories',
    },
  ];

  // Sports data
  static const List<Map<String, dynamic>> _sports = [
    {'name': 'Cricket', 'emoji': '🏏', 'color': Color(0xFFFF9F43)},
    {'name': 'Football', 'emoji': '⚽', 'color': Color(0xFF10B981)},
    {'name': 'Badminton', 'emoji': '🏸', 'color': Color(0xFF00D9FF)},
    {'name': 'Basketball', 'emoji': '🏀', 'color': Color(0xFFFF6B6B)},
    {'name': 'Tennis', 'emoji': '🎾', 'color': Color(0xFFFF6B9D)},
    {'name': 'Swimming', 'emoji': '🏊', 'color': Color(0xFF06B6D4)},
  ];

  @override
  void initState() {
    super.initState();
    _heroPageController = PageController(viewportFraction: 0.88);
    _startAutoScroll();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_heroPageController.hasClients) {
        final nextPage = (_currentHeroPage + 1) % _heroItems.length;
        _heroPageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _heroPageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    
    await Future.wait([
      if (playerProvider.allPlayers.isEmpty) playerProvider.loadPlayers(),
      if (gameProvider.games.isEmpty) gameProvider.loadGames(),
    ]);
    
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('⚡', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              CircularProgressIndicator(color: AppColors.primary),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: AppColors.primary,
          backgroundColor: AppColors.cardBackground,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              const SliverToBoxAdapter(child: StoriesWidget()),
              SliverToBoxAdapter(child: _buildHeroCarousel()),
              SliverToBoxAdapter(child: _buildPageIndicator()),
              SliverToBoxAdapter(child: _buildSportsSection()),
              SliverToBoxAdapter(child: _buildPeopleNearby()),
              SliverToBoxAdapter(child: _buildBuddyPostsSection()),
              SliverToBoxAdapter(child: _buildLiveGames()),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<LocationProvider>(
      builder: (context, locationProvider, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showLocationPicker(locationProvider),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.location_on, color: AppColors.primary, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Location',
                            style: GoogleFonts.varelaRound(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                locationProvider.locationDisplay,
                                style: GoogleFonts.varelaRound(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Icon(Icons.keyboard_arrow_down, color: AppColors.primary, size: 20),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              _buildHeaderIcon(
                icon: Icons.search_rounded,
                onTap: () => Navigator.pushNamed(context, '/players'),
              ),
              const SizedBox(width: 10),
              Consumer<PlayerProvider>(
                builder: (context, playerProvider, _) {
                  final pendingCount = playerProvider.pendingRequestsCount;
                  return _buildHeaderIcon(
                    icon: Icons.notifications_outlined,
                    badge: pendingCount,
                    onTap: () => Navigator.pushNamed(context, '/notifications'),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderIcon({required IconData icon, int badge = 0, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Stack(
          children: [
            Center(child: Icon(icon, color: Colors.white, size: 20)),
            if (badge > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$badge',
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCarousel() {
    return SizedBox(
      height: 115,
      child: PageView.builder(
        controller: _heroPageController,
        onPageChanged: (index) => setState(() => _currentHeroPage = index),
        itemCount: _heroItems.length,
        itemBuilder: (context, index) {
          final item = _heroItems[index];
          return _buildHeroCard(item);
        },
      ),
    );
  }

  Widget _buildHeroCard(Map<String, dynamic> item) {
    final color = item['color'] as Color;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, item['action'] as String),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.25), color.withValues(alpha: 0.08)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 16,
              top: 12,
              child: Text(item['emoji'] as String, style: const TextStyle(fontSize: 44)),
            ),
            Positioned(
              left: 16,
              top: 12,
              bottom: 12,
              right: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item['title'] as String,
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item['subtitle'] as String,
                    style: GoogleFonts.varelaRound(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.arrow_forward_rounded, color: Colors.black, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(_heroItems.length, (index) {
          final isActive = index == _currentHeroPage;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: isActive ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSportsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text(
            '🏆 Popular Sports',
            style: GoogleFonts.varelaRound(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: _sports.length,
            itemBuilder: (context, index) {
              final sport = _sports[index];
              return _buildSportChip(sport);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSportChip(Map<String, dynamic> sport) {
    final color = sport['color'] as Color;
    final name = sport['name'] as String;
    final emoji = sport['emoji'] as String;
    
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SportDetailScreen(
            sport: name,
            emoji: emoji,
            color: color,
          ),
        ),
      ),
      child: Container(
        width: 75,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 6),
            Text(
              name,
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBuddyPostsSection() {
    return Consumer<SocialProvider>(
      builder: (context, provider, _) {
        final posts = provider.buddyPosts.take(3).toList();
        if (posts.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '🔍 Looking for Buddies',
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/buddy-posts'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'See All',
                        style: GoogleFonts.varelaRound(
                          color: AppColors.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: posts.map((post) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildCompactBuddyCard(post),
                )).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCompactBuddyCard(BuddyPostModel post) {
    final sportColor = _getSportColor(post.sport);
    final sportEmoji = _getSportEmoji(post.sport);
    
    return GestureDetector(
      onTap: () => _showBuddyPostDetails(post),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: sportColor.withValues(alpha: 0.2), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: sportColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(sportEmoji, style: const TextStyle(fontSize: 24))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${post.userName} • ${post.sport}',
                        style: GoogleFonts.varelaRound(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: post.genderPreference == GenderPreference.all
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : post.genderPreference == GenderPreference.maleOnly
                                  ? Colors.blue.withValues(alpha: 0.15)
                                  : Colors.pink.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          post.genderPreference.emoji,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                      if (!post.isFree) ...[
                        const SizedBox(width: 4),
                        Text(
                          '₹${post.pricePerSession}',
                          style: GoogleFonts.varelaRound(
                            color: AppColors.success,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: AppColors.textHint, size: 14),
          ],
        ),
      ),
    );
  }

  void _showBuddyPostDetails(BuddyPostModel post) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Header
              Row(
                children: [
                  UserAvatar(
                    name: post.userName,
                    imageUrl: post.userImage,
                    uniqueId: post.id,
                    radius: 28,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.userName,
                          style: GoogleFonts.varelaRound(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '📍 ${post.location} • ${post.skillLevel}',
                          style: GoogleFonts.varelaRound(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Title
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getSportColor(post.sport).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _getSportColor(post.sport).withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(_getSportEmoji(post.sport), style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            post.title,
                            style: GoogleFonts.varelaRound(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      post.description,
                      style: GoogleFonts.varelaRound(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Tags
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildTag(post.genderPreference.displayName, post.genderPreference.emoji),
                  _buildTag(post.skillLevel, '⭐'),
                  _buildTag(post.isFree ? 'Free' : '₹${post.pricePerSession}/session', 
                    post.isFree ? '🆓' : '💰'),
                ],
              ),
              const SizedBox(height: 16),
              // Preferred times
              Text(
                '🗓️ Preferred Days',
                style: GoogleFonts.varelaRound(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: post.preferredDays.map((day) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    day,
                    style: GoogleFonts.varelaRound(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                '🕐 ${post.preferredTime}',
                style: GoogleFonts.varelaRound(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        // Show interest
                        final socialProvider = Provider.of<SocialProvider>(context, listen: false);
                        socialProvider.showInterest(post.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Interest shown! ${post.userName} will be notified'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Text('👋'),
                      label: Text('Show Interest', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
                        await chatProvider.startChat(
                          participantId: post.userId,
                          participantName: post.userName,
                          participantImage: post.userImage,
                        );
                        if (context.mounted) {
                          Navigator.pushNamed(context, '/chats');
                        }
                      },
                      icon: const Text('💬'),
                      label: Text('Message', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String text, String emoji) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.varelaRound(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeopleNearby() {
    return Consumer<PlayerProvider>(
      builder: (context, provider, _) {
        final players = provider.players.take(10).toList();
        if (players.isEmpty) return const SizedBox.shrink();

        // Split: first 6 for horizontal online strip, rest for vertical cards
        final onlinePlayers = players.take(6).toList();
        final nearbyPlayers = players.skip(2).take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Online Now - Horizontal compact strip
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.success.withValues(alpha: 0.6),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Online Nearby',
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${onlinePlayers.length} active',
                    style: GoogleFonts.varelaRound(
                      color: AppColors.success,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Horizontal online avatars
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: onlinePlayers.length,
                itemBuilder: (context, index) => _buildOnlineAvatarChip(onlinePlayers[index]),
              ),
            ),
            
            // People Nearby - Vertical detailed cards
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '👥 Sports Buddies Nearby',
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/players'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'See All',
                        style: GoogleFonts.varelaRound(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Vertical cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: nearbyPlayers.map((player) => _buildNearbyPlayerCard(player)).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOnlineAvatarChip(UserModel player) {
    return GestureDetector(
      onTap: () => _showConnectSheet(player),
      child: Container(
        width: 72,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.success, AppColors.primary],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: UserAvatar(
                    name: player.name,
                    imageUrl: player.profileImage,
                    uniqueId: player.id,
                    radius: 26,
                  ),
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.background, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              player.name.split(' ').first,
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbyPlayerCard(UserModel player) {
    final areas = ['Koramangala', 'Indiranagar', 'HSR Layout', 'Whitefield', 'JP Nagar'];
    final randomArea = areas[player.name.length % areas.length];
    final distance = ((player.name.length * 0.3) + 0.5).toStringAsFixed(1);
    
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/player-details', arguments: player),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: UserAvatar(
                    name: player.name,
                    imageUrl: player.profileImage,
                    uniqueId: player.id,
                    radius: 28,
                  ),
                ),
                if (player.isVerified)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        shape: BoxShape.circle,
                      ),
                      child: const Text('✓', style: TextStyle(fontSize: 10)),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          player.name,
                          style: GoogleFonts.varelaRound(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('⭐', style: TextStyle(fontSize: 10)),
                            const SizedBox(width: 2),
                            Text(
                              player.rating.toStringAsFixed(1),
                              style: GoogleFonts.varelaRound(
                                color: AppColors.success,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Location & Distance
                  Row(
                    children: [
                      const Text('📍', style: TextStyle(fontSize: 11)),
                      const SizedBox(width: 4),
                      Text(
                        '$randomArea • ${distance}km away',
                        style: GoogleFonts.varelaRound(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Sports tags
                  if (player.favoriteSports.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: player.favoriteSports.take(3).map((sport) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${_getSportEmoji(sport)} $sport',
                          style: GoogleFonts.varelaRound(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )).toList(),
                    ),
                ],
              ),
            ),
            // Connect button
            Column(
              children: [
                GestureDetector(
                  onTap: () => _showConnectSheet(player),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('💬', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Connect',
                  style: GoogleFonts.varelaRound(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveGames() {
    return Consumer<GameProvider>(
      builder: (context, provider, _) {
        final games = provider.games.take(5).toList();
        if (games.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '🎮 Live Games',
                        style: GoogleFonts.varelaRound(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/games'),
                    child: Text(
                      'View All',
                      style: GoogleFonts.varelaRound(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 125,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const BouncingScrollPhysics(),
                itemCount: games.length,
                itemBuilder: (context, index) => _buildCompactGameCard(games[index]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCompactGameCard(GameModel game) {
    final sportColor = _getSportColor(game.sport);
    final sportEmoji = _getSportEmoji(game.sport);
    
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/game-details', arguments: game),
      child: Container(
        width: 240,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: sportColor.withValues(alpha: 0.2), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: sportColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(sportEmoji, style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    game.title,
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${game.sport} • ${game.skillLevel}',
                    style: GoogleFonts.varelaRound(
                      color: sportColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text('🕐 ${game.dateTime.hour}:${game.dateTime.minute.toString().padLeft(2, '0')}',
                        style: GoogleFonts.varelaRound(color: AppColors.textSecondary, fontSize: 11),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: game.spotsLeft > 3 
                              ? AppColors.success.withValues(alpha: 0.15) 
                              : AppColors.accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${game.spotsLeft} spots',
                          style: GoogleFonts.varelaRound(
                            color: game.spotsLeft > 3 ? AppColors.success : AppColors.accent,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper methods
  String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'cricket': return '🏏';
      case 'football': return '⚽';
      case 'badminton': return '🏸';
      case 'basketball': return '🏀';
      case 'tennis': return '🎾';
      case 'swimming': return '🏊';
      case 'table tennis': return '🏓';
      case 'volleyball': return '🏐';
      default: return '🎯';
    }
  }

  Color _getSportColor(String sport) {
    switch (sport.toLowerCase()) {
      case 'badminton': return AppColors.badminton;
      case 'football': return AppColors.football;
      case 'cricket': return AppColors.cricket;
      case 'tennis': return AppColors.tennis;
      case 'basketball': return AppColors.basketball;
      case 'swimming': return AppColors.swimming;
      default: return AppColors.primary;
    }
  }

  void _showLocationPicker(LocationProvider locationProvider) {
    final cities = ['Bangalore', 'Mumbai', 'Delhi', 'Chennai', 'Hyderabad', 'Pune', 'Kolkata'];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '📍 Select Your City',
              style: GoogleFonts.varelaRound(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: cities.map((city) {
                final isSelected = locationProvider.selectedCity == city;
                return GestureDetector(
                  onTap: () {
                    locationProvider.setCity(city);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      city,
                      style: GoogleFonts.varelaRound(
                        color: isSelected ? Colors.black : Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showConnectSheet(UserModel player) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.secondary.withValues(alpha: 0.2),
              child: Text(
                player.name.isNotEmpty ? player.name[0] : '?',
                style: GoogleFonts.varelaRound(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              player.name,
              style: GoogleFonts.varelaRound(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '📍 ${player.location}  •  ⭐ ${player.rating.toStringAsFixed(1)}',
              style: GoogleFonts.varelaRound(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/player-details', arguments: player);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('👤 Profile', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
                      await chatProvider.startChat(
                        participantId: player.id,
                        participantName: player.name,
                        participantImage: player.profileImage,
                      );
                      if (context.mounted) {
                        Navigator.pushNamed(context, '/chats');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('💬 Connect', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
