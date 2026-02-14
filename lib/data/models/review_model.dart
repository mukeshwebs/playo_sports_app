/// Review model for venue and player reviews
class ReviewModel {
  final String id;
  final ReviewType type;
  final String targetId;
  final String userId;
  final String userName;
  final String? userImage;
  final double rating;
  final String comment;
  final String? gameId;
  final List<String>? images;
  final DateTime createdAt;
  final int helpfulCount;
  final bool isHelpful;

  const ReviewModel({
    required this.id,
    required this.type,
    required this.targetId,
    required this.userId,
    required this.userName,
    this.userImage,
    required this.rating,
    required this.comment,
    this.gameId,
    this.images,
    required this.createdAt,
    this.helpfulCount = 0,
    this.isHelpful = false,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      type: ReviewType.fromString(json['type'] ?? 'venue'),
      targetId: json['targetId'],
      userId: json['userId'],
      userName: json['userName'],
      userImage: json['userImage'],
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'] ?? '',
      gameId: json['gameId'],
      images: json['images'] != null 
          ? List<String>.from(json['images'])
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      helpfulCount: json['helpfulCount'] ?? 0,
      isHelpful: json['isHelpful'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.value,
      'targetId': targetId,
      'userId': userId,
      'userName': userName,
      'userImage': userImage,
      'rating': rating,
      'comment': comment,
      'gameId': gameId,
      'images': images,
      'createdAt': createdAt.toIso8601String(),
      'helpfulCount': helpfulCount,
      'isHelpful': isHelpful,
    };
  }

  ReviewModel copyWith({
    String? id,
    ReviewType? type,
    String? targetId,
    String? userId,
    String? userName,
    String? userImage,
    double? rating,
    String? comment,
    String? gameId,
    List<String>? images,
    DateTime? createdAt,
    int? helpfulCount,
    bool? isHelpful,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      type: type ?? this.type,
      targetId: targetId ?? this.targetId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      gameId: gameId ?? this.gameId,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      isHelpful: isHelpful ?? this.isHelpful,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReviewModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Review type enum
enum ReviewType {
  venue('venue'),
  player('player'),
  host('host');

  final String value;
  const ReviewType(this.value);

  static ReviewType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'venue':
        return ReviewType.venue;
      case 'player':
        return ReviewType.player;
      case 'host':
        return ReviewType.host;
      default:
        return ReviewType.venue;
    }
  }
}

/// Review summary for aggregated reviews
class ReviewSummary {
  final double averageRating;
  final int totalReviews;
  final Map<int, int> ratingDistribution;

  const ReviewSummary({
    required this.averageRating,
    required this.totalReviews,
    required this.ratingDistribution,
  });

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    return ReviewSummary(
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      ratingDistribution: Map<int, int>.from(
        json['ratingDistribution'] ?? {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'ratingDistribution': ratingDistribution,
    };
  }

  double getRatingPercentage(int stars) {
    if (totalReviews == 0) return 0;
    return (ratingDistribution[stars] ?? 0) / totalReviews * 100;
  }
}
