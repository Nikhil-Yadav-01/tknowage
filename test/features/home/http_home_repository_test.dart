import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/core/utils/app_formatters.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/home/data/repositories/http_home_repository.dart';
import 'package:tknowage/features/home/domain/models/dashboard_item.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeHomeHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, _RouteResponder> _responders = {};

  void on(
    String pathSubstring, {
    int statusCode = 200,
    dynamic body,
  }) {
    _responders[pathSubstring] = (_) => ResponseBody.fromString(
          jsonEncode(body ?? {'statusCode': statusCode, 'data': []}),
          statusCode,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
  }

  void onError(
    String pathSubstring, {
    required int statusCode,
    dynamic body,
  }) {
    _responders[pathSubstring] = (options) {
      throw DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: statusCode,
          data: body ?? {'statusCode': statusCode, 'message': 'Server failure'},
        ),
        type: DioExceptionType.badResponse,
      );
    };
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    for (final entry in _responders.entries) {
      if (options.path.contains(entry.key)) {
        return entry.value(options);
      }
    }
    return ResponseBody.fromString(
      jsonEncode({'statusCode': 200, 'data': []}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _FakeHomeHttpAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    adapter = _FakeHomeHttpAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio);
  });

  group('HttpHomeRepository Tests', () {
    test(
      'authenticated Reader resolves only isDefault active address and assembles live feed',
      () async {
        apiClient.setAuthToken('user_jwt_123');
        const readerUser = AuthUser(
          id: 'u1',
          name: 'Aarav Sharma',
          email: 'aarav@example.com',
          phoneNumber: '9876543210',
          token: 'user_jwt_123',
          roleId: 1,
        );

        adapter.on(ApiEndpoints.addressGet, body: {
          'statusCode': 200,
          'data': [
            {
              'id': 1,
              'addressLine1': 'Old Street',
              'city': 'Jaipur',
              'state': 'Rajasthan',
              'latitude': 26.9124,
              'longitude': 75.7873,
              'isDefault': false,
            },
            {
              'id': 2,
              'addressLine1': 'Indiranagar 100ft Rd',
              'city': 'Bengaluru',
              'state': 'Karnataka',
              'latitude': 12.9716,
              'longitude': 77.6412,
              'isDefault': true,
            },
          ],
        });

        adapter.on(ApiEndpoints.nearbyBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 101,
              'listingId': 501,
              'title': 'Atomic Habits',
              'author': 'James Clear',
              'coverImage': 'https://example.com/atomic.jpg',
              'price': 499.0,
              'rentPerDay': 35.0,
            },
            {
              'bookId': 102,
              'listingId': 502,
              'title': 'Clean Architecture',
              'author': 'Robert C. Martin',
              'coverImage': 'https://example.com/clean.jpg',
              'price': 799.0,
              'rentPerDay': 75.0,
            },
          ],
        });

        adapter.on(ApiEndpoints.getMemberships, body: {
          'success': true,
          'data': [
            {
              'planId': 2,
              'planName': 'Gold',
              'price': 299.0,
              'billingCycle': 'MONTHLY',
              'durationInMonths': 1,
              'isActive': true,
            },
            {
              'planId': 1,
              'planName': 'Silver',
              'price': 149.0,
              'billingCycle': 'MONTHLY',
              'durationInMonths': 1,
              'isActive': true,
            },
          ],
        });

        adapter.on(ApiEndpoints.readerDashboard, body: {
          'statusCode': 200,
          'data': {
            'totalBooksRead': 14,
            'activeRentals': 2,
            'wishlistCount': 5,
            'currentTier': 'Gold',
            'remainingRentalQuota': 3,
          },
        });

        adapter.on(ApiEndpoints.wishlistGet, body: {
          'statusCode': 200,
          'data': [
            {'id': 1, 'bookId': 102, 'listingId': 502},
          ],
        });

        adapter.on(ApiEndpoints.userOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderNo': 'ORD-901',
              'status': 'Active',
              'items': [
                {
                  'listingId': 801,
                  'bookId': 301,
                  'title': 'Deep Work',
                  'author': 'Cal Newport',
                  'coverImage': 'https://example.com/deep.jpg',
                  'rentPerDay': 25.0,
                  'transactionTypeName': 'Rent',
                  'status': 'Active',
                },
              ],
            },
          ],
        });

        final repo = HttpHomeRepository(
          apiClient,
          currentUser: () => readerUser,
          isGuestSession: () => false,
        );

        final feed = await repo.getHomeFeed();

        final nearbyReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.nearbyBooks));
        expect(nearbyReq.queryParameters['lat'], 12.9716);
        expect(nearbyReq.queryParameters['lon'], 77.6412);

        expect(feed.activeLocationLabel, 'Indiranagar 100ft Rd, Bengaluru');
        expect(feed.membershipTierLabel, 'GOLD');
        expect(
          feed.heroBannerSubtitle,
          'Starting from just ${AppFormatters.rupeeSymbol}149/month.',
        );
        expect(feed.dashboardItems.length, 4);
        expect(feed.dashboardItems[2].type, DashboardItemType.wishlist);
        expect(feed.trendingBooks.length, 2);
        expect(feed.trendingBooks.first.bookId, 101);
        expect(feed.favoriteTrendingIndices, {1});
        expect(feed.affordableBooks.length, 1);
        expect(feed.affordableBooks.first.title, 'Atomic Habits');
        expect(feed.continueReadingBook?.title, 'Deep Work');
        expect(feed.continueReadingProgress, isNull);
        expect(feed.partnerCafes, isEmpty);
        expect(feed.communityBooks, isEmpty);
      },
    );

    test(
      'falls back to Auth/Profile registration address when UserAddress/get is empty',
      () async {
        apiClient.setAuthToken('user_jwt_123');
        const readerUser = AuthUser(
          id: 'u2',
          name: 'Meera Nair',
          email: 'meera@example.com',
          phoneNumber: '9876543211',
          token: 'user_jwt_123',
          roleId: 1,
        );

        adapter.on(ApiEndpoints.addressGet, body: {
          'statusCode': 200,
          'data': [],
        });
        adapter.on(ApiEndpoints.profile, body: {
          'statusCode': 200,
          'data': {
            'city': 'Pune',
            'state': 'Maharashtra',
            'latitude': 18.5204,
            'longitude': 73.8567,
          },
        });
        adapter.on(ApiEndpoints.nearbyBooks, body: {
          'statusCode': 200,
          'data': [],
        });

        final repo = HttpHomeRepository(
          apiClient,
          currentUser: () => readerUser,
          isGuestSession: () => false,
        );

        final feed = await repo.getHomeFeed();
        final nearbyReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.nearbyBooks));

        expect(nearbyReq.queryParameters['lat'], 18.5204);
        expect(nearbyReq.queryParameters['lon'], 73.8567);
        expect(feed.activeLocationLabel, 'Pune, Maharashtra');
      },
    );

    test(
      'Seller / Lister role fetches user-listed-books and SellerReport dashboard cards',
      () async {
        apiClient.setAuthToken('seller_jwt');
        const listerUser = AuthUser(
          id: 's1',
          name: 'Vikram Lister',
          email: 'vikram@example.com',
          phoneNumber: '9876543222',
          token: 'seller_jwt',
          roleId: 2,
        );

        adapter.on(ApiEndpoints.addressGet, body: {'statusCode': 200, 'data': []});
        adapter.on(ApiEndpoints.profile, body: {'statusCode': 200, 'data': {}});
        adapter.on(ApiEndpoints.nearbyBooks, body: {'statusCode': 200, 'data': []});
        adapter.on(ApiEndpoints.userListedBooks, body: {
          'statusCode': 200,
          'data': [
            {'listingId': 1},
            {'listingId': 2},
            {'listingId': 3},
          ],
        });
        adapter.on(ApiEndpoints.sellerRentals, body: {
          'statusCode': 200,
          'data': {'totalCount': 4},
        });
        adapter.on(ApiEndpoints.sellerRevenue, body: {
          'statusCode': 200,
          'data': {'totalAmount': 2450.0},
        });

        final repo = HttpHomeRepository(
          apiClient,
          currentUser: () => listerUser,
          isGuestSession: () => false,
        );

        final feed = await repo.getHomeFeed();

        expect(feed.dashboardItems.length, 3);
        expect(feed.dashboardItems[0].type, DashboardItemType.listed);
        expect(feed.dashboardItems[0].value, '3');
        expect(feed.dashboardItems[1].value, '4');
        expect(
          feed.dashboardItems[2].value,
          '${AppFormatters.rupeeSymbol}2450',
        );
      },
    );

    test(
      'Guest mode uses ApiEndpoints.guestBearerToken for nearby & memberships and skips protected endpoints',
      () async {
        adapter.on(ApiEndpoints.nearbyBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 10,
              'listingId': 20,
              'title': 'Dune',
              'author': 'Frank Herbert',
              'coverImage': 'https://example.com/dune.jpg',
              'price': 399.0,
              'rentPerDay': 29.0,
            },
          ],
        });
        adapter.on(ApiEndpoints.getMemberships, body: {
          'success': true,
          'data': [],
        });

        final repo = HttpHomeRepository(
          apiClient,
          currentUser: () => null,
          isGuestSession: () => true,
        );

        final feed = await repo.getHomeFeed();

        final nearbyReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.nearbyBooks));
        expect(
          nearbyReq.headers['Authorization'],
          'Bearer ${ApiEndpoints.guestBearerToken}',
        );
        expect(
          adapter.requests.any((r) => r.path.contains(ApiEndpoints.readerDashboard)),
          isFalse,
        );
        expect(
          adapter.requests.any((r) => r.path.contains(ApiEndpoints.wishlistGet)),
          isFalse,
        );
        expect(
          adapter.requests.any((r) => r.path.contains(ApiEndpoints.addressGet)),
          isFalse,
        );

        expect(feed.dashboardItems, isEmpty);
        expect(feed.continueReadingBook, isNull);
        expect(feed.trendingBooks.length, 1);
        expect(feed.heroBannerSubtitle, isNull);

        await expectLater(
          repo.toggleFavoriteTrending(0),
          throwsA(
            isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );

    test(
      'toggleFavoriteTrending sends listingId on add and bookId on remove',
      () async {
        apiClient.setAuthToken('user_jwt_123');
        const readerUser = AuthUser(
          id: 'u1',
          name: 'Aarav',
          email: 'a@b.com',
          phoneNumber: '9876543210',
          token: 'user_jwt_123',
          roleId: 1,
        );

        adapter.on(ApiEndpoints.addressGet, body: {'statusCode': 200, 'data': []});
        adapter.on(ApiEndpoints.profile, body: {'statusCode': 200, 'data': {}});
        adapter.on(ApiEndpoints.nearbyBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 999,
              'listingId': 444,
              'title': 'Sapiens',
              'author': 'Yuval Noah Harari',
              'coverImage': 'https://example.com/sapiens.jpg',
              'price': 499.0,
              'rentPerDay': 40.0,
            },
          ],
        });
        adapter.on(ApiEndpoints.wishlistAdd, body: {'statusCode': 200, 'data': {}});
        adapter.on(ApiEndpoints.wishlistRemove, body: {'statusCode': 200, 'data': {}});

        final repo = HttpHomeRepository(
          apiClient,
          currentUser: () => readerUser,
          isGuestSession: () => false,
        );
        await repo.getHomeFeed();

        await repo.toggleFavoriteTrending(0);
        final addReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.wishlistAdd));
        expect(addReq.method, 'POST');
        expect(addReq.queryParameters['listingId'], 444);

        await repo.toggleFavoriteTrending(0);
        final removeReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.wishlistRemove));
        expect(removeReq.method, 'DELETE');
        expect(removeReq.queryParameters['bookId'], 999);
      },
    );

    test(
      'propagates AppFailure when nearbyBooks fails without falling back to mock data',
      () async {
        apiClient.setAuthToken('user_jwt_123');
        adapter.on(ApiEndpoints.addressGet, body: {'statusCode': 200, 'data': []});
        adapter.on(ApiEndpoints.profile, body: {'statusCode': 200, 'data': {}});
        adapter.onError(ApiEndpoints.nearbyBooks, statusCode: 500);

        final repo = HttpHomeRepository(
          apiClient,
          isGuestSession: () => false,
        );

        await expectLater(
          repo.getHomeFeed(),
          throwsA(isA<AppFailure>()),
        );
      },
    );
  });
}
