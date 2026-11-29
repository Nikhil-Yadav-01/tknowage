import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/core/network/api_exception.dart';
import 'package:tknowage/core/storage/token_storage.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/presentation/providers/auth_session_provider.dart';

/// Custom Mock Adapter to simulate backend HTTP responses
class MockDioAdapter implements HttpClientAdapter {
  int responseStatusCode = 200;
  dynamic responseData = {'data': {}};
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    if (responseStatusCode >= 400) {
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: responseStatusCode,
          data: responseData,
        ),
        type: DioExceptionType.badResponse,
      );
    }

    return ResponseBody.fromString(
      '{"data": "success"}',
      responseStatusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const testUser = AuthUser(
    id: 'user_401',
    name: 'Test 401 User',
    email: 'user401@example.com',
    phoneNumber: '+91 99999 88888',
    token: 'jwt_expired_token',
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TokenStorage.reset();
  });

  group('ApiClient 401 Interceptor Tests', () {
    test('clears authToken and invokes onUnauthorized on HTTP 401', () async {
      int unauthorizedCallCount = 0;
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
      final adapter = MockDioAdapter()
        ..responseStatusCode = 401
        ..responseData = {'message': 'Token has expired'};
      dio.httpClientAdapter = adapter;

      final client = ApiClient(
        dio,
        onUnauthorized: () {
          unauthorizedCallCount++;
        },
      );
      client.setAuthToken('expired_token_123');

      expect(client.authToken, 'expired_token_123');

      final result = await client.get(
        endpoint: ApiEndpoints.userListedBooks,
        parser: (data) => data,
      );

      expect(result.isFailure, isTrue);
      expect(result.exceptionOrNull, isA<NetworkUnauthorizedException>());
      expect(client.authToken, isNull);
      expect(unauthorizedCallCount, 1);
    });

    test('does NOT trigger onUnauthorized when login endpoint returns 401', () async {
      int unauthorizedCallCount = 0;
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
      final adapter = MockDioAdapter()
        ..responseStatusCode = 401
        ..responseData = {'message': 'Invalid credentials'};
      dio.httpClientAdapter = adapter;

      final client = ApiClient(
        dio,
        onUnauthorized: () {
          unauthorizedCallCount++;
        },
      );
      client.setAuthToken('pre_token');

      final result = await client.post(
        endpoint: ApiEndpoints.login,
        data: {'username': 'wrong', 'password': 'bad'},
        parser: (data) => data,
      );

      expect(result.isFailure, isTrue);
      // Login endpoint 401 should NOT trigger session expiration logout
      expect(unauthorizedCallCount, 0);
      expect(client.authToken, 'pre_token');
    });

    test('debounces multiple parallel 401 responses to a single onUnauthorized call', () async {
      int unauthorizedCallCount = 0;
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
      final adapter = MockDioAdapter()
        ..responseStatusCode = 401
        ..responseData = {'message': 'Token expired'};
      dio.httpClientAdapter = adapter;

      final client = ApiClient(
        dio,
        onUnauthorized: () {
          unauthorizedCallCount++;
        },
      );
      client.setAuthToken('expired_token_batch');

      // Trigger 4 parallel requests that all receive 401 simultaneously
      await Future.wait([
        client.get(endpoint: ApiEndpoints.userListedBooks, parser: (d) => d),
        client.get(endpoint: ApiEndpoints.cartGet, parser: (d) => d),
        client.get(endpoint: ApiEndpoints.wishlistGet, parser: (d) => d),
        client.get(endpoint: ApiEndpoints.addressGet, parser: (d) => d),
      ]);

      expect(client.authToken, isNull);
      expect(unauthorizedCallCount, 1);
    });
  });

  group('Riverpod Session & 401 Auto-Logout Integration', () {
    test('401 automatically resets AuthSession to guest and purges TokenStorage', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = TokenStorage.withPrefs(prefs);
      await storage.saveAuthData(token: 'jwt_to_expire', user: testUser);

      final adapter = MockDioAdapter()
        ..responseStatusCode = 401
        ..responseData = {'message': 'Session expired'};

      final testDio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          dioProvider.overrideWithValue(testDio),
        ],
      );
      addTearDown(container.dispose);

      // Verify authenticated before request
      expect(container.read(authSessionProvider).isAuthenticated, isTrue);
      expect(storage.getAuthToken(), 'jwt_to_expire');

      // Execute request via apiClientProvider
      final client = container.read(apiClientProvider);
      final result = await client.get(
        endpoint: ApiEndpoints.userListedBooks,
        parser: (d) => d,
      );

      expect(result.isFailure, isTrue);

      // Verify session was reset to unauthenticated and storage was purged
      final session = container.read(authSessionProvider);
      expect(session.isAuthenticated, isFalse);
      expect(session.isUnauthenticated, isTrue);
      expect(session.isGuest, isFalse);
      expect(storage.getAuthToken(), isNull);
      expect(client.authToken, isNull);
    });

    test('401 during guest session preserves guest browsing without logging out', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final storage = TokenStorage.withPrefs(prefs);
      await storage.setGuest(true);

      final adapter = MockDioAdapter()
        ..responseStatusCode = 401
        ..responseData = {'message': 'Unauthorized'};

      final testDio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          dioProvider.overrideWithValue(testDio),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(authSessionProvider).isGuestSession, isTrue);

      final client = container.read(apiClientProvider);
      await client.get(
        endpoint: ApiEndpoints.nearbyBooks,
        parser: (d) => d,
      );

      expect(container.read(authSessionProvider).isGuestSession, isTrue);
      expect(storage.isGuest, isTrue);
    });
  });
}
