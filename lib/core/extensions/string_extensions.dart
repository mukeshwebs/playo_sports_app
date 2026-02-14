/// String extension methods
extension StringExtensions on String {
  /// Check if string is empty or contains only whitespace
  bool get isBlank => trim().isEmpty;

  /// Check if string is not empty and contains non-whitespace characters
  bool get isNotBlank => !isBlank;

  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalize first letter of each word
  String get titleCase {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Convert to lowercase with no spaces (for comparison)
  String get normalized => toLowerCase().replaceAll(' ', '');

  /// Get initials from name
  String get initials {
    if (isEmpty) return '';
    final words = trim().split(' ');
    if (words.length == 1) return words[0][0].toUpperCase();
    return '${words[0][0]}${words[words.length - 1][0]}'.toUpperCase();
  }

  /// Check if string is a valid email
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Check if string is a valid phone number (Indian format)
  bool get isValidPhone {
    final phoneRegex = RegExp(r'^[6-9]\d{9}$');
    return phoneRegex.hasMatch(replaceAll(RegExp(r'\D'), ''));
  }

  /// Check if string is a valid OTP
  bool get isValidOtp {
    final otpRegex = RegExp(r'^\d{6}$');
    return otpRegex.hasMatch(this);
  }

  /// Check if string is numeric
  bool get isNumeric {
    return double.tryParse(this) != null;
  }

  /// Format phone number for display
  String get formattedPhone {
    final cleaned = replaceAll(RegExp(r'\D'), '');
    if (cleaned.length != 10) return this;
    return '+91 ${cleaned.substring(0, 5)} ${cleaned.substring(5)}';
  }

  /// Mask phone number
  String get maskedPhone {
    final cleaned = replaceAll(RegExp(r'\D'), '');
    if (cleaned.length < 4) return this;
    return '******${cleaned.substring(cleaned.length - 4)}';
  }

  /// Mask email
  String get maskedEmail {
    if (!contains('@')) return this;
    final parts = split('@');
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return this;
    return '${name[0]}${'*' * (name.length - 2)}${name[name.length - 1]}@$domain';
  }

  /// Truncate string with ellipsis
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - suffix.length)}$suffix';
  }

  /// Remove all HTML tags
  String get stripHtml {
    return replaceAll(RegExp(r'<[^>]*>'), '');
  }

  /// Convert string to int (returns null if invalid)
  int? toIntOrNull() => int.tryParse(this);

  /// Convert string to double (returns null if invalid)
  double? toDoubleOrNull() => double.tryParse(this);

  /// Check if contains (case insensitive)
  bool containsIgnoreCase(String other) {
    return toLowerCase().contains(other.toLowerCase());
  }

  /// Get first n characters
  String first(int n) {
    if (length <= n) return this;
    return substring(0, n);
  }

  /// Get last n characters
  String last(int n) {
    if (length <= n) return this;
    return substring(length - n);
  }
}

/// Nullable string extensions
extension NullableStringExtensions on String? {
  /// Check if null or empty
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// Check if not null and not empty
  bool get isNotNullOrEmpty => !isNullOrEmpty;

  /// Check if null or blank
  bool get isNullOrBlank => this == null || this!.isBlank;

  /// Check if not null and not blank
  bool get isNotNullOrBlank => !isNullOrBlank;

  /// Return value or empty string
  String get orEmpty => this ?? '';

  /// Return value or default
  String orDefault(String defaultValue) => isNullOrEmpty ? defaultValue : this!;
}
