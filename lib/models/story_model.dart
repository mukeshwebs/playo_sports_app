/// Model for user stories (24hr status updates)
class StoryModel {
  final String id;
  final String userId;
  final String userName;
  final String? userImage;
  final StoryType type;
  final String? text;
  final String? imageUrl;
  final String? sport;
  final String? location;
  final DateTime createdAt;
  final DateTime expiresAt;
  final List<String> viewedByIds;
  final int viewCount;
  final bool isActive;

  StoryModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userImage,
    required this.type,
    this.text,
    this.imageUrl,
    this.sport,
    this.location,
    required this.createdAt,
    required this.expiresAt,
    this.viewedByIds = const [],
    this.viewCount = 0,
    this.isActive = true,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  String get expiresIn {
    final diff = expiresAt.difference(DateTime.now());
    if (diff.inMinutes < 60) return '${diff.inMinutes}m left';
    return '${diff.inHours}h left';
  }

  StoryModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userImage,
    StoryType? type,
    String? text,
    String? imageUrl,
    String? sport,
    String? location,
    DateTime? createdAt,
    DateTime? expiresAt,
    List<String>? viewedByIds,
    int? viewCount,
    bool? isActive,
  }) {
    return StoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
      type: type ?? this.type,
      text: text ?? this.text,
      imageUrl: imageUrl ?? this.imageUrl,
      sport: sport ?? this.sport,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      viewedByIds: viewedByIds ?? this.viewedByIds,
      viewCount: viewCount ?? this.viewCount,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userImage': userImage,
      'type': type.name,
      'text': text,
      'imageUrl': imageUrl,
      'sport': sport,
      'location': location,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
      'viewedByIds': viewedByIds,
      'viewCount': viewCount,
      'isActive': isActive,
    };
  }

  factory StoryModel.fromMap(Map<String, dynamic> map) {
    return StoryModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userImage: map['userImage'],
      type: StoryType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => StoryType.playingNow,
      ),
      text: map['text'],
      imageUrl: map['imageUrl'],
      sport: map['sport'],
      location: map['location'],
      createdAt: DateTime.parse(map['createdAt']),
      expiresAt: DateTime.parse(map['expiresAt']),
      viewedByIds: List<String>.from(map['viewedByIds'] ?? []),
      viewCount: map['viewCount'] ?? 0,
      isActive: map['isActive'] ?? true,
    );
  }

  /// Create a "Playing Now" story
  factory StoryModel.playingNow({
    required String userId,
    required String userName,
    String? userImage,
    required String sport,
    required String location,
  }) {
    final now = DateTime.now();
    return StoryModel(
      id: 'story_${now.millisecondsSinceEpoch}',
      userId: userId,
      userName: userName,
      userImage: userImage,
      type: StoryType.playingNow,
      sport: sport,
      location: location,
      text: 'Playing $sport',
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
    );
  }

  /// Create a "Looking for players" story
  factory StoryModel.lookingForPlayers({
    required String userId,
    required String userName,
    String? userImage,
    required String sport,
    String? location,
    String? text,
  }) {
    final now = DateTime.now();
    return StoryModel(
      id: 'story_${now.millisecondsSinceEpoch}',
      userId: userId,
      userName: userName,
      userImage: userImage,
      type: StoryType.lookingForPlayers,
      sport: sport,
      location: location,
      text: text ?? 'Need players for $sport!',
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
    );
  }

  /// Create a "Game highlight" story
  factory StoryModel.highlight({
    required String userId,
    required String userName,
    String? userImage,
    required String sport,
    String? imageUrl,
    String? text,
  }) {
    final now = DateTime.now();
    return StoryModel(
      id: 'story_${now.millisecondsSinceEpoch}',
      userId: userId,
      userName: userName,
      userImage: userImage,
      type: StoryType.highlight,
      sport: sport,
      imageUrl: imageUrl,
      text: text ?? 'Great game! 🔥',
      createdAt: now,
      expiresAt: now.add(const Duration(hours: 24)),
    );
  }
}

enum StoryType {
  playingNow,
  lookingForPlayers,
  highlight,
  achievement,
}

extension StoryTypeExtension on StoryType {
  String get emoji {
    switch (this) {
      case StoryType.playingNow:
        return '🎮';
      case StoryType.lookingForPlayers:
        return '🔍';
      case StoryType.highlight:
        return '⭐';
      case StoryType.achievement:
        return '🏆';
    }
  }

  String get label {
    switch (this) {
      case StoryType.playingNow:
        return 'Playing Now';
      case StoryType.lookingForPlayers:
        return 'Need Players';
      case StoryType.highlight:
        return 'Highlight';
      case StoryType.achievement:
        return 'Achievement';
    }
  }
}
