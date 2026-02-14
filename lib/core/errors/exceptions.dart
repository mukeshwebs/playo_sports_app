/// Base exception class for app-specific exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppException({
    required this.message,
    this.code,
    this.originalError,
  });

  @override
  String toString() => 'AppException: $message (code: $code)';
}

/// Network related exceptions
class NetworkException extends AppException {
  const NetworkException({
    super.message = 'Network error occurred',
    super.code,
    super.originalError,
  });
}

/// No internet connection
class NoInternetException extends NetworkException {
  const NoInternetException({
    super.message = 'No internet connection',
    super.code = 'NO_INTERNET',
  });
}

/// Connection timeout
class TimeoutException extends NetworkException {
  const TimeoutException({
    super.message = 'Connection timeout',
    super.code = 'TIMEOUT',
  });
}

/// Server errors (5xx)
class ServerException extends AppException {
  final int? statusCode;

  const ServerException({
    super.message = 'Server error occurred',
    super.code = 'SERVER_ERROR',
    this.statusCode,
    super.originalError,
  });
}

/// Client errors (4xx)
class ClientException extends AppException {
  final int? statusCode;

  const ClientException({
    super.message = 'Request error',
    super.code,
    this.statusCode,
    super.originalError,
  });
}

/// Unauthorized (401)
class UnauthorizedException extends ClientException {
  const UnauthorizedException({
    super.message = 'Unauthorized access',
    super.code = 'UNAUTHORIZED',
    super.statusCode = 401,
  });
}

/// Forbidden (403)
class ForbiddenException extends ClientException {
  const ForbiddenException({
    super.message = 'Access forbidden',
    super.code = 'FORBIDDEN',
    super.statusCode = 403,
  });
}

/// Not found (404)
class NotFoundException extends ClientException {
  const NotFoundException({
    super.message = 'Resource not found',
    super.code = 'NOT_FOUND',
    super.statusCode = 404,
  });
}

/// Validation errors (422)
class ValidationException extends ClientException {
  final Map<String, List<String>>? errors;

  const ValidationException({
    super.message = 'Validation failed',
    super.code = 'VALIDATION_ERROR',
    super.statusCode = 422,
    this.errors,
  });

  String? getFirstError(String field) {
    if (errors == null || !errors!.containsKey(field)) return null;
    return errors![field]?.isNotEmpty == true ? errors![field]!.first : null;
  }
}

/// Cache related exceptions
class CacheException extends AppException {
  const CacheException({
    super.message = 'Cache error',
    super.code = 'CACHE_ERROR',
    super.originalError,
  });
}

/// Data parsing exceptions
class ParseException extends AppException {
  const ParseException({
    super.message = 'Failed to parse data',
    super.code = 'PARSE_ERROR',
    super.originalError,
  });
}

/// Authentication exceptions
class AuthException extends AppException {
  const AuthException({
    super.message = 'Authentication failed',
    super.code = 'AUTH_ERROR',
    super.originalError,
  });
}

/// Invalid OTP exception
class InvalidOtpException extends AuthException {
  const InvalidOtpException({
    super.message = 'Invalid OTP',
    super.code = 'INVALID_OTP',
  });
}

/// Session expired exception
class SessionExpiredException extends AuthException {
  const SessionExpiredException({
    super.message = 'Session expired. Please login again.',
    super.code = 'SESSION_EXPIRED',
  });
}

/// Permission denied exception
class PermissionDeniedException extends AppException {
  const PermissionDeniedException({
    super.message = 'Permission denied',
    super.code = 'PERMISSION_DENIED',
    super.originalError,
  });
}

/// Location permission denied
class LocationPermissionDeniedException extends PermissionDeniedException {
  const LocationPermissionDeniedException({
    super.message = 'Location permission denied',
    super.code = 'LOCATION_PERMISSION_DENIED',
  });
}

/// Unknown/unexpected exception
class UnknownException extends AppException {
  const UnknownException({
    super.message = 'An unexpected error occurred',
    super.code = 'UNKNOWN',
    super.originalError,
  });
}
