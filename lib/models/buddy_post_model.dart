/// Model for buddy/partner request posts
class BuddyPostModel {
  final String id;
  final String userId;
  final String userName;
  final String? userImage;
  final String sport;
  final String title;
  final String description;
  
  // Preferences
  final GenderPreference genderPreference;
  final String skillLevel;
  final int? minAge;
  final int? maxAge;
  
  // Pricing
  final bool isFree;
  final double? pricePerSession;
  
  // Location
  final String area;
  final String city;
  
  // Schedule
  final List<String> preferredDays;
  final String preferredTime; // Morning, Afternoon, Evening, Night, Flexible
  
  // Engagement
  final int interestedCount;
  final int commentsCount;
  final List<String> interestedUserIds;
  
  // Status
  final bool isActive;
  final DateTime createdAt;
  final DateTime? expiresAt;

  BuddyPostModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userImage,
    required this.sport,
    required this.title,
    required this.description,
    this.genderPreference = GenderPreference.all,
    this.skillLevel = 'All Levels',
    this.minAge,
    this.maxAge,
    this.isFree = true,
    this.pricePerSession,
    required this.area,
    required this.city,
    this.preferredDays = const [],
    this.preferredTime = 'Flexible',
    this.interestedCount = 0,
    this.commentsCount = 0,
    this.interestedUserIds = const [],
    this.isActive = true,
    required this.createdAt,
    this.expiresAt,
  });

  BuddyPostModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userImage,
    String? sport,
    String? title,
    String? description,
    GenderPreference? genderPreference,
    String? skillLevel,
    int? minAge,
    int? maxAge,
    bool? isFree,
    double? pricePerSession,
    String? area,
    String? city,
    List<String>? preferredDays,
    String? preferredTime,
    int? interestedCount,
    int? commentsCount,
    List<String>? interestedUserIds,
    bool? isActive,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return BuddyPostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userImage: userImage ?? this.userImage,
      sport: sport ?? this.sport,
      title: title ?? this.title,
      description: description ?? this.description,
      genderPreference: genderPreference ?? this.genderPreference,
      skillLevel: skillLevel ?? this.skillLevel,
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      isFree: isFree ?? this.isFree,
      pricePerSession: pricePerSession ?? this.pricePerSession,
      area: area ?? this.area,
      city: city ?? this.city,
      preferredDays: preferredDays ?? this.preferredDays,
      preferredTime: preferredTime ?? this.preferredTime,
      interestedCount: interestedCount ?? this.interestedCount,
      commentsCount: commentsCount ?? this.commentsCount,
      interestedUserIds: interestedUserIds ?? this.interestedUserIds,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userImage': userImage,
      'sport': sport,
      'title': title,
      'description': description,
      'genderPreference': genderPreference.name,
      'skillLevel': skillLevel,
      'minAge': minAge,
      'maxAge': maxAge,
      'isFree': isFree,
      'pricePerSession': pricePerSession,
      'area': area,
      'city': city,
      'preferredDays': preferredDays,
      'preferredTime': preferredTime,
      'interestedCount': interestedCount,
      'commentsCount': commentsCount,
      'interestedUserIds': interestedUserIds,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }

  factory BuddyPostModel.fromMap(Map<String, dynamic> map) {
    return BuddyPostModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userImage: map['userImage'],
      sport: map['sport'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      genderPreference: GenderPreference.values.firstWhere(
        (e) => e.name == map['genderPreference'],
        orElse: () => GenderPreference.all,
      ),
      skillLevel: map['skillLevel'] ?? 'All Levels',
      minAge: map['minAge'],
      maxAge: map['maxAge'],
      isFree: map['isFree'] ?? true,
      pricePerSession: map['pricePerSession']?.toDouble(),
      area: map['area'] ?? '',
      city: map['city'] ?? '',
      preferredDays: List<String>.from(map['preferredDays'] ?? []),
      preferredTime: map['preferredTime'] ?? 'Flexible',
      interestedCount: map['interestedCount'] ?? 0,
      commentsCount: map['commentsCount'] ?? 0,
      interestedUserIds: List<String>.from(map['interestedUserIds'] ?? []),
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
      expiresAt: map['expiresAt'] != null ? DateTime.parse(map['expiresAt']) : null,
    );
  }

  String get genderLabel {
    switch (genderPreference) {
      case GenderPreference.maleOnly:
        return '👨 Male Only';
      case GenderPreference.femaleOnly:
        return '👩 Female Only';
      case GenderPreference.all:
        return '👥 All Welcome';
    }
  }

  String get priceLabel {
    if (isFree) return '🆓 Free';
    return '₹${pricePerSession?.toInt() ?? 0}/session';
  }

  String get scheduleLabel {
    if (preferredDays.isEmpty) return preferredTime;
    return '${preferredDays.join(", ")} • $preferredTime';
  }
  
  String get location => '$area, $city';
}

enum GenderPreference {
  all,
  maleOnly,
  femaleOnly,
}

extension GenderPreferenceExtension on GenderPreference {
  String get displayName {
    switch (this) {
      case GenderPreference.all:
        return 'All Welcome';
      case GenderPreference.maleOnly:
        return 'Male Only';
      case GenderPreference.femaleOnly:
        return 'Female Only';
    }
  }

  String get emoji {
    switch (this) {
      case GenderPreference.all:
        return '👥';
      case GenderPreference.maleOnly:
        return '👨';
      case GenderPreference.femaleOnly:
        return '👩';
    }
  }
}
