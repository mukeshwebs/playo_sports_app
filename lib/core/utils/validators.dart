import '../extensions/string_extensions.dart';

/// Input validators for form fields
class Validators {
  Validators._();

  /// Validate required field
  static String? required(String? value, {String? fieldName}) {
    if (value.isNullOrBlank) {
      return fieldName != null ? '$fieldName is required' : 'This field is required';
    }
    return null;
  }

  /// Validate email
  static String? email(String? value) {
    if (value.isNullOrBlank) return 'Email is required';
    if (!value!.isValidEmail) return 'Please enter a valid email';
    return null;
  }

  /// Validate phone number
  static String? phone(String? value) {
    if (value.isNullOrBlank) return 'Phone number is required';
    final cleaned = value!.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length != 10) return 'Please enter a valid 10-digit phone number';
    if (!cleaned.isValidPhone) return 'Please enter a valid phone number';
    return null;
  }

  /// Validate OTP
  static String? otp(String? value) {
    if (value.isNullOrBlank) return 'OTP is required';
    if (value!.length != 6) return 'OTP must be 6 digits';
    if (!value.isValidOtp) return 'Please enter a valid OTP';
    return null;
  }

  /// Validate password
  static String? password(String? value, {int minLength = 8}) {
    if (value.isNullOrBlank) return 'Password is required';
    if (value!.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    // Check for at least one uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }
    // Check for at least one lowercase letter
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }
    // Check for at least one digit
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  /// Validate confirm password
  static String? confirmPassword(String? value, String? password) {
    if (value.isNullOrBlank) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  /// Validate name
  static String? name(String? value, {int minLength = 2, int maxLength = 50}) {
    if (value.isNullOrBlank) return 'Name is required';
    if (value!.length < minLength) {
      return 'Name must be at least $minLength characters';
    }
    if (value.length > maxLength) {
      return 'Name must not exceed $maxLength characters';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  /// Validate number
  static String? number(String? value, {String? fieldName}) {
    if (value.isNullOrBlank) {
      return fieldName != null ? '$fieldName is required' : 'This field is required';
    }
    if (!value!.isNumeric) {
      return fieldName != null ? '$fieldName must be a number' : 'Please enter a valid number';
    }
    return null;
  }

  /// Validate number in range
  static String? numberInRange(
    String? value, {
    required num min,
    required num max,
    String? fieldName,
  }) {
    final numError = number(value, fieldName: fieldName);
    if (numError != null) return numError;

    final num parsedValue = num.parse(value!);
    if (parsedValue < min || parsedValue > max) {
      return fieldName != null
          ? '$fieldName must be between $min and $max'
          : 'Value must be between $min and $max';
    }
    return null;
  }

  /// Validate positive number
  static String? positiveNumber(String? value, {String? fieldName}) {
    final numError = number(value, fieldName: fieldName);
    if (numError != null) return numError;

    final num parsedValue = num.parse(value!);
    if (parsedValue <= 0) {
      return fieldName != null
          ? '$fieldName must be greater than 0'
          : 'Value must be greater than 0';
    }
    return null;
  }

  /// Validate min length
  static String? minLength(String? value, int length, {String? fieldName}) {
    if (value.isNullOrBlank) {
      return fieldName != null ? '$fieldName is required' : 'This field is required';
    }
    if (value!.length < length) {
      return fieldName != null
          ? '$fieldName must be at least $length characters'
          : 'Must be at least $length characters';
    }
    return null;
  }

  /// Validate max length
  static String? maxLength(String? value, int length, {String? fieldName}) {
    if (value != null && value.length > length) {
      return fieldName != null
          ? '$fieldName must not exceed $length characters'
          : 'Must not exceed $length characters';
    }
    return null;
  }

  /// Validate URL
  static String? url(String? value) {
    if (value.isNullOrBlank) return null; // URL is optional
    final urlRegex = RegExp(
      r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$',
    );
    if (!urlRegex.hasMatch(value!)) {
      return 'Please enter a valid URL';
    }
    return null;
  }

  /// Combine multiple validators
  static String? Function(String?) combine(List<String? Function(String?)> validators) {
    return (String? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}
