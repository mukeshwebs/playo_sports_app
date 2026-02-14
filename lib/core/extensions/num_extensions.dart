import 'package:intl/intl.dart';

/// Number extension methods
extension NumExtensions on num {
  /// Format as currency (Indian Rupee)
  String get toCurrency => '₹${NumberFormat('#,##,###').format(this)}';

  /// Format as currency with decimals
  String get toCurrencyWithDecimals => '₹${NumberFormat('#,##,##0.00').format(this)}';

  /// Format as compact number (e.g., 1K, 1M)
  String get toCompact => NumberFormat.compact().format(this);

  /// Format with commas
  String get withCommas => NumberFormat('#,##,###').format(this);

  /// Format as percentage
  String get toPercentage => '${toStringAsFixed(1)}%';

  /// Format as rating (e.g., 4.5)
  String get toRating => toStringAsFixed(1);

  /// Format duration in minutes to readable string
  String get toDuration {
    final hours = (this / 60).floor();
    final minutes = (this % 60).toInt();
    
    if (hours == 0) return '$minutes min';
    if (minutes == 0) return '$hours hr';
    return '$hours hr $minutes min';
  }

  /// Convert to boolean (0 = false, else true)
  bool get toBool => this != 0;

  /// Check if is positive
  bool get isPositive => this > 0;

  /// Check if is negative
  bool get isNegative => this < 0;

  /// Check if is zero
  bool get isZero => this == 0;

  /// Clamp between min and max
  num clampBetween(num min, num max) {
    if (this < min) return min;
    if (this > max) return max;
    return this;
  }

  /// Get percentage of total
  double percentageOf(num total) {
    if (total == 0) return 0;
    return (this / total) * 100;
  }
}

/// Integer extension methods
extension IntExtensions on int {
  /// Get ordinal string (1st, 2nd, 3rd, etc.)
  String get ordinal {
    if (this >= 11 && this <= 13) return '${this}th';
    switch (this % 10) {
      case 1:
        return '${this}st';
      case 2:
        return '${this}nd';
      case 3:
        return '${this}rd';
      default:
        return '${this}th';
    }
  }

  /// Convert seconds to duration string
  String get secondsToDuration {
    final duration = Duration(seconds: this);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Generate list from 0 to this number (exclusive)
  List<int> get range => List.generate(this, (i) => i);

  /// Check if even
  bool get isEven => this % 2 == 0;

  /// Check if odd
  bool get isOdd => this % 2 != 0;
}

/// Double extension methods
extension DoubleExtensions on double {
  /// Round to specific decimal places
  double roundTo(int places) {
    final mod = 10.0 * places;
    return (this * mod).round() / mod;
  }

  /// Format as price
  String get toPrice {
    if (this == toInt()) {
      return toInt().toString();
    }
    return toStringAsFixed(2);
  }

  /// Convert to int if whole number
  num get toIntIfWhole {
    if (this == toInt()) return toInt();
    return this;
  }
}

/// List<num> extension methods
extension NumListExtensions on List<num> {
  /// Get sum of all numbers
  num get sum => fold(0, (a, b) => a + b);

  /// Get average of all numbers
  double get average => isEmpty ? 0 : sum / length;

  /// Get minimum value
  num get min => reduce((a, b) => a < b ? a : b);

  /// Get maximum value
  num get max => reduce((a, b) => a > b ? a : b);
}
