/// Typed Network Exception Hierarchy
sealed class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => 'ApiException [$statusCode]: $message';
}

class NetworkNoInternetException extends ApiException {
  const NetworkNoInternetException([
    super.message = 'No internet connection available',
  ]);
}

class NetworkUnauthorizedException extends ApiException {
  const NetworkUnauthorizedException([
    super.message = 'Unauthorized access. Please login again.',
    super.statusCode = 401,
  ]);
}

class NetworkNotFoundException extends ApiException {
  const NetworkNotFoundException([
    super.message = 'Requested resource not found.',
    super.statusCode = 404,
  ]);
}

class NetworkValidationException extends ApiException {
  final Map<String, String> fieldErrors;

  const NetworkValidationException(
    String message, {
    this.fieldErrors = const {},
    int? statusCode = 400,
  }) : super(message, statusCode);
}

class NetworkServerErrorException extends ApiException {
  const NetworkServerErrorException([
    super.message = 'Server error occurred. Please try later.',
    super.statusCode = 500,
  ]);
}

class NetworkTimeoutException extends ApiException {
  const NetworkTimeoutException([
    super.message = 'Request timeout. Check your connection.',
  ]);
}
