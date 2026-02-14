import 'package:intl/intl.dart';

/// Utility class for formatting values
class Formatters {
  Formatters._();

  // Date Formatters
  static final DateFormat dateShort = DateFormat('dd/MM/yyyy');
  static final DateFormat dateMedium = DateFormat('MMM d, yyyy');
  static final DateFormat dateLong = DateFormat('MMMM d, yyyy');
  static final DateFormat dateWeekday = DateFormat('EEE, MMM d');
  static final DateFormat dateWeekdayLong = DateFormat('EEEE, MMMM d');
  static final DateFormat time12Hour = DateFormat('h:mm a');
  static final DateFormat time24Hour = DateFormat('HH:mm');
  static final DateFormat dateTime = DateFormat('MMM d, h:mm a');
  static final DateFormat dateTimeFull = DateFormat('EEE, MMM d • h:mm a');
  static final DateFormat iso = DateFormat('yyyy-MM-dd');
  static final DateFormat isoDateTime = DateFormat("yyyy-MM-dd'T'HH:mm:ss");

  // Number Formatters
  static final NumberFormat currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat currencyWithDecimals = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat compact = NumberFormat.compact();
  static final NumberFormat decimal = NumberFormat.decimalPattern('en_IN');
  static final NumberFormat percent = NumberFormat.percentPattern();

  /// Format phone number
  static String formatPhone(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length == 10) {
      return '+91 ${cleaned.substring(0, 5)} ${cleaned.substring(5)}';
    }
    if (cleaned.length == 12 && cleaned.startsWith('91')) {
      return '+${cleaned.substring(0, 2)} ${cleaned.substring(2, 7)} ${cleaned.substring(7)}';
    }
    return phone;
  }

  /// Format duration in minutes
  static String formatDuration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (mins == 0) return '$hours hr';
    return '$hours hr $mins min';
  }

  /// Format file size
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Format distance
  static String formatDistance(double meters) {
    if (meters < 1000) return '${meters.toInt()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  /// Format count with suffix
  static String formatCount(int count, String singular, {String? plural}) {
    final pluralForm = plural ?? '${singular}s';
    return '$count ${count == 1 ? singular : pluralForm}';
  }

  /// Format spots left
  static String formatSpotsLeft(int spotsLeft, int total) {
    if (spotsLeft == 0) return 'Full';
    if (spotsLeft == total) return 'Open';
    return '$spotsLeft spot${spotsLeft == 1 ? '' : 's'} left';
  }

  /// Format rating
  static String formatRating(double rating, {int decimals = 1}) {
    return rating.toStringAsFixed(decimals);
  }

  /// Format price per hour
  static String formatPricePerHour(double price) {
    return '${currency.format(price)}/hr';
  }

  /// Format price per player
  static String formatPricePerPlayer(double price) {
    return '${currency.format(price)}/player';
  }

  /// Format time slot
  static String formatTimeSlot(String startTime, String endTime) {
    return '$startTime - $endTime';
  }

  /// Format date range
  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year) {
      if (start.month == end.month && start.day == end.day) {
        return dateMedium.format(start);
      }
      return '${DateFormat('MMM d').format(start)} - ${dateMedium.format(end)}';
    }
    return '${dateMedium.format(start)} - ${dateMedium.format(end)}';
  }

  /// Mask sensitive data
  static String maskMiddle(String value, {int visibleStart = 2, int visibleEnd = 2}) {
    if (value.length <= visibleStart + visibleEnd) return value;
    final start = value.substring(0, visibleStart);
    final end = value.substring(value.length - visibleEnd);
    final masked = '*' * (value.length - visibleStart - visibleEnd);
    return '$start$masked$end';
  }
}
