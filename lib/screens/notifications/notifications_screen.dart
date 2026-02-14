import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/player_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/chat_model.dart';
import '../../core/constants/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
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
           '🔔 Notifications',
           style: GoogleFonts.varelaRound(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
         ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              child: Consumer<PlayerProvider>(
                builder: (context, provider, _) {
                  final count = provider.incomingRequests.length;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                       Text('👥 Requests', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w500)),
                      if (count > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
             Tab(child: Text('📩 Activity', style: GoogleFonts.varelaRound(fontWeight: FontWeight.w500))),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRequestsTab(),
          _buildActivityTab(),
        ],
      ),
    );
  }

  Widget _buildRequestsTab() {
    return Consumer<PlayerProvider>(
      builder: (context, provider, _) {
        final requests = provider.incomingRequests;

        if (requests.isEmpty) {
          return _buildEmptyState(
            icon: Icons.person_add_outlined,
            title: 'No connection requests',
            subtitle: 'When players send you requests, they\'ll appear here',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            return _ConnectionRequestTile(
              request: request,
              onAccept: () => _acceptRequest(provider, request),
              onReject: () => _rejectRequest(provider, request),
              onViewProfile: () => _viewProfile(request),
            );
          },
        );
      },
    );
  }

  Widget _buildActivityTab() {
    // Mock activity data - in real app would come from a provider
    final activities = [
      _ActivityItem(
        type: ActivityType.gameJoined,
        title: '👥 Rahul joined your game',
        subtitle: 'Sunday Football Match',
        time: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      _ActivityItem(
        type: ActivityType.gameReminder,
        title: '⏰ Game starting soon',
        subtitle: 'Badminton Doubles - Tomorrow 6:00 PM',
        time: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      _ActivityItem(
        type: ActivityType.connectionAccepted,
        title: '✅ Priya accepted your request',
        subtitle: 'You can now message each other',
        time: DateTime.now().subtract(const Duration(days: 1)),
      ),
      _ActivityItem(
        type: ActivityType.bookingConfirmed,
        title: '📅 Booking confirmed',
        subtitle: 'Court 3 at PlayArena - Feb 15, 7:00 PM',
        time: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    if (activities.isEmpty) {
      return _buildEmptyState(
        icon: Icons.notifications_outlined,
        title: 'No activity yet',
        subtitle: 'Your game and booking updates will appear here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final activity = activities[index];
        return _ActivityTile(activity: activity);
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _acceptRequest(PlayerProvider provider, ConnectionRequest request) async {
    await provider.acceptConnectionRequest(request.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Connected with ${request.fromUserName}!'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Message',
            textColor: Colors.white,
            onPressed: () => _startChat(request),
          ),
        ),
      );
    }
  }

  void _rejectRequest(PlayerProvider provider, ConnectionRequest request) async {
    await provider.rejectConnectionRequest(request.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Request declined'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _viewProfile(ConnectionRequest request) {
    final playerProvider = Provider.of<PlayerProvider>(context, listen: false);
    final player = playerProvider.allPlayers.firstWhere(
      (p) => p.id == request.fromUserId,
      orElse: () => playerProvider.allPlayers.first,
    );
    Navigator.pushNamed(context, '/player-details', arguments: player);
  }

  void _startChat(ConnectionRequest request) async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    await chatProvider.startChat(
      participantId: request.fromUserId,
      participantName: request.fromUserName,
      participantImage: request.fromUserImage,
    );
    final chat = chatProvider.getChatByParticipant(request.fromUserId);
    if (mounted && chat != null) {
      Navigator.pushNamed(context, '/chat-detail', arguments: {
        'chatId': chat.id,
        'participantId': request.fromUserId,
        'participantName': request.fromUserName,
        'participantImage': request.fromUserImage,
      });
    }
  }
}

class _ConnectionRequestTile extends StatelessWidget {
  final ConnectionRequest request;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onViewProfile;

  const _ConnectionRequestTile({
    required this.request,
    required this.onAccept,
    required this.onReject,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: onViewProfile,
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    backgroundImage: request.fromUserImage != null
                        ? NetworkImage(request.fromUserImage!)
                        : null,
                    child: request.fromUserImage == null
                        ? Text(
                            request.fromUserName.isNotEmpty ? request.fromUserName[0] : '?',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '👥 ${request.fromUserName}',
                        style: GoogleFonts.varelaRound(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Wants to connect with you',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatTime(request.createdAt),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (request.message != null && request.message!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_quote, color: AppColors.textSecondary, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        request.message!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onAccept,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inHours < 1) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inDays < 1) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return DateFormat('MMM d').format(time);
    }
  }
}

enum ActivityType {
  gameJoined,
  gameReminder,
  connectionAccepted,
  bookingConfirmed,
}

class _ActivityItem {
  final ActivityType type;
  final String title;
  final String subtitle;
  final DateTime time;

  _ActivityItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.time,
  });
}

class _ActivityTile extends StatelessWidget {
  final _ActivityItem activity;

  const _ActivityTile({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _getColor().withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_getIcon(), color: _getColor(), size: 22),
        ),
        title: Text(
          activity.title,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14, color: Colors.white),
        ),
        subtitle: Text(
          activity.subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: Text(
          _formatTime(activity.time),
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
    );
  }

  IconData _getIcon() {
    switch (activity.type) {
      case ActivityType.gameJoined:
        return Icons.person_add;
      case ActivityType.gameReminder:
        return Icons.alarm;
      case ActivityType.connectionAccepted:
        return Icons.handshake;
      case ActivityType.bookingConfirmed:
        return Icons.check_circle;
    }
  }

  Color _getColor() {
    switch (activity.type) {
      case ActivityType.gameJoined:
        return Colors.blue;
      case ActivityType.gameReminder:
        return Colors.orange;
      case ActivityType.connectionAccepted:
        return AppColors.primary;
      case ActivityType.bookingConfirmed:
        return Colors.purple;
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inHours < 1) {
      return '${diff.inMinutes}m';
    } else if (diff.inDays < 1) {
      return '${diff.inHours}h';
    } else {
      return '${diff.inDays}d';
    }
  }
}
