import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/game_model.dart';
import '../core/constants/app_colors.dart';

class GameCard extends StatelessWidget {
  final GameModel game;
  final VoidCallback? onTap;

  const GameCard({
    super.key,
    required this.game,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.cardBackgroundLight, AppColors.cardBackground],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with sport color
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _getSportColor(game.sport).withValues(alpha: 0.25),
                    _getSportColor(game.sport).withValues(alpha: 0.08),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _getSportColor(game.sport).withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getSportIcon(game.sport),
                      color: _getSportColor(game.sport),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.sport,
                          style: TextStyle(
                            color: _getSportColor(game.sport),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.getSkillLevelColor(game.skillLevel).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            game.skillLevel,
                            style: TextStyle(
                              color: AppColors.getSkillLevelColor(game.skillLevel),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: game.spotsLeft > 0 
                          ? (game.spotsLeft > 3 ? AppColors.success.withValues(alpha: 0.2) : AppColors.warning.withValues(alpha: 0.2))
                          : AppColors.error.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      game.spotsLeft > 0 ? '${game.spotsLeft} spots' : 'Full',
                      style: TextStyle(
                        color: game.spotsLeft > 0 
                            ? (game.spotsLeft > 3 ? AppColors.success : AppColors.warning)
                            : AppColors.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow(
                    Icons.calendar_today_rounded,
                    DateFormat('EEE, MMM d • h:mm a').format(game.dateTime),
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    Icons.location_on_rounded,
                    game.venueName,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary, width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.secondary.withValues(alpha: 0.3),
                              backgroundImage: game.hostImage != null
                                  ? NetworkImage(game.hostImage!)
                                  : null,
                              child: game.hostImage == null
                                  ? Text(
                                      game.hostName[0],
                                      style: TextStyle(
                                        color: AppColors.secondary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hosted by',
                                style: TextStyle(
                                  color: AppColors.textHint,
                                  fontSize: 10,
                                ),
                              ),
                              Text(
                                game.hostName.split(' ').first,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '₹${game.pricePerPlayer.toInt()}',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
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

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Color _getSportColor(String sport) {
    switch (sport.toLowerCase()) {
      case 'badminton': return AppColors.badminton;
      case 'football': return AppColors.football;
      case 'cricket': return AppColors.cricket;
      case 'tennis': return AppColors.tennis;
      case 'basketball': return AppColors.basketball;
      case 'swimming': return AppColors.swimming;
      case 'table tennis': return AppColors.tableTennis;
      case 'volleyball': return AppColors.volleyball;
      case 'hockey': return AppColors.hockey;
      case 'boxing': return AppColors.boxing;
      default: return AppColors.primary;
    }
  }

  IconData _getSportIcon(String sport) {
    switch (sport.toLowerCase()) {
      case 'badminton': return Icons.sports_tennis;
      case 'football': return Icons.sports_soccer;
      case 'cricket': return Icons.sports_cricket;
      case 'tennis': return Icons.sports_tennis;
      case 'basketball': return Icons.sports_basketball;
      case 'swimming': return Icons.pool;
      case 'table tennis': return Icons.sports_tennis;
      case 'volleyball': return Icons.sports_volleyball;
      case 'hockey': return Icons.sports_hockey;
      case 'boxing': return Icons.sports_mma;
      default: return Icons.sports;
    }
  }
}
