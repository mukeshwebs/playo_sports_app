/// Notification model for push notifications and in-app alerts
class NotificationModel {
  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      userId: json['userId'],
      type: NotificationType.fromString(json['type'] ?? 'general'),
      title: json['title'],
      body: json['body'],
      data: json['data'] as Map<String, dynamic>?,
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type.value,
      'title': title,
      'body': body,
      'data': data,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? userId,
    NotificationType? type,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get navigation target based on notification type
  String? get targetRoute {
    switch (type) {
      case NotificationType.gameInvite:
      case NotificationType.gameJoined:
      case NotificationType.gameLeft:
      case NotificationType.gameCancelled:
      case NotificationType.gameReminder:
        return '/game-details';
      case NotificationType.bookingConfirmed:
      case NotificationType.bookingCancelled:
      case NotificationType.bookingReminder:
        return '/booking-details';
      case NotificationType.connectionRequest:
      case NotificationType.connectionAccepted:
        return '/player-details';
      case NotificationType.newMessage:
        return '/chat-detail';
      case NotificationType.general:
      case NotificationType.promo:
        return null;
    }
  }

  /// Get target ID from notification data
  String? get targetId {
    if (data == null) return null;
    return data!['gameId'] as String? ??
        data!['bookingId'] as String? ??
        data!['playerId'] as String? ??
        data!['chatId'] as String?;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Notification types
enum NotificationType {
  general('general'),
  gameInvite('game_invite'),
  gameJoined('game_joined'),
  gameLeft('game_left'),
  gameCancelled('game_cancelled'),
  gameReminder('game_reminder'),
  bookingConfirmed('booking_confirmed'),
  bookingCancelled('booking_cancelled'),
  bookingReminder('booking_reminder'),
  connectionRequest('connection_request'),
  connectionAccepted('connection_accepted'),
  newMessage('new_message'),
  promo('promo');

  final String value;
  const NotificationType(this.value);

  static NotificationType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'game_invite':
        return NotificationType.gameInvite;
      case 'game_joined':
        return NotificationType.gameJoined;
      case 'game_left':
        return NotificationType.gameLeft;
      case 'game_cancelled':
        return NotificationType.gameCancelled;
      case 'game_reminder':
        return NotificationType.gameReminder;
      case 'booking_confirmed':
        return NotificationType.bookingConfirmed;
      case 'booking_cancelled':
        return NotificationType.bookingCancelled;
      case 'booking_reminder':
        return NotificationType.bookingReminder;
      case 'connection_request':
        return NotificationType.connectionRequest;
      case 'connection_accepted':
        return NotificationType.connectionAccepted;
      case 'new_message':
        return NotificationType.newMessage;
      case 'promo':
        return NotificationType.promo;
      default:
        return NotificationType.general;
    }
  }

  String get displayName {
    switch (this) {
      case NotificationType.general:
        return 'General';
      case NotificationType.gameInvite:
        return 'Game Invite';
      case NotificationType.gameJoined:
        return 'Player Joined';
      case NotificationType.gameLeft:
        return 'Player Left';
      case NotificationType.gameCancelled:
        return 'Game Cancelled';
      case NotificationType.gameReminder:
        return 'Game Reminder';
      case NotificationType.bookingConfirmed:
        return 'Booking Confirmed';
      case NotificationType.bookingCancelled:
        return 'Booking Cancelled';
      case NotificationType.bookingReminder:
        return 'Booking Reminder';
      case NotificationType.connectionRequest:
        return 'Connection Request';
      case NotificationType.connectionAccepted:
        return 'Connection Accepted';
      case NotificationType.newMessage:
        return 'New Message';
      case NotificationType.promo:
        return 'Promotion';
    }
  }
}
