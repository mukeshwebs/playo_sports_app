import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/social_provider.dart';
import '../../providers/game_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/user_avatar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.currentUser;

          if (user == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return CustomScrollView(
            slivers: [
              // Profile Header
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                  ),
                  child: SafeArea(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Profile',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pushNamed(context, '/settings'),
                              icon: const Icon(Icons.settings, color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Avatar
                        GestureDetector(
                          onTap: () => _showImagePickerOptions(context),
                          child: UserAvatar(
                            name: user.name,
                            imageUrl: user.profileImage,
                            uniqueId: user.id,
                            radius: 50,
                            showEditButton: true,
                            onEdit: () => _showImagePickerOptions(context),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (user.isVerified)
                              const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Icon(Icons.verified, color: Colors.white, size: 24),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on, color: Colors.white70, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              user.location,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildProfileStat('Games', user.gamesPlayed.toString()),
                            _buildProfileStat('Hosted', user.gamesHosted.toString()),
                            _buildProfileStat('Karma', user.karmaPoints.toString()),
                            _buildProfileStat('Rating', user.rating.toStringAsFixed(1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Sports
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('My Sports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                              TextButton(
                                onPressed: () => Navigator.pushNamed(context, '/edit-profile'),
                                child: const Text('Edit'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: user.favoriteSports.map((sport) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  sport,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // My Buddy Posts
                    Consumer<SocialProvider>(
                      builder: (context, socialProvider, _) {
                        return _ProfileSection(
                          title: 'My Buddy Posts',
                          icon: Icons.people_alt_outlined,
                          count: socialProvider.buddyPosts.where((p) => p.userId == '1').length,
                          onTap: () => Navigator.pushNamed(context, '/buddy-posts'),
                        );
                      },
                    ),

                    // My Games
                    Consumer<GameProvider>(
                      builder: (context, gameProvider, _) {
                        return _ProfileSection(
                          title: 'My Games',
                          icon: Icons.sports,
                          count: gameProvider.myGames.length,
                          onTap: () => Navigator.pushNamed(context, '/my-games'),
                        );
                      },
                    ),

                    // Menu Items
                    _ProfileMenuItem(
                      icon: Icons.person_outline,
                      title: '✏️ Edit Profile',
                      onTap: () => Navigator.pushNamed(context, '/edit-profile'),
                    ),
                    _ProfileMenuItem(
                      icon: Icons.notifications_outlined,
                      title: '⚙️ Notifications',
                      onTap: () => Navigator.pushNamed(context, '/settings'),
                    ),
                    _ProfileMenuItem(
                      icon: Icons.payment_outlined,
                      title: '💳 Payment Methods',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Payment methods coming soon')),
                        );
                      },
                    ),
                    _ProfileMenuItem(
                      icon: Icons.help_outline,
                      title: '❓ Help & Support',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Help & Support coming soon')),
                        );
                      },
                    ),
                    _ProfileMenuItem(
                      icon: Icons.info_outline,
                      title: 'ℹ️ About Playo',
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: 'Playo',
                          applicationVersion: '1.0.0',
                          applicationLegalese: '© 2024 Playo. All rights reserved.',
                          children: [
                            const SizedBox(height: 16),
                            const Text(
                              'Playo is a sports community app that helps you find games, book venues, and connect with players.',
                            ),
                          ],
                        );
                      },
                    ),
                    _ProfileMenuItem(
                      icon: Icons.logout,
                      title: '🚪 Logout',
                      isDestructive: true,
                      onTap: () => _handleLogout(context),
                    ),

                    const SizedBox(height: 24),
                    const Text(
                      'Version 1.0.0',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.varelaRound(color: Colors.white70),
        ),
      ],
    );
  }

  void _showImagePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: AppColors.cardBackground,
      builder: (context) => Container(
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
            Text(
              '📷 Update Profile Picture',
              style: GoogleFonts.varelaRound(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt, color: Colors.blue),
              ),
              title: Text('📸 Take Photo', style: GoogleFonts.varelaRound(color: Colors.white)),
              subtitle: Text('Use your camera', style: GoogleFonts.varelaRound(color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Camera access coming soon!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.photo_library, color: Colors.purple),
              ),
              title: Text('🖼️ Choose from Gallery', style: GoogleFonts.varelaRound(color: Colors.white)),
              subtitle: Text('Select an existing photo', style: GoogleFonts.varelaRound(color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Gallery access coming soon!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.face, color: Colors.green),
              ),
              title: Text('✨ Generate Avatar', style: GoogleFonts.varelaRound(color: Colors.white)),
              subtitle: Text('Create a unique avatar', style: GoogleFonts.varelaRound(color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                // Avatar is already auto-generated
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Your avatar is automatically generated based on your name!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _LogoutDialog(),
    );
  }
}

class _LogoutDialog extends StatelessWidget {
  const _LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('🚪 Logout', style: GoogleFonts.varelaRound(color: Colors.white)),
      content: Text('Are you sure you want to logout?', style: GoogleFonts.varelaRound(color: AppColors.textSecondary)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            await authProvider.logout();
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
          child: const Text('Logout'),
        ),
      ],
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  const _ProfileSection({
    super.key,
    required this.title,
    required this.icon,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: GoogleFonts.varelaRound(color: Colors.white)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (count > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: isDestructive ? AppColors.error : AppColors.textSecondary,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDestructive ? AppColors.error : AppColors.textPrimary,
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isDestructive ? AppColors.error : AppColors.textSecondary,
        ),
      ),
    );
  }
}
