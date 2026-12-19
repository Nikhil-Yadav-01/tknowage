import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_session_provider.dart';
import '../../shared/data/result.dart';
import '../navigation/app_navigator.dart';
import '../storage/token_storage.dart';
import '../utils/app_logger.dart';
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
  final client = ApiClient(
    dio,
    onUnauthorized: () {
      if (!ref.read(authSessionProvider).isAuthenticated) return;
      ref.read(authSessionProvider.notifier).logout();
      AppNavigator.handleSessionExpired();
    },
  );
  final savedToken = tokenStorage.getAuthToken();
  if (savedToken != null && savedToken.isNotEmpty) {
    client.setAuthToken(savedToken);
  }
  return client;
});

/// Raw binary payload returned by authenticated download endpoints.
class DownloadedFile {
  final Uint8List bytes;
  final String contentType;
  final String? fileName;

  const DownloadedFile({
    required this.bytes,
    required this.contentType,
    this.fileName,
  });
}

/// Production-ready Dio Network Client with automatic envelope unwrapping,
/// ASP.NET Core validation error extraction, Bearer token injection,
/// and HTTP 401 session expiration handling.
class ApiClient {
  final Dio _dio;
  String? _authToken;
  final void Function()? onUnauthorized;
  bool _isHandling401 = false;

  ApiClient(this._dio, {this.onUnauthorized}) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final hasExplicitAuth = options.headers.containsKey('Authorization');
          if (!hasExplicitAuth && _authToken != null && _authToken!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          if (error.response?.statusCode == 401) {
            _triggerUnauthorized(error.requestOptions.path);
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Triggers unauthorized auto-logout lifecycle if response is HTTP 401
  /// and the request was not to an unauthenticated auth endpoint.
  void _triggerUnauthorized(String path) {
    final isAuthEndpoint = path.contains(ApiEndpoints.login) ||
        path.contains(ApiEndpoints.register) ||
        path.contains(ApiEndpoints.sendOtp) ||
        path.contains(ApiEndpoints.verifyOtp) ||
        path.contains(ApiEndpoints.forgetPassword) ||
        path.contains(ApiEndpoints.roles) ||
        path.contains(ApiEndpoints.checkReferralCode);

    if (isAuthEndpoint) return;

    clearAuthToken();

    if (!_isHandling401) {
      _isHandling401 = true;
      AppLogger.warning(
        'HTTP 401 Unauthorized received for $path. Triggering auto-logout.',
        tag: 'NETWORK',
      );
      try {
        onUnauthorized?.call();
      } finally {
        Future.delayed(const Duration(seconds: 2), () {
          _isHandling401 = false;
        });
      }
    }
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
    Map<String, String>? headers,
    bool unwrapData = true,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      endpoint: endpoint,
      requestFn: () => _dio.get(
        endpoint,
        queryParameters: queryParameters,
        options: headers != null ? Options(headers: headers) : null,
      ),
      unwrapData: unwrapData,
      parser: parser,
    );
  }

  /// Authenticated binary GET download (e.g. PDF/HTML invoice files).
  Future<Result<DownloadedFile>> getBytes({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        endpoint,
        queryParameters: queryParameters,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'Accept': '*/*',
            ...?headers,
          },
        ),
      );

      final statusCode = response.statusCode ?? 0;
      final rawBytes = response.data;
      if (statusCode < 200 || statusCode >= 300) {
        final decodedText = rawBytes != null && rawBytes.isNotEmpty
            ? utf8.decode(rawBytes, allowMalformed: true)
            : null;
        return _failureFromBody<DownloadedFile>(statusCode, decodedText);
      }

      if (rawBytes == null || rawBytes.isEmpty) {
        return Result.failure(
          'Invoice file is empty or unavailable.',
          NetworkServerErrorException(
            'Invoice file is empty or unavailable.',
            statusCode,
          ),
        );
      }

      final contentType =
          (response.headers.value('content-type') ?? 'application/pdf')
              .split(';')
              .first
              .trim();
      final disposition = response.headers.value('content-disposition');
      final fileName = _parseContentDispositionFilename(disposition);

