import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../models/game_model.dart';

class RateGameScreen extends StatefulWidget {
  final GameModel game;
  final List<Map<String, dynamic>> players; // [{id, name, image}]

  const RateGameScreen({
    super.key,
    required this.game,
    required this.players,
  });

  @override
  State<RateGameScreen> createState() => _RateGameScreenState();
}

class _RateGameScreenState extends State<RateGameScreen> {
  int _currentStep = 0;
  final Map<String, double> _playerRatings = {};
  final Map<String, String> _playerComments = {};
  double _venueRating = 0;
  String _venueComment = '';
  final Map<String, double> _venueAspects = {
    'surface': 0,
    'cleanliness': 0,
    'amenities': 0,
    'value': 0,
  };

  @override
  void initState() {
    super.initState();
    // Initialize ratings for all players
    for (final player in widget.players) {
      _playerRatings[player['id']] = 0;
      _playerComments[player['id']] = '';
    }
  }

  void _submitRatings() {
    // TODO: Submit ratings to Firebase
    // For now, just show success and pop
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text('🎉', style: const TextStyle(fontSize: 40)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Thanks for rating!',
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your feedback helps improve the community',
              style: GoogleFonts.varelaRound(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Go back to previous screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  'Done',
                  style: GoogleFonts.varelaRound(
                    color: Colors.black,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '⭐ Rate Your Game',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressIndicator(),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _currentStep == 0 ? _buildPlayerRatings() : _buildVenueRating(),
            ),
          ),
          // Bottom buttons
          _buildBottomButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '👥 Rate Players',
                  style: GoogleFonts.varelaRound(
                    color: _currentStep == 0 ? AppColors.primary : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: _currentStep >= 1 ? AppColors.primary : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '🏟️ Rate Venue',
                  style: GoogleFonts.varelaRound(
                    color: _currentStep >= 1 ? AppColors.primary : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerRatings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How was playing with them?',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Rate the players you played with (optional)',
          style: GoogleFonts.varelaRound(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),
        ...widget.players.map((player) => _buildPlayerRatingCard(player)),
      ],
    );
  }

  Widget _buildPlayerRatingCard(Map<String, dynamic> player) {
    final playerId = player['id'] as String;
    final playerName = player['name'] as String;
    final currentRating = _playerRatings[playerId] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.secondary.withValues(alpha: 0.2),
                child: Text(
                  playerName.isNotEmpty ? playerName[0].toUpperCase() : '?',
                  style: GoogleFonts.varelaRound(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playerName,
                      style: GoogleFonts.varelaRound(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentRating > 0 ? '${currentRating.toInt()} star${currentRating > 1 ? "s" : ""}' : 'Tap to rate',
                      style: GoogleFonts.varelaRound(
                        color: currentRating > 0 ? AppColors.primary : AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Star rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starValue = index + 1;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _playerRatings[playerId] = starValue.toDouble();
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    starValue <= currentRating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: starValue <= currentRating ? Colors.amber : AppColors.textSecondary,
                    size: 36,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildVenueRating() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How was the venue?',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.game.venueName,
          style: GoogleFonts.varelaRound(
            color: AppColors.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 24),

        // Overall venue rating
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Text(
                '🏟️',
                style: const TextStyle(fontSize: 48),
              ),
              const SizedBox(height: 12),
              Text(
                'Overall Rating',
                style: GoogleFonts.varelaRound(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starValue = index + 1;
                  return GestureDetector(
                    onTap: () => setState(() => _venueRating = starValue.toDouble()),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        starValue <= _venueRating ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: starValue <= _venueRating ? Colors.amber : AppColors.textSecondary,
                        size: 40,
                      ),
                    ),
                  );
                }),
              ),
              if (_venueRating > 0) ...[
                const SizedBox(height: 12),
                Text(
                  _getRatingText(_venueRating),
                  style: GoogleFonts.varelaRound(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Aspect ratings
        Text(
          'Rate specific aspects (optional)',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _buildAspectRating('🏃 Surface Quality', 'surface'),
        _buildAspectRating('🧹 Cleanliness', 'cleanliness'),
        _buildAspectRating('🚿 Amenities', 'amenities'),
        _buildAspectRating('💰 Value for Money', 'value'),

        const SizedBox(height: 20),

        // Comment
        Text(
          '💬 Add a comment (optional)',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          maxLines: 3,
          style: GoogleFonts.varelaRound(color: Colors.white),
          onChanged: (v) => _venueComment = v,
          decoration: InputDecoration(
            hintText: 'Share your experience...',
            hintStyle: GoogleFonts.varelaRound(color: AppColors.textSecondary),
            filled: true,
            fillColor: AppColors.cardBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Save to favorites
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.bookmark_outline, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Save this venue to favorites?',
                  style: GoogleFonts.varelaRound(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch(
                value: false,
                onChanged: (v) {},
                activeColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAspectRating(String label, String key) {
    final rating = _venueAspects[key] ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
          Row(
            children: List.generate(5, (index) {
              final starValue = index + 1;
              return GestureDetector(
                onTap: () => setState(() => _venueAspects[key] = starValue.toDouble()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Icon(
                    starValue <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: starValue <= rating ? Colors.amber : AppColors.textSecondary,
                    size: 22,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  String _getRatingText(double rating) {
    if (rating >= 5) return 'Excellent! 🎉';
    if (rating >= 4) return 'Great 👍';
    if (rating >= 3) return 'Good 👌';
    if (rating >= 2) return 'Fair 😐';
    return 'Poor 😞';
  }

  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // Skip button
          TextButton(
            onPressed: () {
              if (_currentStep == 0) {
                setState(() => _currentStep = 1);
              } else {
                _submitRatings();
              }
            },
            child: Text(
              'Skip',
              style: GoogleFonts.varelaRound(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                if (_currentStep == 0) {
                  setState(() => _currentStep = 1);
                } else {
                  _submitRatings();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                _currentStep == 0 ? 'Next: Rate Venue' : 'Submit Ratings',
                style: GoogleFonts.varelaRound(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
