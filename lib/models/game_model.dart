import 'buddy_post_model.dart';

class GameModel {
  final String id;
  final String title;
  final String sport;
  final String description;
  final String venueId;
  final String venueName;
  final String venueAddress;
  final DateTime dateTime;
  final int duration; // in minutes
  final int maxPlayers;
  final int currentPlayers;
  final double pricePerPlayer;
  final String skillLevel;
  final String hostId;
  final String hostName;
  final String? hostImage;
  final List<String> playerIds;
  final String status; // open, full, cancelled, completed
  final DateTime createdAt;
  final bool isPrivate;
  final String? gameImage;
  
  // New social features
  final GenderPreference genderPreference;
  final bool isFree;
  final int minAge;
  final int maxAge;
  final bool allowChat; // Allow others to message host

  GameModel({
    required this.id,
    required this.title,
    required this.sport,
    required this.description,
    required this.venueId,
    required this.venueName,
    required this.venueAddress,
    required this.dateTime,
    required this.duration,
    required this.maxPlayers,
    required this.currentPlayers,
    required this.pricePerPlayer,
    required this.skillLevel,
    required this.hostId,
    required this.hostName,
    this.hostImage,
    required this.playerIds,
    required this.status,
    required this.createdAt,
    this.isPrivate = false,
    this.gameImage,
    this.genderPreference = GenderPreference.all,
    this.isFree = false,
    this.minAge = 18,
    this.maxAge = 60,
    this.allowChat = true,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'],
      title: json['title'],
      sport: json['sport'],
      description: json['description'],
      venueId: json['venueId'],
      venueName: json['venueName'],
      venueAddress: json['venueAddress'],
      dateTime: DateTime.parse(json['dateTime']),
      duration: json['duration'],
      maxPlayers: json['maxPlayers'],
      currentPlayers: json['currentPlayers'],
      pricePerPlayer: json['pricePerPlayer'].toDouble(),
      skillLevel: json['skillLevel'],
      hostId: json['hostId'],
      hostName: json['hostName'],
      hostImage: json['hostImage'],
      playerIds: List<String>.from(json['playerIds'] ?? []),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      isPrivate: json['isPrivate'] ?? false,
      gameImage: json['gameImage'],
      genderPreference: GenderPreference.values.firstWhere(
        (e) => e.name == json['genderPreference'],
        orElse: () => GenderPreference.all,
      ),
      isFree: json['isFree'] ?? false,
      minAge: json['minAge'] ?? 18,
      maxAge: json['maxAge'] ?? 60,
      allowChat: json['allowChat'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'sport': sport,
      'description': description,
      'venueId': venueId,
      'venueName': venueName,
      'venueAddress': venueAddress,
      'dateTime': dateTime.toIso8601String(),
      'duration': duration,
      'maxPlayers': maxPlayers,
      'currentPlayers': currentPlayers,
      'pricePerPlayer': pricePerPlayer,
      'skillLevel': skillLevel,
      'hostId': hostId,
      'hostName': hostName,
      'hostImage': hostImage,
      'playerIds': playerIds,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'isPrivate': isPrivate,
      'gameImage': gameImage,
      'genderPreference': genderPreference.name,
      'isFree': isFree,
      'minAge': minAge,
      'maxAge': maxAge,
      'allowChat': allowChat,
    };
  }

  int get spotsLeft => maxPlayers - currentPlayers;
  bool get isFull => currentPlayers >= maxPlayers;
  
  String get genderLabel => genderPreference.displayName;
  String get priceLabel => isFree ? '🆓 Free' : '₹${pricePerPlayer.toInt()}';
}
