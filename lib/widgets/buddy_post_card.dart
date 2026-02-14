import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:random_avatar/random_avatar.dart';
import '../models/buddy_post_model.dart';
import '../core/constants/app_colors.dart';

class BuddyPostCard extends StatelessWidget {
  final BuddyPostModel post;
  final VoidCallback? onTap;
  final VoidCallback? onInterested;
  final VoidCallback? onMessage;
  final bool isInterested;

  const BuddyPostCard({
    super.key,
    required this.post,
    this.onTap,
    this.onInterested,
    this.onMessage,
    this.isInterested = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.border,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Avatar
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: ClipOval(
                      child: RandomAvatar(
                        post.userName,
                        height: 48,
                        width: 48,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // User info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.userName,
                          style: GoogleFonts.varelaRound(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${post.area}, ${post.city}',
                                style: GoogleFonts.varelaRound(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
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
                  
                  // Sport badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.getSportColor(post.sport).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getSportEmoji(post.sport),
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                ],
              ),
            ),
            
            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.title,
                    style: GoogleFonts.varelaRound(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    post.description,
                    style: GoogleFonts.varelaRound(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Tags
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildTag(
                    post.genderPreference.emoji,
                    post.genderPreference.displayName,
                    _getGenderColor(post.genderPreference),
                  ),
                  _buildTag(
                    '⭐',
                    post.skillLevel,
                    AppColors.warning,
                  ),
                  _buildTag(
                    post.isFree ? '🆓' : '💰',
                    post.priceLabel,
                    post.isFree ? AppColors.success : AppColors.primary,
                  ),
                  if (post.preferredDays.isNotEmpty)
                    _buildTag(
                      '📅',
                      post.scheduleLabel,
                      AppColors.secondary,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Divider
            Container(
              height: 1,
              color: AppColors.border,
            ),
            
            // Actions
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Interested count
                  _buildStat(
                    Icons.favorite_rounded,
                    '${post.interestedCount}',
                    'interested',
                    isInterested ? AppColors.error : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 20),
                  _buildStat(
                    Icons.chat_bubble_outline_rounded,
                    '${post.commentsCount}',
                    'comments',
                    AppColors.textSecondary,
                  ),
                  const Spacer(),
                  
                  // Message button
                  InkWell(
                    onTap: onMessage,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.chat_bubble_outline, color: AppColors.primary, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Message',
                            style: GoogleFonts.varelaRound(
                              color: AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  // Interested button
                  InkWell(
                    onTap: onInterested,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isInterested 
                            ? AppColors.primary 
                            : AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isInterested ? Icons.check : Icons.favorite_outline,
                            color: isInterested ? Colors.white : AppColors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isInterested ? 'Interested' : 'I\'m In!',
                            style: GoogleFonts.varelaRound(
                              color: isInterested ? Colors.white : AppColors.primary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String emoji, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.varelaRound(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, String count, String label, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 4),
        Text(
          count,
          style: GoogleFonts.varelaRound(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.varelaRound(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Color _getGenderColor(GenderPreference pref) {
    switch (pref) {
      case GenderPreference.maleOnly:
        return Colors.blue;
      case GenderPreference.femaleOnly:
        return Colors.pink;
      case GenderPreference.all:
        return AppColors.primary;
    }
  }

  String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'badminton':
        return '🏸';
      case 'football':
        return '⚽';
      case 'cricket':
        return '🏏';
      case 'tennis':
        return '🎾';
      case 'basketball':
        return '🏀';
      case 'swimming':
        return '🏊';
      case 'table tennis':
        return '🏓';
      case 'volleyball':
        return '🏐';
      default:
        return '🎯';
    }
  }
}
