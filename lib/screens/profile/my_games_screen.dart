import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/game_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/game_model.dart';

class MyGamesScreen extends StatelessWidget {
  const MyGamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('🎮 My Games', style: GoogleFonts.varelaRound(fontSize: 20, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(child: Text('📝 Joined', style: GoogleFonts.varelaRound())),
              Tab(child: Text('🏟️ Hosted', style: GoogleFonts.varelaRound())),
              Tab(child: Text('✅ Past', style: GoogleFonts.varelaRound())),
            ],
          ),
        ),
        body: Consumer2<GameProvider, AuthProvider>(
          builder: (context, gameProvider, authProvider, _) {
            final userId = authProvider.currentUser?.id ?? '';
            final allGames = gameProvider.games;
            final now = DateTime.now();

            // Games I joined (not hosted by me)
            final joinedGames = allGames
                .where((g) =>
                    g.playerIds.contains(userId) &&
                    g.hostId != userId &&
                    g.dateTime.isAfter(now))
                .toList();

            // Games I hosted
            final hostedGames = allGames
                .where((g) => g.hostId == userId && g.dateTime.isAfter(now))
                .toList();

            // Past games
            final pastGames = allGames
                .where((g) =>
                    (g.playerIds.contains(userId) || g.hostId == userId) &&
                    g.dateTime.isBefore(now))
                .toList();

            return TabBarView(
              children: [
                _GamesList(
                  games: joinedGames,
                  emptyMessage: 'No upcoming games',
                  emptyIcon: Icons.sports,
                  isHostView: false,
                ),
                _GamesList(
                  games: hostedGames,
                  emptyMessage: 'You haven\'t hosted any games',
                  emptyIcon: Icons.event,
                  isHostView: true,
                ),
                _GamesList(
                  games: pastGames,
                  emptyMessage: 'No past games',
                  emptyIcon: Icons.history,
                  isHostView: false,
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.pushNamed(context, '/create-game'),
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add),
          label: Text('🎮 Create Game', style: GoogleFonts.varelaRound(fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}

class _GamesList extends StatelessWidget {
  final List<GameModel> games;
  final String emptyMessage;
  final IconData emptyIcon;
  final bool isHostView;

  const _GamesList({
    super.key,
    required this.games,
    required this.emptyMessage,
    required this.emptyIcon,
    required this.isHostView,
  });

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: GoogleFonts.varelaRound(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            if (!isHostView)
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/games'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Find Games'),
              )
            else
              ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/create-game'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Host a Game'),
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
        return _GameCard(
          key: ValueKey(game.id),
          game: game,
          isHostView: isHostView,
        );
      },
    );
  }
}

class _GameCard extends StatelessWidget {
  final GameModel game;
  final bool isHostView;

  const _GameCard({
    super.key,
    required this.game,
    required this.isHostView,
  });

  Color _getSportColor() {
    final sportColors = {
      'Football': Colors.green,
      'Cricket': Colors.blue,
      'Basketball': Colors.orange,
      'Tennis': Colors.yellow.shade700,
      'Badminton': Colors.red,
      'Swimming': Colors.cyan,
      'Volleyball': Colors.purple,
      'Table Tennis': Colors.teal,
    };
    return sportColors[game.sport] ?? AppColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        color: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(context, '/game-details', arguments: game);
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _getSportColor().withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.sports, color: _getSportColor()),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game.title,
                            style: GoogleFonts.varelaRound(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            game.sport,
                            style: TextStyle(
                              color: _getSportColor(),
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isHostView)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'HOST',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      game.venueName,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(game.dateTime),
                          style: GoogleFonts.varelaRound(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(game.dateTime),
                          style: GoogleFonts.varelaRound(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24, color: AppColors.border),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.people, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${game.currentPlayers}/${game.maxPlayers} players',
                        style: GoogleFonts.varelaRound(fontSize: 13, color: Colors.white),
                      ),
                    ],
                  ),
                  Text(
                    game.pricePerPlayer > 0 ? '₹${game.pricePerPlayer.toInt()}/player' : 'Free',
                    style: TextStyle(
                      color: game.pricePerPlayer > 0 ? AppColors.primary : AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (isHostView) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Edit game coming soon')),
                          );
                        },
                        child: Text('✏️ Edit', style: GoogleFonts.varelaRound()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Share feature coming soon')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: Text('📤 Share', style: GoogleFonts.varelaRound()),
                      ),
                    ),
                  ],
                ),
              ],
            ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final gameDate = DateTime(date.year, date.month, date.day);

    if (gameDate == today) {
      return 'Today';
    } else if (gameDate == tomorrow) {
      return 'Tomorrow';
    } else {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${date.day} ${months[date.month - 1]}';
    }
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final period = date.hour >= 12 ? 'PM' : 'AM';
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }
}
