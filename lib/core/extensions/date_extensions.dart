import 'package:intl/intl.dart';

/// DateTime extension methods
extension DateTimeExtensions on DateTime {
  /// Format: Jan 15, 2024
  String get formatted => DateFormat('MMM d, yyyy').format(this);

  /// Format: January 15, 2024
  String get formattedLong => DateFormat('MMMM d, yyyy').format(this);

  /// Format: 15/01/2024
  String get formattedShort => DateFormat('dd/MM/yyyy').format(this);

  /// Format: Mon, Jan 15
  String get formattedWeekday => DateFormat('EEE, MMM d').format(this);

  /// Format: Monday, January 15
  String get formattedWeekdayLong => DateFormat('EEEE, MMMM d').format(this);

  /// Format: 10:30 AM
  String get formattedTime => DateFormat('h:mm a').format(this);

  /// Format: 10:30
  String get formattedTime24 => DateFormat('HH:mm').format(this);

  /// Format: Jan 15, 10:30 AM
  String get formattedDateTime => DateFormat('MMM d, h:mm a').format(this);

  /// Format: Mon, Jan 15 • 10:30 AM
  String get formattedDateTimeFull => DateFormat('EEE, MMM d • h:mm a').format(this);

  /// Format: 2024-01-15
  String get toIsoDate => DateFormat('yyyy-MM-dd').format(this);

  /// Get start of day
  DateTime get startOfDay => DateTime(year, month, day);

  /// Get end of day
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Get start of month
  DateTime get startOfMonth => DateTime(year, month, 1);

  /// Get end of month
  DateTime get endOfMonth => DateTime(year, month + 1, 0, 23, 59, 59, 999);

  /// Get start of week (Monday)
  DateTime get startOfWeek {
    final daysFromMonday = weekday - 1;
    return DateTime(year, month, day - daysFromMonday);
  }

  /// Get end of week (Sunday)
  DateTime get endOfWeek {
    final daysToSunday = 7 - weekday;
    return DateTime(year, month, day + daysToSunday, 23, 59, 59, 999);
  }

  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && month == yesterday.month && day == yesterday.day;
  }

  /// Check if date is tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return year == tomorrow.year && month == tomorrow.month && day == tomorrow.day;
  }

  /// Check if date is in past
  bool get isPast => isBefore(DateTime.now());

  /// Check if date is in future
  bool get isFuture => isAfter(DateTime.now());

  /// Check if same day as another date
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Check if same month as another date
  bool isSameMonth(DateTime other) {
    return year == other.year && month == other.month;
  }

  /// Check if same year as another date
  bool isSameYear(DateTime other) {
    return year == other.year;
  }

  /// Get relative time string (e.g., "2 hours ago", "in 3 days")
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.isNegative) {
      // Future date
      final futureDiff = this.difference(now);
      if (futureDiff.inDays > 365) {
        return 'in ${(futureDiff.inDays / 365).floor()} year(s)';
      } else if (futureDiff.inDays > 30) {
        return 'in ${(futureDiff.inDays / 30).floor()} month(s)';
      } else if (futureDiff.inDays > 0) {
        return futureDiff.inDays == 1 ? 'tomorrow' : 'in ${futureDiff.inDays} days';
      } else if (futureDiff.inHours > 0) {
        return 'in ${futureDiff.inHours} hour(s)';
      } else if (futureDiff.inMinutes > 0) {
        return 'in ${futureDiff.inMinutes} minute(s)';
      } else {
        return 'just now';
      }
    }

    // Past date
    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year(s) ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month(s) ago';
    } else if (difference.inDays > 0) {
      return difference.inDays == 1 ? 'yesterday' : '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour(s) ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute(s) ago';
    } else {
      return 'just now';
    }
  }

  /// Get chat timestamp (Today: time, Yesterday: "Yesterday", else: date)
  String get chatTimestamp {
    if (isToday) return formattedTime;
    if (isYesterday) return 'Yesterday';
    if (DateTime.now().difference(this).inDays < 7) {
      return DateFormat('EEEE').format(this); // Day name
    }
    return formattedShort;
  }

  /// Add days
  DateTime addDays(int days) => add(Duration(days: days));

  /// Subtract days
  DateTime subtractDays(int days) => subtract(Duration(days: days));

  /// Get age from birthdate
  int get age {
    final now = DateTime.now();
    int age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    return age;
  }
}

/// Nullable DateTime extensions
extension NullableDateTimeExtensions on DateTime? {
  /// Format or return default
  String formattedOr(String defaultValue) {
    return this?.formatted ?? defaultValue;
  }

  /// Check if null or in past
  bool get isNullOrPast => this == null || this!.isPast;
}
