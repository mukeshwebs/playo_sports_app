import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../core/constants/app_colors.dart';
import 'user_avatar.dart';

class PlayerCard extends StatelessWidget {
  final UserModel player;
  final VoidCallback? onTap;
  final VoidCallback? onConnect;
  final bool isConnected;
  final bool hasPendingRequest;

  const PlayerCard({
    super.key,
    required this.player,
    this.onTap,
    this.onConnect,
    this.isConnected = false,
    this.hasPendingRequest = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Profile Image with Avatar
                Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: UserAvatar(
                        name: player.name,
                        imageUrl: player.profileImage,
                        uniqueId: player.id,
                        radius: 30,
                      ),
                    ),
                    if (player.isVerified)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.verified,
                            color: AppColors.primary,
                            size: 16,
                          ),
                        ),
                      ),
                    // Online indicator
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.cardBackground, width: 2),
                        ),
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
                      Text(
                        player.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_rounded, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              player.location,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _getSkillColor(player.skillLevel).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              player.skillLevel,
                              style: TextStyle(
                                fontSize: 10,
                                color: _getSkillColor(player.skillLevel),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.star_rounded, color: AppColors.warning, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            '${player.rating}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.sports_rounded, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 2),
                          Text(
                            '${player.gamesPlayed}',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Connect Button
                SizedBox(
                  width: 90,
                  child: ElevatedButton(
                    onPressed: isConnected || hasPendingRequest ? null : onConnect,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isConnected
                          ? AppColors.success
                          : hasPendingRequest
                              ? AppColors.cardBackgroundLight
                              : AppColors.primary,
                      foregroundColor: isConnected || hasPendingRequest
                          ? Colors.white
                          : AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      minimumSize: const Size(80, 40),
                    ),
                    child: Text(
                      isConnected
                          ? 'Connected'
                          : hasPendingRequest
                              ? 'Pending'
                              : 'Connect',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Sports
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: player.favoriteSports.take(4).map((sport) {
                final sportColor = AppColors.getSportColor(sport);
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: sportColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: sportColor.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    sport,
                    style: TextStyle(
                      fontSize: 12,
                      color: sportColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
            if (player.bio.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                player.bio,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getSkillColor(String level) {
    switch (level) {
      case 'Beginner':
        return AppColors.beginner;
      case 'Intermediate':
        return AppColors.intermediate;
      case 'Advanced':
        return AppColors.advanced;
      case 'Professional':
        return AppColors.professional;
      default:
        return AppColors.textSecondary;
    }
  }
}
