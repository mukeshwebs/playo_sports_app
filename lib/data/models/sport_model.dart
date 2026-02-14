import 'package:flutter/material.dart';

/// Sport model representing a sport type
class SportModel {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final String? imageUrl;
  final bool isActive;

  const SportModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.imageUrl,
    this.isActive = true,
  });

  factory SportModel.fromJson(Map<String, dynamic> json) {
    return SportModel(
      id: json['id'] ?? json['name'],
      name: json['name'],
      icon: _getIconFromString(json['icon']),
      color: Color(json['color'] ?? 0xFF00C853),
      imageUrl: json['imageUrl'],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon.codePoint.toString(),
      'color': color.toARGB32(),
      'imageUrl': imageUrl,
      'isActive': isActive,
    };
  }

  static IconData _getIconFromString(dynamic iconData) {
    if (iconData is int) {
      return IconData(iconData, fontFamily: 'MaterialIcons');
    }
    return Icons.sports;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SportModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  SportModel copyWith({
    String? id,
    String? name,
    IconData? icon,
    Color? color,
    String? imageUrl,
    bool? isActive,
  }) {
    return SportModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Predefined sports list
class Sports {
  Sports._();

  static const List<SportModel> all = [
    SportModel(
      id: 'badminton',
      name: 'Badminton',
      icon: Icons.sports_tennis,
      color: Color(0xFF2196F3),
    ),
    SportModel(
      id: 'football',
      name: 'Football',
      icon: Icons.sports_soccer,
      color: Color(0xFF4CAF50),
    ),
    SportModel(
      id: 'cricket',
      name: 'Cricket',
      icon: Icons.sports_cricket,
      color: Color(0xFFFF9800),
    ),
    SportModel(
      id: 'tennis',
      name: 'Tennis',
      icon: Icons.sports_tennis,
      color: Color(0xFFE91E63),
    ),
    SportModel(
      id: 'basketball',
      name: 'Basketball',
      icon: Icons.sports_basketball,
      color: Color(0xFFFF5722),
    ),
    SportModel(
      id: 'swimming',
      name: 'Swimming',
      icon: Icons.pool,
      color: Color(0xFF00BCD4),
    ),
    SportModel(
      id: 'table_tennis',
      name: 'Table Tennis',
      icon: Icons.sports_tennis,
      color: Color(0xFF9C27B0),
    ),
    SportModel(
      id: 'volleyball',
      name: 'Volleyball',
      icon: Icons.sports_volleyball,
      color: Color(0xFF795548),
    ),
    SportModel(
      id: 'hockey',
      name: 'Hockey',
      icon: Icons.sports_hockey,
      color: Color(0xFF607D8B),
    ),
    SportModel(
      id: 'boxing',
      name: 'Boxing',
      icon: Icons.sports_mma,
      color: Color(0xFFF44336),
    ),
  ];

  static SportModel? getByName(String name) {
    try {
      return all.firstWhere(
        (sport) => sport.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  static SportModel? getById(String id) {
    try {
      return all.firstWhere((sport) => sport.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<String> get names => all.map((s) => s.name).toList();
}

/// Skill level enum
enum SkillLevel {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced'),
  professional('Professional'),
  allLevels('All Levels');

  final String displayName;
  const SkillLevel(this.displayName);

  static SkillLevel fromString(String value) {
    switch (value.toLowerCase()) {
      case 'beginner':
        return SkillLevel.beginner;
      case 'intermediate':
        return SkillLevel.intermediate;
      case 'advanced':
        return SkillLevel.advanced;
      case 'professional':
        return SkillLevel.professional;
      case 'all levels':
      case 'all':
        return SkillLevel.allLevels;
      default:
        return SkillLevel.beginner;
    }
  }

  Color get color {
    switch (this) {
      case SkillLevel.beginner:
        return const Color(0xFF4CAF50);
      case SkillLevel.intermediate:
        return const Color(0xFFFF9800);
      case SkillLevel.advanced:
        return const Color(0xFF2196F3);
      case SkillLevel.professional:
        return const Color(0xFF9C27B0);
      case SkillLevel.allLevels:
        return const Color(0xFF607D8B);
    }
  }
}

/// Game status enum
enum GameStatus {
  open('open', 'Open'),
  full('full', 'Full'),
  inProgress('in_progress', 'In Progress'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled');

  final String value;
  final String displayName;
  const GameStatus(this.value, this.displayName);

  static GameStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'open':
        return GameStatus.open;
      case 'full':
        return GameStatus.full;
      case 'in_progress':
        return GameStatus.inProgress;
      case 'completed':
        return GameStatus.completed;
      case 'cancelled':
        return GameStatus.cancelled;
      default:
        return GameStatus.open;
    }
  }

  Color get color {
    switch (this) {
      case GameStatus.open:
        return const Color(0xFF4CAF50);
      case GameStatus.full:
        return const Color(0xFFFF9800);
      case GameStatus.inProgress:
        return const Color(0xFF2196F3);
      case GameStatus.completed:
        return const Color(0xFF607D8B);
      case GameStatus.cancelled:
        return const Color(0xFFE53935);
    }
  }
}

/// Booking status enum
enum BookingStatus {
  pending('pending', 'Pending'),
  confirmed('confirmed', 'Confirmed'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled');

  final String value;
  final String displayName;
  const BookingStatus(this.value, this.displayName);

  static BookingStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return BookingStatus.pending;
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }

  Color get color {
    switch (this) {
      case BookingStatus.pending:
        return const Color(0xFFFFC107);
      case BookingStatus.confirmed:
        return const Color(0xFF4CAF50);
      case BookingStatus.completed:
        return const Color(0xFF607D8B);
      case BookingStatus.cancelled:
        return const Color(0xFFE53935);
    }
  }
}

/// Connection status enum
enum ConnectionStatus {
  none('none'),
  pending('pending'),
  connected('connected'),
  blocked('blocked');

  final String value;
  const ConnectionStatus(this.value);

  static ConnectionStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return ConnectionStatus.pending;
      case 'connected':
        return ConnectionStatus.connected;
      case 'blocked':
        return ConnectionStatus.blocked;
      default:
        return ConnectionStatus.none;
    }
  }
}
