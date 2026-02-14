import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/game_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/game_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/chat_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../utils/constants.dart' hide AppColors;

class GameDetailsScreen extends StatelessWidget {
  const GameDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args == null || args is! GameModel) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          title: Text('Game Not Found', style: GoogleFonts.varelaRound(color: Colors.white)),
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎮', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text(
                'Game details not available',
                style: GoogleFonts.varelaRound(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }
    
    final game = args;
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUserId = authProvider.currentUser?.id ?? '';
    final isHost = game.hostId == currentUserId;
    final hasJoined = game.playerIds.contains(currentUserId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            actions: [
              IconButton(
                onPressed: () => _shareGame(context, game),
                icon: const Icon(Icons.share, color: Colors.white),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: RepaintBoundary(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.primary,
                        AppColors.primaryDark,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getSportIcon(game.sport),
                            size: 48,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          game.sport,
                          style: GoogleFonts.varelaRound(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Game Info Card
                RepaintBoundary(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(game.title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: game.spotsLeft > 0
                                ? AppColors.success.withValues(alpha: 0.1)
                                : AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            game.spotsLeft > 0
                                ? '${game.spotsLeft} spots left'
                                : 'Game Full',
                            style: TextStyle(
                              color: game.spotsLeft > 0 ? AppColors.success : AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow(Icons.calendar_today, DateFormat('EEEE, MMMM d, yyyy').format(game.dateTime)),
                        _buildInfoRow(Icons.access_time, DateFormat('h:mm a').format(game.dateTime)),
                        _buildInfoRow(Icons.timer, '${game.duration} minutes'),
                        _buildInfoRow(Icons.location_on, game.venueName),
                        _buildInfoRow(Icons.place, game.venueAddress),
                        _buildInfoRow(Icons.trending_up, 'Skill Level: ${game.skillLevel}'),
                        _buildInfoRow(Icons.people, '${game.currentPlayers}/${game.maxPlayers} players'),
                        const SizedBox(height: 16),
                        Divider(color: AppColors.border),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Price per player', style: TextStyle(color: AppColors.textSecondary)),
                            Text(
                              '₹${game.pricePerPlayer.toInt()}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Description
                RepaintBoundary(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('About this game', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(game.description, style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ),

                // Host Info
                RepaintBoundary(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: isHost ? null : () => _showHostProfile(context, game),
                          child: CircleAvatar(
                            radius: 30,
                            backgroundImage: game.hostImage != null
                                ? NetworkImage(game.hostImage!)
                                : null,
                            child: game.hostImage == null
                                ? Text(game.hostName.isNotEmpty ? game.hostName[0] : '?', style: const TextStyle(fontSize: 24))
                                : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: GestureDetector(
                            onTap: isHost ? null : () => _showHostProfile(context, game),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '🏟️ Hosted by',
                                  style: GoogleFonts.varelaRound(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      game.hostName,
                                      style: GoogleFonts.varelaRound(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (!isHost) ...[
                                      const SizedBox(width: 6),
                                      Icon(Icons.arrow_forward_ios, 
                                        color: AppColors.textSecondary, size: 12),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!isHost)
                          Container(
                            child: OutlinedButton.icon(
                              onPressed: () => _startChatWithHost(context, game),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: AppColors.primary),
                                foregroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              icon: const Text('💬', style: TextStyle(fontSize: 14)),
                              label: const Text('Chat'),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Game Chat Room - for participants
                if (hasJoined || isHost)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GestureDetector(
                      onTap: () => _openGameChatRoom(context, game),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withValues(alpha: 0.15),
                              AppColors.secondary.withValues(alpha: 0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('💬', style: TextStyle(fontSize: 24)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Game Chat Room',
                                    style: GoogleFonts.varelaRound(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${game.currentPlayers} participants • Discuss plans, meetup, etc.',
                                    style: GoogleFonts.varelaRound(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.arrow_forward, color: Colors.black, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                
                const SizedBox(height: 12),

                // Invite & Share Buttons Row
                if (!game.isFull && game.status == 'open')
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showInvitePlayersSheet(context, game),
                            icon: const Text('👥', style: TextStyle(fontSize: 16)),
                            label: Text(
                              'Invite',
                              style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _shareGameLink(context, game),
                            icon: const Text('🔗', style: TextStyle(fontSize: 16)),
                            label: Text(
                              'Share Link',
                              style: GoogleFonts.varelaRound(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.primary),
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

                // Rate Game Button - only show for completed games where user participated
                if (game.status == 'completed' && (hasJoined || isHost))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: ElevatedButton.icon(
                      onPressed: () => _navigateToRateGame(context, game),
                      icon: const Icon(Icons.star_rounded, color: Colors.black),
                      label: Text(
                        '⭐ Rate this Game',
                        style: GoogleFonts.varelaRound(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: RepaintBoundary(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: SafeArea(
            child: isHost
                ? Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showEditGameBottomSheet(context, game),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Edit Game'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _showCancelGameDialog(context, game),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Cancel Game'),
                        ),
                      ),
                    ],
                  )
                : hasJoined
                    ? ElevatedButton(
                        onPressed: () async {
                          await Provider.of<GameProvider>(context, listen: false)
                              .leaveGame(game.id, currentUserId);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Left the game')),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Leave Game'),
                      )
                    : ElevatedButton(
                        onPressed: game.isFull
                            ? null
                            : () async {
                                await Provider.of<GameProvider>(context, listen: false)
                                    .joinGame(game.id, currentUserId);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Successfully joined the game!'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          game.isFull
                              ? '🔒 Game Full'
                              : '✅ Join Game - ₹${game.pricePerPlayer.toInt()}',
                          style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600),
                        ),
                      ),
          ),
        ),
      ),
    );
  }

  static Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${_getEmojiForIcon(icon)} $text',
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _getEmojiForIcon(IconData icon) {
    if (icon == Icons.calendar_today) return '📅';
    if (icon == Icons.access_time) return '⏰';
    if (icon == Icons.timer) return '⏱️';
    if (icon == Icons.location_on) return '📍';
    if (icon == Icons.place) return '🏢';
    if (icon == Icons.trending_up) return '📈';
    if (icon == Icons.people) return '👥';
    return '';
  }

  static IconData _getSportIcon(String sport) {
    final sportData = SportsList.sports.firstWhere(
      (s) => s['name'] == sport,
      orElse: () => {'icon': Icons.sports},
    );
    return sportData['icon'] as IconData;
  }

  static void _shareGame(BuildContext context, GameModel game) {
    final dateStr = DateFormat('EEE, d MMM yyyy').format(game.dateTime);
    final timeStr = DateFormat('h:mm a').format(game.dateTime);
    final shareText = '''
🏆 Join my ${game.sport} game!

📍 ${game.venueName}
📅 $dateStr at $timeStr
👥 ${game.currentPlayers}/${game.maxPlayers} players
💰 ${game.pricePerPlayer > 0 ? '₹${game.pricePerPlayer.toInt()}/player' : 'Free'}

Download Playo to join: https://playo.app/game/${game.id}
''';
    
    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Game details copied to clipboard!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  static void _shareGameLink(BuildContext context, GameModel game) {
    final gameLink = 'https://playo.app/join/${game.id}';
    final shareText = '''
🎮 Join my ${game.sport} game on Playo!

$gameLink

${game.spotsLeft} spots remaining • ${DateFormat('EEE, d MMM').format(game.dateTime)} at ${DateFormat('h:mm a').format(game.dateTime)}
''';
    
    Clipboard.setData(ClipboardData(text: shareText));
    
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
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
            const Text('🔗', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              'Share Game Link',
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Link copied! Share with friends to invite them.',
              style: GoogleFonts.varelaRound(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      gameLink,
                      style: GoogleFonts.varelaRound(
                        color: AppColors.primary,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.check_circle, color: AppColors.success, size: 20),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _ShareOption(
                    emoji: '💬',
                    label: 'WhatsApp',
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening WhatsApp...')),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _ShareOption(
                    emoji: '📱',
                    label: 'Messages',
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening Messages...')),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _ShareOption(
                    emoji: '📋',
                    label: 'Copy',
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: gameLink));
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Link copied!'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: _ShareOption(
                    emoji: '⋯',
                    label: 'More',
                    onTap: () {
                      Navigator.pop(context);
                      Clipboard.setData(ClipboardData(text: shareText));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Full details copied!')),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static void _showHostProfile(BuildContext context, GameModel game) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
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
            CircleAvatar(
              radius: 40,
              backgroundImage: game.hostImage != null ? NetworkImage(game.hostImage!) : null,
              child: game.hostImage == null
                  ? Text(game.hostName.isNotEmpty ? game.hostName[0] : '?', style: const TextStyle(fontSize: 32))
                  : null,
            ),
            const SizedBox(height: 12),
            Text(
              game.hostName,
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '🏟️ Game Host',
              style: GoogleFonts.varelaRound(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _HostStat(value: '12', label: 'Games'),
                const SizedBox(width: 40),
                _HostStat(value: '4.8', label: 'Rating'),
                const SizedBox(width: 40),
                _HostStat(value: '89', label: 'Players'),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/player-details', arguments: {'id': game.hostId});
                    },
                    icon: const Icon(Icons.person_outline),
                    label: const Text('View Profile'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.border),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _startChatWithHost(context, game);
                    },
                    icon: const Text('💬', style: TextStyle(fontSize: 16)),
                    label: Text(
                      'Message',
                      style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static void _startChatWithHost(BuildContext context, GameModel game) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.startChat(
      participantId: game.hostId,
      participantName: game.hostName,
      participantImage: game.hostImage,
    );
    Navigator.pushNamed(context, '/chats');
  }

  static void _openGameChatRoom(BuildContext context, GameModel game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _GameChatRoomScreen(game: game),
      ),
    );
  }

  static void _showEditGameBottomSheet(BuildContext context, GameModel game) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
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
            const Text(
              'Edit Game',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.calendar_today, color: AppColors.primary),
              title: const Text('Change Date & Time', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Date/time editing coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people, color: AppColors.primary),
              title: const Text('Change Max Players', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Player limit editing coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.currency_rupee, color: AppColors.primary),
              title: const Text('Change Price', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Price editing coming soon')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.description, color: AppColors.primary),
              title: const Text('Edit Description', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Colors.white),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Description editing coming soon')),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static void _showCancelGameDialog(BuildContext context, GameModel game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cancel Game?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to cancel this game? All ${game.currentPlayers} player(s) will be notified.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No, Keep It'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await Provider.of<GameProvider>(context, listen: false)
                    .cancelGame(game.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Game cancelled'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  Navigator.pop(context);
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error cancelling game: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  static void _navigateToRateGame(BuildContext context, GameModel game) {
    // Get mock players for the game (in real app, fetch from playerIds)
    final players = game.playerIds.take(5).map((id) => {
      'id': id,
      'name': 'Player ${id.substring(0, 4)}',
      'image': null,
    }).toList();

    Navigator.pushNamed(
      context,
      '/rate-game',
      arguments: {
        'game': game,
        'players': players,
      },
    );
  }

  static void _showInvitePlayersSheet(BuildContext context, GameModel game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => _InvitePlayersSheet(
          game: game,
          scrollController: scrollController,
        ),
      ),
    );
  }
}

class _InvitePlayersSheet extends StatefulWidget {
  final GameModel game;
  final ScrollController scrollController;

  const _InvitePlayersSheet({
    required this.game,
    required this.scrollController,
  });

  @override
  State<_InvitePlayersSheet> createState() => _InvitePlayersSheetState();
}

class _InvitePlayersSheetState extends State<_InvitePlayersSheet> {
  final Set<String> _selectedPlayerIds = {};
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Handle bar
        Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Invite Players',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              if (_selectedPlayerIds.isNotEmpty)
                ElevatedButton(
                  onPressed: _sendInvites,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    'Invite (${_selectedPlayerIds.length})',
                    style: GoogleFonts.varelaRound(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ),
        
        // Search bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search players...',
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
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ),
        
        // Player list
        Expanded(
          child: Consumer<PlayerProvider>(
            builder: (context, playerProvider, _) {
              var players = playerProvider.players
                  .where((p) => !widget.game.playerIds.contains(p.id))
                  .toList();
              
              if (_searchQuery.isNotEmpty) {
                players = players.where((p) =>
                    p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
              }

              if (players.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 48, color: AppColors.textSecondary),
                      const SizedBox(height: 8),
                      Text(
                        'No players found',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: widget.scrollController,
                itemCount: players.length,
                itemBuilder: (context, index) {
                  final player = players[index];
                  final isSelected = _selectedPlayerIds.contains(player.id);
                  
                  return ListTile(
                    key: ValueKey(player.id),
                    leading: Stack(
                      children: [
                        CircleAvatar(
                          backgroundImage: player.profileImage != null
                              ? NetworkImage(player.profileImage!)
                              : null,
                          child: player.profileImage == null
                              ? Text(player.name.isNotEmpty ? player.name[0] : '?')
                              : null,
                        ),
                        if (isSelected)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    title: Text(player.name, style: const TextStyle(color: Colors.white)),
                    subtitle: Text(
                      '${player.skillLevel} • ${player.favoriteSports.take(2).join(", ")}',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: AppColors.success)
                        : Icon(Icons.circle_outlined, color: AppColors.textSecondary),
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedPlayerIds.remove(player.id);
                        } else {
                          _selectedPlayerIds.add(player.id);
                        }
                      });
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _sendInvites() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    // Send invite message to each selected player
    for (final playerId in _selectedPlayerIds) {
      final player = playerProvider.players.firstWhere((p) => p.id == playerId);
      
      // Start chat if doesn't exist
      chatProvider.startChat(
        participantId: playerId,
        participantName: player.name,
        participantImage: player.profileImage,
      );
      
      // Get chat to send message
      final chat = chatProvider.getChatByParticipant(playerId);
      if (chat != null) {
        chatProvider.sendMessage(
          chatId: chat.id,
          senderId: currentUser?.id ?? '',
          receiverId: playerId,
          content: '🎮 You\'re invited to join my ${widget.game.sport} game!\n\n'
            '📍 ${widget.game.venueName}\n'
            '📅 ${DateFormat('EEE, d MMM').format(widget.game.dateTime)} at ${DateFormat('h:mm a').format(widget.game.dateTime)}\n'
            '👥 ${widget.game.currentPlayers}/${widget.game.maxPlayers} players\n\n'
            'Tap to join!',
        );
      }
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Invites sent to ${_selectedPlayerIds.length} player(s)!'),
        backgroundColor: AppColors.success,
      ),
    );
  }
}

// Helper widget for share options
class _ShareOption extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;

  const _ShareOption({
    required this.emoji,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.varelaRound(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

// Helper widget for host stats
class _HostStat extends StatelessWidget {
  final String value;
  final String label;

  const _HostStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.varelaRound(
            color: AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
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
}

// Game Chat Room Screen
class _GameChatRoomScreen extends StatefulWidget {
  final GameModel game;

  const _GameChatRoomScreen({required this.game});

  @override
  State<_GameChatRoomScreen> createState() => _GameChatRoomScreenState();
}

class _GameChatRoomScreenState extends State<_GameChatRoomScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  // Mock messages for demo
  final List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    _loadMockMessages();
  }

  void _loadMockMessages() {
    _messages.addAll([
      {
        'id': '1',
        'senderId': widget.game.hostId,
        'senderName': widget.game.hostName,
        'content': 'Welcome everyone! Looking forward to the game 🎉',
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
        'isHost': true,
      },
      {
        'id': '2',
        'senderId': 'player1',
        'senderName': 'Rahul Kumar',
        'content': 'Hey! Is there parking available at the venue?',
        'timestamp': DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
        'isHost': false,
      },
      {
        'id': '3',
        'senderId': widget.game.hostId,
        'senderName': widget.game.hostName,
        'content': 'Yes, free parking is available. Come early to get a good spot!',
        'timestamp': DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
        'isHost': true,
      },
      {
        'id': '4',
        'senderId': 'player2',
        'senderName': 'Priya Singh',
        'content': 'Should we bring our own equipment or is it provided?',
        'timestamp': DateTime.now().subtract(const Duration(minutes: 45)),
        'isHost': false,
      },
      {
        'id': '5',
        'senderId': widget.game.hostId,
        'senderName': widget.game.hostName,
        'content': 'Equipment is provided at the venue. Just bring your sports shoes and water bottle 💧',
        'timestamp': DateTime.now().subtract(const Duration(minutes: 30)),
        'isHost': true,
      },
    ]);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.game.sport} Game Chat',
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${widget.game.currentPlayers} participants',
              style: GoogleFonts.varelaRound(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white),
            onPressed: () => _showGameInfo(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Game Info Banner
          Container(
            padding: const EdgeInsets.all(12),
            color: AppColors.primary.withValues(alpha: 0.1),
            child: Row(
              children: [
                const Text('🎮', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.game.title,
                        style: GoogleFonts.varelaRound(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '📅 ${DateFormat('EEE, d MMM').format(widget.game.dateTime)} at ${DateFormat('h:mm a').format(widget.game.dateTime)}',
                        style: GoogleFonts.varelaRound(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${widget.game.spotsLeft} spots left',
                    style: GoogleFonts.varelaRound(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
            ),
          ),
          
          // Message Input
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _messageController,
                        style: GoogleFonts.varelaRound(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Message the group...',
                          hintStyle: GoogleFonts.varelaRound(color: AppColors.textHint),
                          border: InputBorder.none,
                        ),
                        maxLines: null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.black, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isCurrentUser = message['senderId'] == 'current_user';
    final isHost = message['isHost'] as bool;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isCurrentUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isCurrentUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: isHost 
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : AppColors.secondary.withValues(alpha: 0.2),
              child: Text(
                (message['senderName'] as String).isNotEmpty 
                    ? (message['senderName'] as String)[0] 
                    : '?',
                style: GoogleFonts.varelaRound(
                  color: isHost ? AppColors.primary : AppColors.secondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isCurrentUser 
                  ? CrossAxisAlignment.end 
                  : CrossAxisAlignment.start,
              children: [
                if (!isCurrentUser)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message['senderName'] as String,
                          style: GoogleFonts.varelaRound(
                            color: isHost ? AppColors.primary : AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isHost) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'HOST',
                              style: GoogleFonts.varelaRound(
                                color: AppColors.primary,
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isCurrentUser 
                        ? AppColors.primary 
                        : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(16).copyWith(
                      bottomLeft: isCurrentUser ? null : const Radius.circular(4),
                      bottomRight: isCurrentUser ? const Radius.circular(4) : null,
                    ),
                  ),
                  child: Text(
                    message['content'] as String,
                    style: GoogleFonts.varelaRound(
                      color: isCurrentUser ? Colors.black : Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                  child: Text(
                    _formatTime(message['timestamp'] as DateTime),
                    style: GoogleFonts.varelaRound(
                      color: AppColors.textHint,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return DateFormat('h:mm a').format(time);
    return DateFormat('MMM d, h:mm a').format(time);
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'senderId': 'current_user',
        'senderName': 'You',
        'content': text,
        'timestamp': DateTime.now(),
        'isHost': false,
      });
    });

    _messageController.clear();
    
    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showGameInfo() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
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
              'Game Participants',
              style: GoogleFonts.varelaRound(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            // Host
            ListTile(
              leading: CircleAvatar(
                backgroundImage: widget.game.hostImage != null
                    ? NetworkImage(widget.game.hostImage!)
                    : null,
                child: widget.game.hostImage == null
                    ? Text(widget.game.hostName.isNotEmpty ? widget.game.hostName[0] : '?')
                    : null,
              ),
              title: Text(widget.game.hostName, style: const TextStyle(color: Colors.white)),
              subtitle: Text('Game Host', style: TextStyle(color: AppColors.primary)),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '🏟️ HOST',
                  style: GoogleFonts.varelaRound(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            // Mock participants
            ...List.generate(
              (widget.game.currentPlayers - 1).clamp(0, 4),
              (index) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.2),
                  child: Text(
                    ['R', 'P', 'A', 'S'][index % 4],
                    style: TextStyle(color: AppColors.secondary),
                  ),
                ),
                title: Text(
                  ['Rahul Kumar', 'Priya Singh', 'Amit Patel', 'Sneha Gupta'][index % 4],
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text('Player', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
