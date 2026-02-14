import 'package:flutter/material.dart';
import 'dart:math';

/// General helper utilities
class Helpers {
  Helpers._();

  /// Generate a unique ID
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        Random().nextInt(10000).toString().padLeft(4, '0');
  }

  /// Generate UUID v4
  static String generateUuid() {
    final random = Random();
    const chars = '0123456789abcdef';
    final uuid = List.generate(36, (index) {
      if (index == 8 || index == 13 || index == 18 || index == 23) return '-';
      if (index == 14) return '4';
      if (index == 19) return chars[(random.nextInt(4) + 8)];
      return chars[random.nextInt(16)];
    });
    return uuid.join();
  }

  /// Debounce function calls
  static Function(T) debounce<T>(
    void Function(T) fn, {
    Duration duration = const Duration(milliseconds: 300),
  }) {
    DateTime? lastCall;
    return (T arg) {
      final now = DateTime.now();
      if (lastCall == null || now.difference(lastCall!) > duration) {
        lastCall = now;
        fn(arg);
      }
    };
  }

  /// Throttle function calls
  static void Function() throttle(
    void Function() fn, {
    Duration duration = const Duration(milliseconds: 300),
  }) {
    bool isThrottled = false;
    return () {
      if (!isThrottled) {
        fn();
        isThrottled = true;
        Future.delayed(duration, () => isThrottled = false);
      }
    };
  }

  /// Get greeting based on time of day
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  /// Get sport icon
  static IconData getSportIcon(String sport) {
    switch (sport.toLowerCase()) {
      case 'badminton':
        return Icons.sports_tennis;
      case 'football':
        return Icons.sports_soccer;
      case 'cricket':
        return Icons.sports_cricket;
      case 'tennis':
        return Icons.sports_tennis;
      case 'basketball':
        return Icons.sports_basketball;
      case 'swimming':
        return Icons.pool;
      case 'table tennis':
        return Icons.sports_tennis;
      case 'volleyball':
        return Icons.sports_volleyball;
      case 'hockey':
        return Icons.sports_hockey;
      case 'boxing':
        return Icons.sports_mma;
      default:
        return Icons.sports;
    }
  }

  /// Calculate distance between two coordinates (Haversine formula)
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371; // km
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRadians(double degrees) => degrees * pi / 180;

  /// Group list items by a key
  static Map<K, List<T>> groupBy<T, K>(List<T> items, K Function(T) keyFn) {
    final map = <K, List<T>>{};
    for (final item in items) {
      final key = keyFn(item);
      map.putIfAbsent(key, () => []).add(item);
    }
    return map;
  }

  /// Chunk list into smaller lists
  static List<List<T>> chunk<T>(List<T> list, int size) {
    final chunks = <List<T>>[];
    for (var i = 0; i < list.length; i += size) {
      final end = (i + size < list.length) ? i + size : list.length;
      chunks.add(list.sublist(i, end));
    }
    return chunks;
  }

  /// Safely parse JSON value
  static T? safeParseJson<T>(dynamic json, String key, {T? defaultValue}) {
    if (json == null || json is! Map) return defaultValue;
    return json[key] as T? ?? defaultValue;
  }

  /// Check if two lists are equal
  static bool listEquals<T>(List<T>? a, List<T>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Shuffle a list
  static List<T> shuffle<T>(List<T> list) {
    final shuffled = List<T>.from(list);
    shuffled.shuffle(Random());
    return shuffled;
  }

  /// Get random color
  static Color getRandomColor() {
    final random = Random();
    return Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
  }

  /// Get color from string hash
  static Color getColorFromString(String str) {
    final hash = str.hashCode;
    return Color.fromARGB(
      255,
      (hash & 0xFF0000) >> 16,
      (hash & 0x00FF00) >> 8,
      hash & 0x0000FF,
    );
  }
}
