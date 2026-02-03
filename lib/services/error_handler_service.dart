import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Centralized error handling service for the application
/// Provides consistent error messages and logging
class ErrorHandlerService {
  static final ErrorHandlerService _instance = ErrorHandlerService._internal();
  factory ErrorHandlerService() => _instance;
  ErrorHandlerService._internal();

  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  /// Handle API errors and return user-friendly messages
  String handleApiError(dynamic error, {String? context}) {
    if (!kReleaseMode) {
      _logger.e('API Error in $context', error: error);
    }

    if (error is NetworkException) {
      return 'No internet connection. Please check your network and try again.';
    } else if (error is TimeoutException) {
      return 'Request timed out. Please try again.';
    } else if (error is UnauthorizedException) {
      return 'Session expired. Please login again.';
    } else if (error is ServerException) {
      return 'Server error. Please try again later.';
    } else if (error is ValidationException) {
      return error.message ?? 'Invalid input. Please check your data.';
    } else if (error is NotFoundException) {
      return 'Requested resource not found.';
    }

    return 'Something went wrong. Please try again.';
  }

  /// Log informational messages (only in debug mode)
  void logInfo(String message, {Map<String, dynamic>? data}) {
    if (!kReleaseMode) {
      _logger.i(message);
    }
  }

  /// Log warning messages
  void logWarning(String message, {dynamic error, StackTrace? stackTrace}) {
    if (!kReleaseMode) {
      _logger.w(message, error: error, stackTrace: stackTrace);
    }
  }

  /// Log errors (always logged, even in release)
  void logError(
    String message, {
    dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
  }) {
    _logger.e(
      message,
      error: error,
      stackTrace: stackTrace,
      time: DateTime.now(),
    );

    // In production, send to remote logging service (Firebase Crashlytics, Sentry, etc.)
    if (kReleaseMode) {
      _sendToRemoteLogging(message, error, stackTrace, data);
    }
  }

  /// Log critical errors that require immediate attention
  void logCritical(
    String message, {
    dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
  }) {
    _logger.f(
      message,
      error: error,
      stackTrace: stackTrace,
      time: DateTime.now(),
    );

    // Always send critical errors to remote logging
    _sendToRemoteLogging(message, error, stackTrace, data, isCritical: true);
  }

  void _sendToRemoteLogging(
    String message,
    dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data, {
    bool isCritical = false,
  }) {
    // TODO: Implement remote logging integration
    // Example: FirebaseCrashlytics.instance.recordError(error, stackTrace);
    // Example: Sentry.captureException(error, stackTrace: stackTrace);
  }

  /// Sanitize sensitive data from logs
  Map<String, dynamic> sanitizeData(Map<String, dynamic> data) {
    final sanitized = Map<String, dynamic>.from(data);
    const sensitiveKeys = [
      'token',
      'password',
      'secret',
      'api_key',
      'apiKey',
      'authorization',
      'bearer',
    ];

    for (var key in sanitized.keys.toList()) {
      final lowerKey = key.toLowerCase();
      if (sensitiveKeys.any((s) => lowerKey.contains(s))) {
        sanitized[key] = '***REDACTED***';
      }
    }

    return sanitized;
  }
}

/// Custom exception classes for better error handling
class NetworkException implements Exception {
  final String? message;
  NetworkException([this.message]);
  @override
  String toString() => message ?? 'Network error occurred';
}

class TimeoutException implements Exception {
  final String? message;
  TimeoutException([this.message]);
  @override
  String toString() => message ?? 'Request timeout';
}

class UnauthorizedException implements Exception {
  final String? message;
  UnauthorizedException([this.message]);
  @override
  String toString() => message ?? 'Unauthorized access';
}

class ServerException implements Exception {
  final String? message;
  final int? statusCode;
  ServerException([this.message, this.statusCode]);
  @override
  String toString() => message ?? 'Server error (${statusCode ?? 'unknown'})';
}

class ValidationException implements Exception {
  final String? message;
  final Map<String, dynamic>? errors;
  ValidationException([this.message, this.errors]);
  @override
  String toString() => message ?? 'Validation error';
}

class NotFoundException implements Exception {
  final String? message;
  NotFoundException([this.message]);
  @override
  String toString() => message ?? 'Resource not found';
}
