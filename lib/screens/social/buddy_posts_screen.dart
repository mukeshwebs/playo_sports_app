import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/social_provider.dart';
import '../../providers/chat_provider.dart';
import '../../models/buddy_post_model.dart';
import '../../widgets/user_avatar.dart';
import 'create_buddy_post_screen.dart';

/// Screen to browse all buddy posts
class BuddyPostsScreen extends StatefulWidget {
  const BuddyPostsScreen({super.key});

  @override
  State<BuddyPostsScreen> createState() => _BuddyPostsScreenState();
}

class _BuddyPostsScreenState extends State<BuddyPostsScreen> {
  String _selectedSport = 'All';
  GenderPreference? _selectedGender;
  
  final List<String> _sports = ['All', 'Cricket', 'Football', 'Badminton', 'Basketball', 'Tennis', 'Swimming'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '🔍 Find Sports Buddies',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, color: AppColors.primary),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSportFilter(),
          Expanded(
            child: Consumer<SocialProvider>(
              builder: (context, provider, _) {
                var posts = provider.buddyPosts;
                
                // Apply sport filter
                if (_selectedSport != 'All') {
                  posts = posts.where((p) => p.sport == _selectedSport).toList();
                }
                
                // Apply gender filter
                if (_selectedGender != null) {
                  posts = posts.where((p) => p.genderPreference == _selectedGender || 
                    p.genderPreference == GenderPreference.all).toList();
                }
                
                if (posts.isEmpty) {
                  return _buildEmptyState();
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length,
                  itemBuilder: (context, index) => _buildBuddyPostCard(posts[index]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateBuddyPostScreen()),
        ),
        icon: const Text('📝', style: TextStyle(fontSize: 18)),
        label: Text(
          'Post Request',
          style: GoogleFonts.varelaRound(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  Widget _buildSportFilter() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        height: 36,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _sports.length,
          itemBuilder: (context, index) {
            final sport = _sports[index];
            final isSelected = sport == _selectedSport;
            return GestureDetector(
              onTap: () => setState(() => _selectedSport = sport),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Center(
                  child: Text(
                    sport == 'All' ? '🎯 All' : '${_getSportEmoji(sport)} $sport',
                    style: GoogleFonts.varelaRound(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            'No buddy requests found',
            style: GoogleFonts.varelaRound(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first to post a request!',
            style: GoogleFonts.varelaRound(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBuddyPostCard(BuddyPostModel post) {
    final sportColor = _getSportColor(post.sport);
    
    return GestureDetector(
      onTap: () => _showPostDetails(post),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: sportColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                UserAvatar(
                  name: post.userName,
                  imageUrl: post.userImage,
                  uniqueId: post.id,
                  radius: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.userName,
                        style: GoogleFonts.varelaRound(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '📍 ${post.location} • ${_getTimeAgo(post.createdAt)}',
                        style: GoogleFonts.varelaRound(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: sportColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_getSportEmoji(post.sport), style: const TextStyle(fontSize: 20)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Title
            Text(
              post.title,
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              post.description,
              style: GoogleFonts.varelaRound(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),
            // Tags
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTag(post.sport, sportColor),
                _buildTag(post.skillLevel, AppColors.primary),
                _buildTag(post.genderPreference.displayName, 
                  post.genderPreference == GenderPreference.maleOnly 
                    ? Colors.blue 
                    : post.genderPreference == GenderPreference.femaleOnly 
                      ? Colors.pink 
                      : AppColors.secondary),
                if (!post.isFree) _buildTag('₹${post.pricePerSession}', AppColors.success),
              ],
            ),
            const SizedBox(height: 14),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      final provider = Provider.of<SocialProvider>(context, listen: false);
                      provider.showInterest(post.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('👋 Interest shown to ${post.userName}!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      side: BorderSide(color: sportColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('👋'),
                        const SizedBox(width: 6),
                        Text(
                          'Interested (${post.interestedUserIds.length})',
                          style: GoogleFonts.varelaRound(
                            color: sportColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: sportColor,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('💬'),
                        const SizedBox(width: 6),
                        Text(
                          'Message',
                          style: GoogleFonts.varelaRound(
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.varelaRound(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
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
                '🎯 Filter Buddy Posts',
                style: GoogleFonts.varelaRound(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Gender Preference',
                style: GoogleFonts.varelaRound(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip(
                    '👥 All',
                    _selectedGender == null,
                    () => setModalState(() => _selectedGender = null),
                  ),
                  _buildFilterChip(
                    '👨 Male Only',
                    _selectedGender == GenderPreference.maleOnly,
                    () => setModalState(() => _selectedGender = GenderPreference.maleOnly),
                  ),
                  _buildFilterChip(
                    '👩 Female Only',
                    _selectedGender == GenderPreference.femaleOnly,
                    () => setModalState(() => _selectedGender = GenderPreference.femaleOnly),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setModalState(() => _selectedGender = null);
                        setState(() => _selectedGender = null);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Clear', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {});
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Apply', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.varelaRound(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  void _showPostDetails(BuddyPostModel post) {
    // Navigate to detailed view
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuddyPostDetailScreen(post: post),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'cricket': return '🏏';
      case 'football': return '⚽';
      case 'badminton': return '🏸';
      case 'basketball': return '🏀';
      case 'tennis': return '🎾';
      case 'swimming': return '🏊';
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
}

/// Detailed view of a buddy post
class BuddyPostDetailScreen extends StatelessWidget {
  final BuddyPostModel post;
  
  const BuddyPostDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    final sportColor = _getSportColor(post.sport);
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Buddy Request',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  UserAvatar(
                    name: post.userName,
                    imageUrl: post.userImage,
                    uniqueId: post.id,
                    radius: 32,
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
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              post.location,
                              style: GoogleFonts.varelaRound(
                                color: AppColors.textSecondary,
                                fontSize: 13,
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
            const SizedBox(height: 20),
            // Sport badge
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    sportColor.withValues(alpha: 0.2),
                    sportColor.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: sportColor.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(_getSportEmoji(post.sport), style: const TextStyle(fontSize: 40)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.title,
                              style: GoogleFonts.varelaRound(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${post.sport} • ${post.skillLevel}',
                              style: GoogleFonts.varelaRound(
                                color: sportColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    post.description,
                    style: GoogleFonts.varelaRound(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Details
            _buildDetailSection('🎯 Preferences', [
              _buildDetailRow('Gender', post.genderPreference.displayName),
              _buildDetailRow('Skill Level', post.skillLevel),
              _buildDetailRow('Pricing', post.isFree ? 'Free' : '₹${post.pricePerSession}/session'),
            ]),
            const SizedBox(height: 16),
            _buildDetailSection('🗓️ Availability', [
              _buildDetailRow('Days', post.preferredDays.join(', ')),
              _buildDetailRow('Time', post.preferredTime),
            ]),
            const SizedBox(height: 16),
            // Interested users
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('👋', style: TextStyle(fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${post.interestedUserIds.length} people interested',
                          style: GoogleFonts.varelaRound(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Show interest to connect',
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
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    final provider = Provider.of<SocialProvider>(context, listen: false);
                    provider.showInterest(post.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('👋 Interest shown to ${post.userName}!'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Text('👋'),
                  label: Text('Show Interest', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: sportColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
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
                    backgroundColor: sportColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.varelaRound(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.varelaRound(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.varelaRound(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'cricket': return '🏏';
      case 'football': return '⚽';
      case 'badminton': return '🏸';
      case 'basketball': return '🏀';
      case 'tennis': return '🎾';
      case 'swimming': return '🏊';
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
}
