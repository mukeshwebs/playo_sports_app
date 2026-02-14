class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? profileImage;
  final List<String> favoriteSports;
  final String skillLevel;
  final String location;
  final int karmaPoints;
  final int gamesPlayed;
  final int gamesHosted;
  final double rating;
  final bool isVerified;
  final DateTime joinedDate;
  final String bio;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.profileImage,
    required this.favoriteSports,
    required this.skillLevel,
    required this.location,
    this.karmaPoints = 0,
    this.gamesPlayed = 0,
    this.gamesHosted = 0,
    this.rating = 0.0,
    this.isVerified = false,
    required this.joinedDate,
    this.bio = '',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      profileImage: json['profileImage'],
      favoriteSports: List<String>.from(json['favoriteSports'] ?? []),
      skillLevel: json['skillLevel'] ?? 'Beginner',
      location: json['location'] ?? '',
      karmaPoints: json['karmaPoints'] ?? 0,
      gamesPlayed: json['gamesPlayed'] ?? 0,
      gamesHosted: json['gamesHosted'] ?? 0,
      rating: (json['rating'] ?? 0.0).toDouble(),
      isVerified: json['isVerified'] ?? false,
      joinedDate: DateTime.parse(json['joinedDate'] ?? DateTime.now().toIso8601String()),
      bio: json['bio'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'favoriteSports': favoriteSports,
      'skillLevel': skillLevel,
      'location': location,
      'karmaPoints': karmaPoints,
      'gamesPlayed': gamesPlayed,
      'gamesHosted': gamesHosted,
      'rating': rating,
      'isVerified': isVerified,
      'joinedDate': joinedDate.toIso8601String(),
      'bio': bio,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    List<String>? favoriteSports,
    String? skillLevel,
    String? location,
    int? karmaPoints,
    int? gamesPlayed,
    int? gamesHosted,
    double? rating,
    bool? isVerified,
    DateTime? joinedDate,
    String? bio,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      favoriteSports: favoriteSports ?? this.favoriteSports,
      skillLevel: skillLevel ?? this.skillLevel,
      location: location ?? this.location,
      karmaPoints: karmaPoints ?? this.karmaPoints,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      gamesHosted: gamesHosted ?? this.gamesHosted,
      rating: rating ?? this.rating,
      isVerified: isVerified ?? this.isVerified,
      joinedDate: joinedDate ?? this.joinedDate,
      bio: bio ?? this.bio,
    );
  }
}
