import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/chat_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/constants.dart' hide AppColors;
import '../../widgets/user_avatar.dart';

class PlayerDetailsScreen extends StatelessWidget {
  const PlayerDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = ModalRoute.of(context)?.settings.arguments as UserModel;
    final authProvider = Provider.of<AuthProvider>(context);
    final playerProvider = Provider.of<PlayerProvider>(context);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    final isConnected = playerProvider.isConnected(player.id);
    final hasPendingRequest = playerProvider.hasPendingRequest(player.id);
    final currentUser = authProvider.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar with Profile
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    // Profile Image
                    Stack(
                      children: [
                        UserAvatar(
                          name: player.name,
                          imageUrl: player.profileImage,
                          uniqueId: player.id,
                          radius: 50,
                        ),
                        if (player.isVerified)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.verified,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '👤 ${player.name}',
                      style: GoogleFonts.varelaRound(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.location_on, color: Colors.white70, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          player.location,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        player.skillLevel,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Stats
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat('⭐ Rating', player.rating.toStringAsFixed(1), Icons.star, Colors.amber),
                      _buildVerticalDivider(),
                      _buildStat('🎮 Games', player.gamesPlayed.toString(), Icons.sports, AppColors.primary),
                      _buildVerticalDivider(),
                      _buildStat('🏆 Hosted', player.gamesHosted.toString(), Icons.event, Colors.purple),
                      _buildVerticalDivider(),
                      _buildStat('❤️ Karma', player.karmaPoints.toString(), Icons.favorite, Colors.red),
                    ],
                  ),
                ),

                // Bio
                if (player.bio.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('👤 About', style: GoogleFonts.varelaRound(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        const SizedBox(height: 8),
                        Text(player.bio, style: const TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                // Sports
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('🏆 Favorite Sports', style: GoogleFonts.varelaRound(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: player.favoriteSports.map((sport) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(_getSportIcon(sport), size: 18, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Text(
                                  sport,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Member Since
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('📅 Member Since', style: GoogleFonts.varelaRound(color: AppColors.textSecondary, fontSize: 12)),
                          Text(
                            '${player.joinedDate.month}/${player.joinedDate.year}',
                            style: GoogleFonts.varelaRound(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isConnected
                      ? () {
                          chatProvider.startChat(
                            participantId: player.id,
                            participantName: player.name,
                            participantImage: player.profileImage,
                          );
                          Navigator.pushNamed(
                            context,
                            '/chat-detail',
                            arguments: {
                              'participantId': player.id,
                              'participantName': player.name,
                              'participantImage': player.profileImage,
                            },
                          );
                        }
                      : null,
                  icon: const Icon(Icons.chat),
                  label: const Text('Message'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isConnected || hasPendingRequest
                      ? null
                      : () async {
                          await playerProvider.sendConnectionRequest(
                            currentUser!.id,
                            currentUser.name,
                            currentUser.profileImage,
                            player.id,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Connection request sent!'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        },
                  icon: Icon(isConnected
                      ? Icons.check
                      : hasPendingRequest
                          ? Icons.hourglass_top
                          : Icons.person_add),
                  label: Text(isConnected
                      ? 'Connected'
                      : hasPendingRequest
                          ? 'Pending'
                          : 'Connect'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isConnected ? AppColors.success : AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon, Color color) {
    return _StatWidget(label: label, value: value, icon: icon, color: color);
  }

  Widget _buildVerticalDivider() {
    return const _VerticalDividerWidget();
  }

  IconData _getSportIcon(String sport) {
    final sportData = SportsList.sports.firstWhere(
      (s) => s['name'] == sport,
      orElse: () => {'icon': Icons.sports},
    );
    return sportData['icon'] as IconData;
  }
}

class _StatWidget extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatWidget({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.varelaRound(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(label, style: GoogleFonts.varelaRound(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}

class _VerticalDividerWidget extends StatelessWidget {
  const _VerticalDividerWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      width: 1,
      color: AppColors.divider,
    );
  }
}
