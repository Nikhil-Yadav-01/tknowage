import 'dart:async';
import 'dart:io';

import '../network/api_exception.dart';

/// Centralized typed application failures.
///
/// Prevents leaking raw exceptions and technical stack traces to UI layers.
sealed class AppFailure {
  final String message;
  final Object? cause;

  const AppFailure(this.message, [this.cause]);

  /// Factory constructor to map any caught error/exception into a domain-safe [AppFailure].
  factory AppFailure.from(Object error) {
    if (error is AppFailure) {
      return error;
    }
    if (error is NetworkValidationException) {
      return ValidationFailure.fields(
        error.message,
        fieldErrors: error.fieldErrors,
        cause: error,
      );
    }
    if (error is NetworkNoInternetException || error is SocketException) {
      final msg = error is ApiException
          ? error.message
          : 'Unable to connect to the network. Please check your internet connection.';
      return NetworkFailure(msg, error);
    }
    if (error is NetworkTimeoutException || error is TimeoutException) {
      final msg = error is ApiException
          ? error.message
          : 'Request timed out. Please try again.';
      return TimeoutFailure(msg, error);
    }
    if (error is ApiException) {
      return ServerFailure(error.message, error.statusCode, error);
    }
    if (error is FormatException) {
      return DataParsingFailure(
        'Failed to process server response.',
        error,
      );
    }
    return UnknownFailure(
      'An unexpected error occurred. Please try again.',
      error,
    );
  }

  /// Maps a functional Result failure `(message, exception)` directly into a typed [AppFailure].
  factory AppFailure.fromResult(String message, [Object? exception]) {
    if (exception is AppFailure) return exception;
    if (exception is NetworkValidationException) {
      return ValidationFailure.fields(
        exception.message.isNotEmpty ? exception.message : message,
        fieldErrors: exception.fieldErrors,
        cause: exception,
      );
    }
    if (exception is NetworkNoInternetException) {
      return NetworkFailure(
        message.isNotEmpty ? message : exception.message,
        exception,
      );
    }
    if (exception is NetworkTimeoutException) {
      return TimeoutFailure(
        message.isNotEmpty ? message : exception.message,
        exception,
      );
    }
    if (exception is ApiException) {
      return ServerFailure(
        message.isNotEmpty ? message : exception.message,
        exception.statusCode,
        exception,
      );
    }
    if (exception != null) {
      final mapped = AppFailure.from(exception);
      if (mapped is! UnknownFailure) return mapped;
    }
    return ServerFailure(
      message.isNotEmpty ? message : 'Request failed. Please try again.',
      null,
      exception,
    );
  }

  @override
  String toString() => '$runtimeType: $message';
}

/// Network-related failure (offline, DNS lookup failed, connection refused).
class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message, [super.cause]);
}

/// Request timeout failure.
class TimeoutFailure extends AppFailure {
  const TimeoutFailure(super.message, [super.cause]);
}

/// Server responded with an error (e.g., 500, 502, 401, 404).
class ServerFailure extends AppFailure {
  final int? statusCode;
  const ServerFailure(super.message, [this.statusCode, super.cause]);
}

/// Local cache / persistent storage failure.
class CacheFailure extends AppFailure {
  const CacheFailure(super.message, [super.cause]);
}

/// Data format or JSON parsing failure.
class DataParsingFailure extends AppFailure {
  const DataParsingFailure(super.message, [super.cause]);
}

/// Client-side or server-mapped field validation failure.
class ValidationFailure extends AppFailure {
  final Map<String, String> fieldErrors;

  const ValidationFailure(
    super.message, [
    super.cause,
    this.fieldErrors = const {},
  ]);

  const ValidationFailure.fields(
    String message, {
    required this.fieldErrors,
    Object? cause,
  }) : super(message, cause);
}

/// Unspecified / generic fallback failure.
class UnknownFailure extends AppFailure {
  const UnknownFailure([
    super.message = 'An unexpected error occurred.',
    super.cause,
  ]);
}
