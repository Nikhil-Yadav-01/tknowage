import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/data/result.dart';
import '../storage/token_storage.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';

/// Riverpod provider for the global Dio client
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );
  return dio;
});

/// Riverpod provider for ApiClient wrapper
final apiClientProvider = Provider<ApiClient>((ref) {
  final dio = ref.watch(dioProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final client = ApiClient(dio);
  final savedToken = tokenStorage.getAuthToken();
  if (savedToken != null && savedToken.isNotEmpty) {
    client.setAuthToken(savedToken);
  }
  return client;
});

/// Production-ready Dio Network Client with automatic envelope unwrapping,
/// Bearer token injection, and functional `Result<T>` error handling.
class ApiClient {
  final Dio _dio;
  String? _authToken;

  ApiClient(this._dio) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_authToken != null && _authToken!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          return handler.next(error);
        },
      ),
    );
  }

  /// Current active authentication token
  String? get authToken => _authToken;

  /// Sets or updates the active JWT Bearer token
  void setAuthToken(String? token) {
    _authToken = token;
  }

  /// Clears the token on logout
  void clearAuthToken() {
    _authToken = null;
  }

  /// Generic GET request
  Future<Result<T>> get<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      () => _dio.get(endpoint, queryParameters: queryParameters),
      parser,
    );
  }

  /// Generic POST request
  Future<Result<T>> post<T>({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      () => _dio.post(endpoint, data: data, queryParameters: queryParameters),
      parser,
    );
  }

  /// Generic PUT request
  Future<Result<T>> put<T>({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      () => _dio.put(endpoint, data: data, queryParameters: queryParameters),
      parser,
    );
  }

  /// Generic DELETE request
  Future<Result<T>> delete<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      () => _dio.delete(endpoint, queryParameters: queryParameters),
      parser,
    );
  }

  /// Multipart Form-Data Upload (for KYC, Book Cover, or Bulk Uploads)
  Future<Result<T>> postMultipart<T>({
    required String endpoint,
    required FormData formData,
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      () => _dio.post(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(contentType: 'multipart/form-data'),
      ),
      parser,
    );
  }

  /// Core request executor with automatic envelope unwrapping & error handling
  Future<Result<T>> _sendRequest<T>(
    Future<Response> Function() requestFn,
    T Function(dynamic data) parser,
  ) async {
    try {
      final response = await requestFn();
      final dynamic raw = response.data;

      // Transparently unwrap backend envelope patterns:
      // Pattern A & B: { "statusCode" / "status": 200, "data": ... }
      // Pattern C: { "success": true, "data": ... }
      dynamic payload = raw;
      if (raw is Map<String, dynamic> && raw.containsKey('data')) {
        payload = raw['data'];
      }

      return Result.success(parser(payload));
    } on DioException catch (e) {
      return _handleDioException<T>(e);
    } catch (e) {
      return Result.failure(e.toString(), e);
    }
  }

  /// Maps DioException to typed ApiException and Result.failure
  Result<T> _handleDioException<T>(DioException e) {
    final statusCode = e.response?.statusCode;
    String message = 'Network error occurred';

    if (e.response?.data is Map<String, dynamic>) {
      final data = e.response!.data as Map<String, dynamic>;
      message = data['message'] ?? data['error'] ?? message;
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Result.failure(
          'Connection timed out. Please try again.',
          const NetworkTimeoutException(),
        );

      case DioExceptionType.badResponse:
        if (statusCode == 401) {
          return Result.failure(
            message.isNotEmpty ? message : 'Unauthorized access. Please login again.',
            const NetworkUnauthorizedException(),
          );
        } else if (statusCode == 404) {
          return Result.failure(
            'Requested resource not found.',
            const NetworkNotFoundException(),
          );
        } else {
          return Result.failure(
            message,
            NetworkServerErrorException(message, statusCode),
          );
        }

      case DioExceptionType.connectionError:
        return Result.failure(
          'No internet connection available.',
          const NetworkNoInternetException(),
        );

      default:
        return Result.failure(message, e);
    }
  }
}