      if (contentType.toLowerCase().contains('application/json')) {
        final decodedText = utf8.decode(rawBytes, allowMalformed: true);
        final decoded = _decodeIfJsonString(decodedText);
        if (decoded is Map<String, dynamic> &&
            decoded['success'] == false) {
          return _failureFromBody<DownloadedFile>(statusCode, decoded);
        }
      }

      return Result.success(
        DownloadedFile(
          bytes: Uint8List.fromList(rawBytes),
          contentType: contentType.isNotEmpty ? contentType : 'application/pdf',
          fileName: fileName,
        ),
      );
    } on DioException catch (e) {
      if (e.response?.data is List<int>) {
        final bytes = e.response!.data as List<int>;
        final text = bytes.isNotEmpty
            ? utf8.decode(bytes, allowMalformed: true)
            : null;
        return _failureFromBody<DownloadedFile>(e.response?.statusCode, text);
      }
      return _handleDioException<DownloadedFile>(e);
    } catch (e) {
      return Result.failure(e.toString(), e);
    }
  }

  static String? _parseContentDispositionFilename(String? header) {
    if (header == null || header.trim().isEmpty) return null;
    final utf8Match = RegExp(
      r"filename\*\s*=\s*UTF-8''([^;\r\n]+)",
      caseSensitive: false,
    ).firstMatch(header);
    if (utf8Match != null) {
      return Uri.decodeComponent(utf8Match.group(1)!.trim());
    }
    final plainMatch = RegExp(
      r'filename\s*=\s*"?([^";\r\n]+)"?',
      caseSensitive: false,
    ).firstMatch(header);
    return plainMatch?.group(1)?.trim();
  }

  /// Generic POST request
  Future<Result<T>> post<T>({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool unwrapData = true,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      endpoint: endpoint,
      requestFn: () => _dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: headers != null ? Options(headers: headers) : null,
      ),
      unwrapData: unwrapData,
      parser: parser,
    );
  }

  /// Generic PUT request
  Future<Result<T>> put<T>({
    required String endpoint,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool unwrapData = true,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      endpoint: endpoint,
      requestFn: () => _dio.put(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: headers != null ? Options(headers: headers) : null,
      ),
      unwrapData: unwrapData,
      parser: parser,
    );
  }

  /// Generic DELETE request
  Future<Result<T>> delete<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    bool unwrapData = true,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      endpoint: endpoint,
      requestFn: () => _dio.delete(
        endpoint,
        queryParameters: queryParameters,
        options: headers != null ? Options(headers: headers) : null,
      ),
      unwrapData: unwrapData,
      parser: parser,
    );
  }

  /// Multipart Form-Data Upload (for KYC, Book Cover, or Bulk Uploads)
  Future<Result<T>> postMultipart<T>({
    required String endpoint,
    required FormData formData,
    Map<String, dynamic>? queryParameters,
    bool unwrapData = true,
    required T Function(dynamic data) parser,
  }) async {
    return _sendRequest(
      endpoint: endpoint,
      requestFn: () => _dio.post(
        endpoint,
        data: formData,
        queryParameters: queryParameters,
        options: Options(contentType: 'multipart/form-data'),
      ),
      unwrapData: unwrapData,
      parser: parser,
    );
  }

  /// Core request executor with automatic envelope unwrapping & error handling
  Future<Result<T>> _sendRequest<T>({
    required String endpoint,
    required Future<Response> Function() requestFn,
    required bool unwrapData,
    required T Function(dynamic data) parser,
  }) async {
    try {
      final response = await requestFn();
      final dynamic raw = _decodeIfJsonString(response.data);

      // Detect envelope-level business/validation failures returned inside HTTP 200
      if (raw is Map<String, dynamic>) {
        final dynamic innerStatus = raw['statusCode'] ?? raw['status'];
        final int? numericStatus =
            innerStatus is num ? innerStatus.toInt() : null;
        final bool isFailureFlag = raw['success'] == false;
        final bool isErrorStatus = numericStatus != null && numericStatus >= 400;

        if (isFailureFlag || isErrorStatus) {
          final int effectiveCode = numericStatus ?? 400;
          if (effectiveCode == 401) {
            _triggerUnauthorized(endpoint);
          }
          return _failureFromBody<T>(effectiveCode, raw);
        }
      }

      // Transparently unwrap backend envelope patterns when requested:
      // Pattern A & B: { "statusCode" / "status": 200, "data": ... }
      // Pattern C: { "success": true, "data": ... }
      dynamic payload = raw;
      if (unwrapData && raw is Map<String, dynamic> && raw.containsKey('data')) {
        payload = raw['data'];
      }

      return Result.success(parser(payload));
    } on DioException catch (e) {
      return _handleDioException<T>(e);
    } catch (e) {
      return Result.failure(e.toString(), e);
    }
  }

  dynamic _decodeIfJsonString(dynamic raw) {
    if (raw is String && raw.trim().startsWith('{')) {
      try {
        return jsonDecode(raw);
      } catch (_) {}
    }
    return raw;
  }

  Result<T> _failureFromBody<T>(int? statusCode, dynamic rawData) {
    final decoded = _decodeIfJsonString(rawData);
    String message = 'Request failed';
    Map<String, String> fieldErrors = const {};

    if (decoded is Map<String, dynamic>) {
      fieldErrors = _extractFieldErrors(decoded);
      final dynamic candidate =
          decoded['message'] ?? decoded['error'] ?? decoded['title'];
      if (candidate is String && candidate.trim().isNotEmpty) {
        message = candidate.trim();
      }
      if ((message == 'Request failed' ||
              message.startsWith('One or more validation errors')) &&
          fieldErrors.isNotEmpty) {
        message = fieldErrors.values.first;
      }
    }

    if (statusCode == 401) {
      return Result.failure(
        message != 'Request failed'
            ? message
            : 'Unauthorized access. Please login again.',
        NetworkUnauthorizedException(
          message != 'Request failed'
              ? message
              : 'Unauthorized access. Please login again.',
        ),
      );
    }

    if (statusCode == 404) {
      return Result.failure(
        message != 'Request failed' ? message : 'Requested resource not found.',
        NetworkNotFoundException(
          message != 'Request failed' ? message : 'Requested resource not found.',
        ),
      );
    }

    if (statusCode == 400 ||
        statusCode == 409 ||
        statusCode == 422 ||
        fieldErrors.isNotEmpty) {
      return Result.failure(
        message,
        NetworkValidationException(
          message,
          fieldErrors: fieldErrors,
          statusCode: statusCode ?? 400,
        ),
      );
    }

    return Result.failure(
      message,
      NetworkServerErrorException(message, statusCode ?? 500),
    );
  }

  /// Extracts field-level error mappings from ASP.NET ProblemDetails or custom payloads.
  Map<String, String> _extractFieldErrors(Map<String, dynamic> data) {
    final Map<String, String> result = {};
    final dynamic errors = data['errors'];
    if (errors is Map) {
      for (final entry in errors.entries) {
        final key = entry.key.toString().trim().toLowerCase();
        final value = entry.value;
        if (value is List && value.isNotEmpty) {
          result[key] = value.first.toString().trim();
        } else if (value != null && value.toString().trim().isNotEmpty) {
          result[key] = value.toString().trim();
        }
      }
    } else if (errors is List && errors.isNotEmpty) {
      result['_general'] = errors.first.toString().trim();
    }
    return result;
  }

  /// Maps DioException to typed ApiException and Result.failure
  Result<T> _handleDioException<T>(DioException e) {
    final statusCode = e.response?.statusCode;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Result.failure(
          'Connection timed out. Please try again.',
          const NetworkTimeoutException(),
        );

      case DioExceptionType.badResponse:
        return _failureFromBody<T>(statusCode, e.response?.data);

      case DioExceptionType.connectionError:
        return Result.failure(
          'No internet connection available.',
          const NetworkNoInternetException(),
        );

      default:
        final decoded = _decodeIfJsonString(e.response?.data);
        String message = 'Network error occurred';
        if (decoded is Map<String, dynamic>) {
          message = (decoded['message'] ?? decoded['error'] ?? message)
              .toString();
        }
        return Result.failure(message, e);
    }
  }
}
