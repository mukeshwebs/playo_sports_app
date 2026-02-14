import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/game_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/constants.dart' hide AppColors;
import '../../widgets/game_card.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  String _selectedSport = 'All';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '🎮 Games',
          style: GoogleFonts.varelaRound(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: const [
          _CreateGameButton(),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter
          RepaintBoundary(
            child: Container(
              color: AppColors.background,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    onChanged: (value) {
                      Provider.of<GameProvider>(context, listen: false).searchGames(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search games...',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                      prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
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
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Sports Filter
          RepaintBoundary(
            child: Container(
              height: 50,
              color: AppColors.cardBackground,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: SportsList.sports.length + 1,
                itemBuilder: (context, index) {
                  final sport = index == 0 ? 'All' : SportsList.sports[index - 1]['name'] as String;
                  return _buildFilterChip(sport);
                },
              ),
            ),
          ),
          // Games List
          Expanded(
            child: Consumer<GameProvider>(
              builder: (context, gameProvider, _) {
                if (gameProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final games = gameProvider.games;

                if (games.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sports, size: 64, color: AppColors.textSecondary),
                        const SizedBox(height: 16),
                        Text(
                          'No games found',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, '/create-game'),
                          child: const Text('Create a Game'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GameCard(
                        key: ValueKey(game.id),
                        game: game,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/game-details',
                            arguments: game,
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String sport) {
    final isSelected = _selectedSport == sport;
    final sportEmoji = _getSportEmoji(sport);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text('$sportEmoji $sport'),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedSport = sport);
          Provider.of<GameProvider>(context, listen: false).filterBySport(sport);
        },
        selectedColor: AppColors.primary,
        checkmarkColor: Colors.white,
        labelStyle: GoogleFonts.varelaRound(
          color: isSelected ? AppColors.onPrimary : Colors.white,
          fontWeight: FontWeight.w500,
        ),
        backgroundColor: AppColors.cardBackground,
        side: BorderSide(color: AppColors.border),
      ),
    );
  }

  static String _getSportEmoji(String sport) {
    switch (sport.toLowerCase()) {
      case 'all':
        return '⚽';
      case 'cricket':
        return '🏏';
      case 'badminton':
        return '🏸';
      case 'football':
        return '⚽';
      case 'basketball':
        return '🏀';
      case 'tennis':
        return '🎾';
      case 'swimming':
        return '🏊';
      case 'volleyball':
        return '🏐';
      case 'hockey':
        return '🏑';
      case 'table tennis':
        return '🏓';
      default:
        return '🎮';
    }
  }
}

class _CreateGameButton extends StatelessWidget {
  const _CreateGameButton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, '/create-game'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, color: Colors.black, size: 18),
              const SizedBox(width: 4),
              Text(
                'Create',
                style: GoogleFonts.varelaRound(
                  color: Colors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
