import '../../shared/data/result.dart';
import '../utils/app_logger.dart';

/// Standardized Network API Client Wrapper
class ApiClient {
  final String baseUrl;
  final String? authToken;

  const ApiClient({required this.baseUrl, this.authToken});

  /// Executes HTTP request safely returning a `Result<T>`
  Future<Result<T>> request<T>({
    required String endpoint,
    required String method,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
    required T Function(Map<String, dynamic> json) parser,
  }) async {
    try {
      AppLogger.debug('[$method] $baseUrl$endpoint', tag: 'API_CLIENT');

      // Placeholder for HTTP/Dio request execution logic
      // e.g. final response = await http.get(Uri.parse('$baseUrl$endpoint'));

      return Result.failure(
        'API Integration Template - connect your HTTP or Dio client here',
      );
    } catch (e, stack) {
      AppLogger.error('API Error on $endpoint', error: e, stackTrace: stack);
      return Result.failure(e.toString(), e);
    }
  }
}
