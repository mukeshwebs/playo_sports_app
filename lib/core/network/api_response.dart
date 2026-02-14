import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../config/environment.dart';
import '../errors/exceptions.dart';

/// Generic API response wrapper
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final String? errorCode;
  final Map<String, List<String>>? validationErrors;
  final PaginationMeta? pagination;

  const ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.errorCode,
    this.validationErrors,
    this.pagination,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic)? fromJsonT,
  }) {
    return ApiResponse(
      success: json['success'] ?? true,
      data: fromJsonT != null && json['data'] != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      message: json['message'] as String?,
      errorCode: json['error_code'] as String?,
      validationErrors: json['errors'] != null
          ? Map<String, List<String>>.from(
              (json['errors'] as Map).map(
                (key, value) => MapEntry(
                  key as String,
                  (value as List).map((e) => e.toString()).toList(),
                ),
              ),
            )
          : null,
      pagination: json['pagination'] != null
          ? PaginationMeta.fromJson(json['pagination'])
          : null,
    );
  }

  bool get isSuccess => success && errorCode == null;
  bool get isError => !isSuccess;
  bool get hasValidationErrors => validationErrors != null && validationErrors!.isNotEmpty;

  String? getValidationError(String field) {
    if (validationErrors == null) return null;
    return validationErrors![field]?.firstOrNull;
  }

  @override
  String toString() {
    return 'ApiResponse(success: $success, message: $message, errorCode: $errorCode)';
  }
}

/// Pagination metadata
class PaginationMeta {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMorePages;

  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMorePages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? AppConfig.defaultPageSize,
      total: json['total'] ?? 0,
      hasMorePages: json['has_more_pages'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': perPage,
      'total': total,
      'has_more_pages': hasMorePages,
    };
  }
}

/// Paginated list response
class PaginatedResponse<T> {
  final List<T> items;
  final PaginationMeta pagination;

  const PaginatedResponse({
    required this.items,
    required this.pagination,
  });

  bool get hasMorePages => pagination.hasMorePages;
  int get nextPage => pagination.currentPage + 1;
  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  int get totalItems => pagination.total;
}

/// API error response
class ApiError {
  final int? statusCode;
  final String message;
  final String? errorCode;
  final Map<String, List<String>>? validationErrors;
  final dynamic originalError;

  const ApiError({
    this.statusCode,
    required this.message,
    this.errorCode,
    this.validationErrors,
    this.originalError,
  });

  factory ApiError.fromJson(Map<String, dynamic> json, {int? statusCode}) {
    return ApiError(
      statusCode: statusCode,
      message: json['message'] ?? 'An error occurred',
      errorCode: json['error_code'] ?? json['code'],
      validationErrors: json['errors'] != null
          ? Map<String, List<String>>.from(
              (json['errors'] as Map).map(
                (key, value) => MapEntry(
                  key as String,
                  (value as List).map((e) => e.toString()).toList(),
                ),
              ),
            )
          : null,
    );
  }

  factory ApiError.fromException(dynamic error) {
    if (error is AppException) {
      return ApiError(
        message: error.message,
        errorCode: error.code,
        originalError: error.originalError,
      );
    }
    return ApiError(
      message: error.toString(),
      originalError: error,
    );
  }

  AppException toException() {
    switch (statusCode) {
      case 401:
        return const UnauthorizedException();
      case 403:
        return const ForbiddenException();
      case 404:
        return NotFoundException(message: message);
      case 422:
        return ValidationException(
          message: message,
          errors: validationErrors,
        );
      case 500:
      case 502:
      case 503:
        return ServerException(
          message: message,
          statusCode: statusCode,
        );
      default:
        if (statusCode != null && statusCode! >= 400 && statusCode! < 500) {
          return ClientException(
            message: message,
            statusCode: statusCode,
          );
        }
        return UnknownException(message: message);
    }
  }

  @override
  String toString() {
    return 'ApiError(statusCode: $statusCode, message: $message, errorCode: $errorCode)';
  }
}

/// Helper to parse JSON safely
T? parseJson<T>(String? source, T Function(Map<String, dynamic>) fromJson) {
  if (source == null || source.isEmpty) return null;
  try {
    final decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return fromJson(decoded);
    }
  } catch (e) {
    if (EnvironmentConfig.enableLogging) {
      debugPrint('JSON Parse Error: $e');
    }
  }
  return null;
}

/// Helper to parse JSON list safely
List<T>? parseJsonList<T>(
  String? source,
  T Function(Map<String, dynamic>) fromJson,
) {
  if (source == null || source.isEmpty) return null;
  try {
    final decoded = jsonDecode(source);
    if (decoded is List) {
      return decoded
          .whereType<Map<String, dynamic>>()
          .map((e) => fromJson(e))
          .toList();
    }
  } catch (e) {
    if (EnvironmentConfig.enableLogging) {
      debugPrint('JSON List Parse Error: $e');
    }
  }
  return null;
}
