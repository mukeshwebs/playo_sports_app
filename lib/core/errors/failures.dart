/// Base failure class using Either pattern
abstract class Failure {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => message.hashCode ^ code.hashCode;

  @override
  String toString() => 'Failure: $message (code: $code)';
}

/// Network related failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Network error occurred',
    super.code,
  });
}

/// No internet connection failure
class NoInternetFailure extends NetworkFailure {
  const NoInternetFailure({
    super.message = 'No internet connection. Please check your connection and try again.',
    super.code = 'NO_INTERNET',
  });
}

/// Connection timeout failure
class TimeoutFailure extends NetworkFailure {
  const TimeoutFailure({
    super.message = 'Connection timeout. Please try again.',
    super.code = 'TIMEOUT',
  });
}

/// Server failure
class ServerFailure extends Failure {
  const ServerFailure({
    super.message = 'Server error. Please try again later.',
    super.code = 'SERVER_ERROR',
  });
}

/// Authentication failure
class AuthFailure extends Failure {
  const AuthFailure({
    super.message = 'Authentication failed',
    super.code = 'AUTH_ERROR',
  });
}

/// Invalid credentials failure
class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure({
    super.message = 'Invalid credentials. Please try again.',
    super.code = 'INVALID_CREDENTIALS',
  });
}

/// Invalid OTP failure
class InvalidOtpFailure extends AuthFailure {
  const InvalidOtpFailure({
    super.message = 'Invalid OTP. Please try again.',
    super.code = 'INVALID_OTP',
  });
}

/// Session expired failure
class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure({
    super.message = 'Session expired. Please login again.',
    super.code = 'SESSION_EXPIRED',
  });
}

/// Unauthorized failure
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.message = 'You are not authorized to perform this action.',
    super.code = 'UNAUTHORIZED',
  });
}

/// Forbidden failure
class ForbiddenFailure extends Failure {
  const ForbiddenFailure({
    super.message = 'Access forbidden.',
    super.code = 'FORBIDDEN',
  });
}

/// Not found failure
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.message = 'Resource not found.',
    super.code = 'NOT_FOUND',
  });
}

/// Validation failure
class ValidationFailure extends Failure {
  final Map<String, List<String>>? errors;

  const ValidationFailure({
    super.message = 'Validation failed',
    super.code = 'VALIDATION_ERROR',
    this.errors,
  });

  String? getFirstError(String field) {
    if (errors == null || !errors!.containsKey(field)) return null;
    return errors![field]?.isNotEmpty == true ? errors![field]!.first : null;
  }
}

/// Cache failure
class CacheFailure extends Failure {
  const CacheFailure({
    super.message = 'Failed to load cached data.',
    super.code = 'CACHE_ERROR',
  });
}

/// Permission failure
class PermissionFailure extends Failure {
  const PermissionFailure({
    super.message = 'Permission denied.',
    super.code = 'PERMISSION_DENIED',
  });
}

/// Location permission failure
class LocationPermissionFailure extends PermissionFailure {
  const LocationPermissionFailure({
    super.message = 'Location permission is required to use this feature.',
    super.code = 'LOCATION_PERMISSION_DENIED',
  });
}

/// Unknown/unexpected failure
class UnknownFailure extends Failure {
  const UnknownFailure({
    super.message = 'An unexpected error occurred. Please try again.',
    super.code = 'UNKNOWN',
  });
}
