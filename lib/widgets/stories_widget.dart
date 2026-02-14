import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:random_avatar/random_avatar.dart';
import '../models/story_model.dart';
import '../providers/social_provider.dart';
import '../core/constants/app_colors.dart';

class StoriesWidget extends StatelessWidget {
  const StoriesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SocialProvider>(
      builder: (context, socialProvider, _) {
        final stories = socialProvider.stories;
        
        return SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: stories.length + 1, // +1 for "Add Story"
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildAddStoryItem(context);
              }
              return _buildStoryItem(context, stories[index - 1]);
            },
          ),
        );
      },
    );
  }

  Widget _buildAddStoryItem(BuildContext context) {
    return GestureDetector(
      onTap: () => _showAddStorySheet(context),
      child: Container(
        width: 75,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.cardBackground,
                    border: Border.all(
                      color: AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.add,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.sports_tennis,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Your Story',
              style: GoogleFonts.varelaRound(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryItem(BuildContext context, StoryModel story) {
    final Color ringColor = _getStoryColor(story.type);
    
    return GestureDetector(
      onTap: () => _showStoryViewer(context, story),
      child: Container(
        width: 75,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    ringColor,
                    ringColor.withValues(alpha: 0.6),
                    AppColors.primary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.background,
                ),
                child: SizedBox(
                  width: 58,
                  height: 58,
                  child: ClipOval(
                    child: RandomAvatar(
                      story.userName,
                      height: 58,
                      width: 58,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  story.type.emoji,
                  style: const TextStyle(fontSize: 10),
                ),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(
                    story.userName.split(' ').first,
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStoryColor(StoryType type) {
    switch (type) {
      case StoryType.playingNow:
        return Colors.green;
      case StoryType.lookingForPlayers:
        return Colors.orange;
      case StoryType.highlight:
        return Colors.purple;
      case StoryType.achievement:
        return Colors.amber;
    }
  }

  void _showAddStorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📸 Share Your Story',
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildStoryOption(
              context,
              icon: '🎮',
              title: 'Playing Now',
              subtitle: 'Let friends know where you\'re playing',
              color: Colors.green,
              onTap: () => _createQuickStory(context, StoryType.playingNow),
            ),
            const SizedBox(height: 12),
            _buildStoryOption(
              context,
              icon: '🔍',
              title: 'Need Players',
              subtitle: 'Find players for your game',
              color: Colors.orange,
              onTap: () => _createQuickStory(context, StoryType.lookingForPlayers),
            ),
            const SizedBox(height: 12),
            _buildStoryOption(
              context,
              icon: '⭐',
              title: 'Game Highlight',
              subtitle: 'Share your best moments',
              color: Colors.purple,
              onTap: () => _createQuickStory(context, StoryType.highlight),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryOption(
    BuildContext context, {
    required String icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.varelaRound(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 16),
          ],
        ),
      ),
    );
  }

  void _createQuickStory(BuildContext context, StoryType type) {
    Navigator.pop(context);
    
    // Show quick story creation dialog
    showDialog(
      context: context,
      builder: (context) => _QuickStoryDialog(type: type),
    );
  }

  void _showStoryViewer(BuildContext context, StoryModel story) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => _StoryViewerDialog(story: story),
    );
  }
}

class _QuickStoryDialog extends StatefulWidget {
  final StoryType type;
  
  const _QuickStoryDialog({required this.type});

  @override
  State<_QuickStoryDialog> createState() => _QuickStoryDialogState();
}

class _QuickStoryDialogState extends State<_QuickStoryDialog> {
  String _selectedSport = 'Badminton';
  final _textController = TextEditingController();
  final _locationController = TextEditingController();

  final List<String> _sports = ['Badminton', 'Football', 'Cricket', 'Tennis', 'Basketball'];

  @override
  void dispose() {
    _textController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  widget.type.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.type.label,
                  style: GoogleFonts.varelaRound(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Sport selection
            Text(
              'Sport',
              style: GoogleFonts.varelaRound(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _sports.map((sport) {
                final isSelected = sport == _selectedSport;
                return ChoiceChip(
                  label: Text(sport),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedSport = sport);
                    }
                  },
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  labelStyle: GoogleFonts.varelaRound(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            
            // Location
            TextField(
              controller: _locationController,
              style: GoogleFonts.varelaRound(color: Colors.white),
              decoration: InputDecoration(
                labelText: '📍 Location (optional)',
                labelStyle: GoogleFonts.varelaRound(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Message
            TextField(
              controller: _textController,
              style: GoogleFonts.varelaRound(color: Colors.white),
              maxLines: 2,
              decoration: InputDecoration(
                labelText: '💬 Message (optional)',
                labelStyle: GoogleFonts.varelaRound(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Post button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _postStory,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '✨ Share Story',
                  style: GoogleFonts.varelaRound(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _postStory() {
    final socialProvider = context.read<SocialProvider>();
    final now = DateTime.now();
    
    final story = StoryModel(
      id: 'story_${now.millisecondsSinceEpoch}',
      userId: '1', // Current user ID
      userName: 'You',
      type: widget.type,
      sport: _selectedSport,
      location: _locationController.text.isNotEmpty ? _locationController.text : null,
      text: _textController.text.isNotEmpty 
          ? _textController.text 
          : '${widget.type.emoji} ${widget.type.label} - $_selectedSport',
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
    );
    
    socialProvider.createStory(story);
    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✨ Story shared!', style: GoogleFonts.varelaRound()),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _StoryViewerDialog extends StatelessWidget {
  final StoryModel story;
  
  const _StoryViewerDialog({required this.story});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _getStoryColor(story.type).withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: ClipOval(
                        child: RandomAvatar(story.userName, height: 50, width: 50),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.userName,
                            style: GoogleFonts.varelaRound(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            story.timeAgo,
                            style: GoogleFonts.varelaRound(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStoryColor(story.type).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(story.type.emoji),
                          const SizedBox(width: 4),
                          Text(
                            story.type.label,
                            style: GoogleFonts.varelaRound(
                              color: _getStoryColor(story.type),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Content
                if (story.sport != null) ...[
                  Text(
                    story.sport!,
                    style: GoogleFonts.varelaRound(
                      color: AppColors.primary,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (story.text != null)
                  Text(
                    story.text!,
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                    textAlign: TextAlign.center,
                  ),
                if (story.location != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on, color: AppColors.textSecondary, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        story.location!,
                        style: GoogleFonts.varelaRound(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                
                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildActionButton(
                      icon: Icons.chat_bubble_outline,
                      label: 'Message',
                      onTap: () {
                        Navigator.pop(context);
                        // Navigate to chat
                      },
                    ),
                    const SizedBox(width: 16),
                    _buildActionButton(
                      icon: Icons.share_outlined,
                      label: 'Share',
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStoryColor(StoryType type) {
    switch (type) {
      case StoryType.playingNow:
        return Colors.green;
      case StoryType.lookingForPlayers:
        return Colors.orange;
      case StoryType.highlight:
        return Colors.purple;
      case StoryType.achievement:
        return Colors.amber;
    }
  }
}
