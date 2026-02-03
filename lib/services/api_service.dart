import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'error_handler_service.dart';

/// Centralized API service with retry logic, timeout handling, and error management
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final ErrorHandlerService _errorHandler = ErrorHandlerService();
  final String _baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';
  static const Duration _defaultTimeout = Duration(seconds: 30);
  static const int _maxRetries = 3;

  /// GET request with automatic retry and error handling
  Future<http.Response> get(
    String endpoint, {
    Map<String, String>? headers,
    Duration? timeout,
    int maxRetries = _maxRetries,
  }) async {
    return _executeWithRetry(
      () => http.get(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
      ).timeout(timeout ?? _defaultTimeout),
      maxRetries: maxRetries,
      context: 'GET $endpoint',
    );
  }

  /// POST request with automatic retry and error handling
  Future<http.Response> post(
    String endpoint, {
    Map<String, String>? headers,
    dynamic body,
    Duration? timeout,
    int maxRetries = _maxRetries,
  }) async {
    return _executeWithRetry(
      () => http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ).timeout(timeout ?? _defaultTimeout),
      maxRetries: maxRetries,
      context: 'POST $endpoint',
    );
  }

  /// PUT request with automatic retry and error handling
  Future<http.Response> put(
    String endpoint, {
    Map<String, String>? headers,
    dynamic body,
    Duration? timeout,
    int maxRetries = _maxRetries,
  }) async {
    return _executeWithRetry(
      () => http.put(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ).timeout(timeout ?? _defaultTimeout),
      maxRetries: maxRetries,
      context: 'PUT $endpoint',
    );
  }

  /// DELETE request with automatic retry and error handling
  Future<http.Response> delete(
    String endpoint, {
    Map<String, String>? headers,
    Duration? timeout,
    int maxRetries = _maxRetries,
  }) async {
    return _executeWithRetry(
      () => http.delete(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
      ).timeout(timeout ?? _defaultTimeout),
      maxRetries: maxRetries,
      context: 'DELETE $endpoint',
    );
  }

  /// Execute HTTP request with exponential backoff retry logic
  Future<http.Response> _executeWithRetry(
    Future<http.Response> Function() request, {
    required int maxRetries,
    required String context,
  }) async {
    int retryCount = 0;
    Duration delay = const Duration(milliseconds: 500);

    while (true) {
      try {
        final response = await request();
        _handleResponseStatus(response, context);
        return response;
      } on TimeoutException {
        _errorHandler.logWarning('Request timeout: $context');
        throw TimeoutException('Request timed out');
      } on SocketException {
        if (retryCount >= maxRetries) {
          _errorHandler.logError('Network error after $maxRetries retries: $context');
          throw NetworkException('No internet connection');
        }
        retryCount++;
        _errorHandler.logWarning('Network error, retrying ($retryCount/$maxRetries): $context');
        await Future.delayed(delay);
        delay *= 2; // Exponential backoff
      } catch (error, stackTrace) {
        _errorHandler.logError(
          'API request failed: $context',
          error: error,
          stackTrace: stackTrace,
        );
        rethrow;
      }
    }
  }

  /// Handle HTTP response status codes
  void _handleResponseStatus(http.Response response, String context) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return; // Success
    }

    final statusCode = response.statusCode;
    String message;

    try {
      final body = jsonDecode(response.body);
      message = body['message'] ?? body['error'] ?? 'Unknown error';
    } catch (_) {
      message = 'Server error';
    }

    _errorHandler.logWarning(
      'HTTP $statusCode: $context',
      error: message,
    );

    switch (statusCode) {
      case 400:
        throw ValidationException(message);
      case 401:
      case 403:
        throw UnauthorizedException(message);
      case 404:
        throw NotFoundException(message);
      case >= 500:
        throw ServerException(message, statusCode);
      default:
        throw ServerException(message, statusCode);
    }
  }

  /// Build headers with authorization token
  Map<String, String> buildHeaders({
    String? token,
    bool includeContentType = true,
  }) {
    final headers = <String, String>{};
    
    if (includeContentType) {
      headers['Content-Type'] = 'application/json';
    }
    
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  /// Parse JSON response safely
  Map<String, dynamic>? parseJsonResponse(http.Response response) {
    try {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (error) {
      _errorHandler.logError('Failed to parse JSON response', error: error);
      return null;
    }
  }

  /// Parse JSON list response safely
  List<dynamic>? parseJsonListResponse(http.Response response) {
    try {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body) as List<dynamic>;
    } catch (error) {
      _errorHandler.logError('Failed to parse JSON list response', error: error);
      return null;
    }
  }
}
