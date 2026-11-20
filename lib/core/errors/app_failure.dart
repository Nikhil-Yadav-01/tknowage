import 'dart:async';
import 'dart:io';

/// Centralized typed application failures.
///
/// Prevents leaking raw exceptions and technical stack traces to UI layers.
sealed class AppFailure {
  final String message;
  final Object? cause;

  const AppFailure(this.message, [this.cause]);

  /// Factory constructor to map any caught error/exception into a domain-safe [AppFailure].
  factory AppFailure.from(Object error) {
    if (error is SocketException) {
      return NetworkFailure(
        'Unable to connect to the network. Please check your internet connection.',
        error,
      );
    }
    if (error is TimeoutException) {
      return TimeoutFailure(
        'Request timed out. Please try again.',
        error,
      );
    }
    if (error is FormatException) {
      return DataParsingFailure(
        'Failed to process server response.',
        error,
      );
    }
    if (error is AppFailure) {
      return error;
    }
    return UnknownFailure(
      'An unexpected error occurred. Please try again.',
      error,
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

/// Server responded with an error (e.g., 500, 502, 400).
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

/// Client-side or form validation failure.
class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, [super.cause]);
}

/// Unspecified / generic fallback failure.
class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message = 'An unexpected error occurred.', super.cause]);
}
