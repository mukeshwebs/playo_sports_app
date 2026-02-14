import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../config/environment.dart';
import '../errors/exceptions.dart';
import 'api_response.dart';

/// HTTP methods enum
enum HttpMethod { get, post, put, patch, delete }

/// API Client for making HTTP requests
class ApiClient {
  final http.Client _client;
  final String baseUrl;
  String? _authToken;

  ApiClient({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? EnvironmentConfig.baseUrl;

  /// Set auth token for authenticated requests
  void setAuthToken(String? token) {
    _authToken = token;
  }

  /// Clear auth token
  void clearAuthToken() {
    _authToken = null;
  }

  /// Default headers
  Map<String, String> get _defaultHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  /// Make GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, String>? queryParams,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    return _request<T>(
      method: HttpMethod.get,
      endpoint: endpoint,
      queryParams: queryParams,
      headers: headers,
      fromJson: fromJson,
    );
  }

  /// Make POST request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    return _request<T>(
      method: HttpMethod.post,
      endpoint: endpoint,
      body: body,
      queryParams: queryParams,
      headers: headers,
      fromJson: fromJson,
    );
  }

  /// Make PUT request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    return _request<T>(
      method: HttpMethod.put,
      endpoint: endpoint,
      body: body,
      queryParams: queryParams,
      headers: headers,
      fromJson: fromJson,
    );
  }

  /// Make PATCH request
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    return _request<T>(
      method: HttpMethod.patch,
      endpoint: endpoint,
      body: body,
      queryParams: queryParams,
      headers: headers,
      fromJson: fromJson,
    );
  }

  /// Make DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    dynamic body,
    Map<String, String>? queryParams,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    return _request<T>(
      method: HttpMethod.delete,
      endpoint: endpoint,
      body: body,
      queryParams: queryParams,
      headers: headers,
      fromJson: fromJson,
    );
  }

  /// Upload file(s) with multipart request
  Future<ApiResponse<T>> uploadFile<T>(
    String endpoint, {
    required List<http.MultipartFile> files,
    Map<String, String>? fields,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final request = http.MultipartRequest('POST', uri);

      // Add headers
      request.headers.addAll({
        ..._defaultHeaders,
        ...?headers,
      });
      request.headers.remove('Content-Type'); // Let multipart set this

      // Add fields
      if (fields != null) {
        request.fields.addAll(fields);
      }

      // Add files
      request.files.addAll(files);

      _logRequest('POST (Multipart)', uri.toString(), null);

      final streamedResponse = await request.send().timeout(
            AppConfig.connectionTimeout,
            onTimeout: () => throw const TimeoutException(),
          );

      final response = await http.Response.fromStream(streamedResponse);
      return _handleResponse<T>(response, fromJson);
    } on SocketException {
      throw const NoInternetException();
    } on TimeoutException {
      throw const TimeoutException();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownException(message: e.toString(), originalError: e);
    }
  }

  /// Internal request method
  Future<ApiResponse<T>> _request<T>({
    required HttpMethod method,
    required String endpoint,
    dynamic body,
    Map<String, String>? queryParams,
    Map<String, String>? headers,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      Uri uri = Uri.parse('$baseUrl$endpoint');
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final requestHeaders = {
        ..._defaultHeaders,
        ...?headers,
      };

      final encodedBody = body != null ? jsonEncode(body) : null;

      _logRequest(method.name.toUpperCase(), uri.toString(), encodedBody);

      late http.Response response;

      switch (method) {
        case HttpMethod.get:
          response = await _client.get(uri, headers: requestHeaders).timeout(
                AppConfig.connectionTimeout,
                onTimeout: () => throw const TimeoutException(),
              );
          break;
        case HttpMethod.post:
          response = await _client
              .post(uri, headers: requestHeaders, body: encodedBody)
              .timeout(
                AppConfig.connectionTimeout,
                onTimeout: () => throw const TimeoutException(),
              );
          break;
        case HttpMethod.put:
          response = await _client
              .put(uri, headers: requestHeaders, body: encodedBody)
              .timeout(
                AppConfig.connectionTimeout,
                onTimeout: () => throw const TimeoutException(),
              );
          break;
        case HttpMethod.patch:
          response = await _client
              .patch(uri, headers: requestHeaders, body: encodedBody)
              .timeout(
                AppConfig.connectionTimeout,
                onTimeout: () => throw const TimeoutException(),
              );
          break;
        case HttpMethod.delete:
          response = await _client
              .delete(uri, headers: requestHeaders, body: encodedBody)
              .timeout(
                AppConfig.connectionTimeout,
                onTimeout: () => throw const TimeoutException(),
              );
          break;
      }

      return _handleResponse<T>(response, fromJson);
    } on SocketException {
      throw const NoInternetException();
    } on TimeoutException {
      throw const TimeoutException();
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnknownException(message: e.toString(), originalError: e);
    }
  }

  /// Handle HTTP response
  ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(dynamic)? fromJson,
  ) {
    _logResponse(response);

    final statusCode = response.statusCode;
    Map<String, dynamic> jsonBody = {};

    try {
      if (response.body.isNotEmpty) {
        jsonBody = jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {
      // Response is not JSON
    }

    if (statusCode >= 200 && statusCode < 300) {
      return ApiResponse<T>.fromJson(jsonBody, fromJsonT: fromJson);
    }

    // Handle error responses
    final error = ApiError.fromJson(jsonBody, statusCode: statusCode);
    throw error.toException();
  }

  /// Log request (only in debug mode)
  void _logRequest(String method, String url, String? body) {
    if (EnvironmentConfig.enableLogging && kDebugMode) {
      debugPrint('═══════════════════════════════════════');
      debugPrint('📤 REQUEST: $method $url');
      if (body != null) {
        debugPrint('📦 BODY: $body');
      }
    }
  }

  /// Log response (only in debug mode)
  void _logResponse(http.Response response) {
    if (EnvironmentConfig.enableLogging && kDebugMode) {
      debugPrint('📥 RESPONSE: ${response.statusCode}');
      debugPrint('📦 BODY: ${response.body}');
      debugPrint('═══════════════════════════════════════');
    }
  }

  /// Dispose client
  void dispose() {
    _client.close();
  }
}
