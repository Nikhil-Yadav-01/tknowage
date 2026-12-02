import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/location/location_service.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/explore/data/repositories/http_explore_repository.dart';
import 'package:tknowage/features/explore/domain/models/explore_filter.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeExploreHttpAdapter implements HttpClientAdapter {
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
          data: body ?? {'statusCode': statusCode, 'message': 'Server error'},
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
  late _FakeExploreHttpAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    adapter = _FakeExploreHttpAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio);
  });

  group('HttpExploreRepository Tests', () {
    test(
      'authenticated feed resolves default address, categories, recommendations, wishlist, Sale/Rent/Both & media URLs',
      () async {
        apiClient.setAuthToken('user_jwt_123');

        adapter.on(ApiEndpoints.addressGet, body: {
          'statusCode': 200,
          'data': [
            {
              'id': 1,
              'city': 'Jaipur',
              'latitude': 26.9124,
              'longitude': 75.7873,
              'isDefault': false,
            },
            {
              'id': 2,
              'city': 'Agra',
              'latitude': 27.228160,
              'longitude': 77.907671,
              'isDefault': true,
            },
          ],
        });

        adapter.on(ApiEndpoints.categories, body: {
          'statusCode': 200,
          'data': [
            {'id': 2, 'categoryName': 'Science Fiction'},
            {'id': 9, 'categoryName': 'Self Help'},
          ],
        });

        adapter.on(ApiEndpoints.nearbyBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 1107,
              'listingId': 1111,
              'title': 'How to Win Friends',
              'author': 'Dale Carnegie',
              'coverImage': '/images/books/win.jpg',
              'categoryId': 2,
              'price': 500.0,
              'rentPerDay': 10.0,
              'listingTypeName': 'Sale',
              'condition': 'new',
              'isOnlineAvailable': false,
              'isPhysicalAvailable': true,
              'latitude': 27.228160,
              'longitude': 77.907671,
              'stockQuantity': 18,
              'distanceKm': null,
            },
            {
              'bookId': 1076,
              'listingId': 1082,
              'title': 'Atomic Habits',
              'author': 'James Clear',
              'coverImage': 'http://api.tknowage.in/images/books/atomic.webp',
              'categoryId': 9,
              'price': 250.0,
              'rentPerDay': 15.0,
              'listingTypeName': 'Rent',
              'condition': 'Old ',
              'isOnlineAvailable': true,
              'isPhysicalAvailable': true,
              'latitude': 27.2300,
              'longitude': 77.9100,
              'stockQuantity': 3,
              'distanceKm': 1.4,
            },
            {
              'bookId': 1102,
              'listingId': 1105,
              'title': 'Dune',
              'author': 'Frank Herbert',
              'coverImage': '',
              'categoryId': 2,
              'price': 550.0,
              'rentPerDay': 30.0,
              'listingTypeName': 'SaleAndRent',
              'condition': 'Good',
              'stockQuantity': 2,
              'distanceKm': 0.5,
            },
          ],
        });

        adapter.on(ApiEndpoints.wishlistGet, body: {
          'statusCode': 200,
          'data': [
            {'id': 1, 'bookId': 1076, 'listingId': 1082},
          ],
        });

        adapter.on(ApiEndpoints.readerRecommendations, body: {
          'statusCode': 200,
          'data': [
            {'bookId': 1102, 'title': 'Dune', 'author': 'Frank Herbert'},
          ],
        });

        final repo = HttpExploreRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final feed = await repo.getExploreFeed();

        final nearbyReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.nearbyBooks));
        expect(nearbyReq.queryParameters['lat'], 27.228160);
        expect(nearbyReq.queryParameters['lon'], 77.907671);

        expect(feed.partnerCafes, isEmpty);
        expect(feed.categories, ['All', 'Science Fiction', 'Self Help']);
        expect(feed.trendingBooks.length, 3);
        // Recommended book prioritized first in trending
        expect(feed.trendingBooks.first.title, 'Dune');
        expect(feed.trendingBooks.first.isRentable, isTrue);
        expect(feed.trendingBooks.first.isPurchasable, isTrue);

        // Sale-only item ignores leftover rentPerDay=10.0
        final saleBook = feed.trendingBooks
            .firstWhere((b) => b.listingId == 1111);
        expect(saleBook.isPurchasable, isTrue);
        expect(saleBook.isRentable, isFalse);
        expect(saleBook.condition, 'New');
        expect(
          saleBook.imageUrl,
          'https://api.tknowage.in/images/books/win.jpg',
        );

        // Affordable books only include genuinely rentable <= ₹49/day
        expect(
          feed.affordableBooks.map((b) => b.listingId).toList(),
          [1082, 1105],
        );

        // Search items reflect wishlist, normalized condition, and HTTPS upgrade
        final atomicSearch =
            feed.searchBooks.firstWhere((b) => b.listingId == 1082);
        expect(atomicSearch.isFavorite, isTrue);
        expect(atomicSearch.condition, 'Old');
        expect(
          atomicSearch.imageUrl,
          'https://api.tknowage.in/images/books/atomic.webp',
        );
        expect(atomicSearch.isRentable, isTrue);
        expect(atomicSearch.isPurchasable, isFalse);
      },
    );

    test(
      'guest mode omits Authorization header on public endpoints, uses GPS coords when available, and blocks wishlist mutation',
      () async {
        adapter.on(ApiEndpoints.categories, body: {
          'statusCode': 200,
          'data': [
            {'id': 1, 'categoryName': 'Fantasy'},
          ],
        });
        adapter.on(ApiEndpoints.nearbyBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 1,
              'listingId': 1,
              'title': 'The Alchemist',
              'author': 'Paulo Coelho',
              'coverImage': 'https://example.com/alchemist.jpg',
              'categoryId': 1,
              'price': 299.0,
              'rentPerDay': 0.0,
              'listingTypeName': 'Sale',
              'condition': 'New',
              'stockQuantity': 10,
            },
          ],
        });

        final repo = HttpExploreRepository(
          apiClient,
          isGuestSession: () => true,
          silentLocationReader: () async => const LocationFetchResult(
            status: LocationFetchStatus.success,
            latitude: 28.6139,
            longitude: 77.2090,
          ),
        );

        final feed = await repo.getExploreFeed();

        final nearbyReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.nearbyBooks));
        expect(nearbyReq.headers['Authorization'], isNull);
        expect(nearbyReq.queryParameters['lat'], 28.6139);
        expect(nearbyReq.queryParameters['lon'], 77.2090);

        expect(
          adapter.requests.any((r) => r.path.contains(ApiEndpoints.addressGet)),
          isFalse,
        );
        expect(
          adapter.requests.any((r) => r.path.contains(ApiEndpoints.profile)),
          isFalse,
        );
        expect(
          adapter.requests.any((r) => r.path.contains(ApiEndpoints.wishlistGet)),
          isFalse,
        );
        expect(
          adapter.requests
              .any((r) => r.path.contains(ApiEndpoints.readerRecommendations)),
          isFalse,
        );

        expect(feed.trendingBooks.length, 1);
        expect(feed.searchBooks.first.isFavorite, isFalse);

        await expectLater(
          repo.toggleSearchFavorite('listing-1'),
          throwsA(
            isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
          ),
        );
      },
    );

    test(
      'category selection and ExploreFilter filter by serviceType, price, distance, condition, and availability',
      () async {
        apiClient.setAuthToken('jwt_123');
        adapter.on(ApiEndpoints.addressGet, body: {
          'statusCode': 200,
          'data': [
            {
              'id': 1,
              'latitude': 28.6139,
              'longitude': 77.2090,
              'isDefault': true,
            },
          ],
        });
        adapter.on(ApiEndpoints.categories, body: {
          'statusCode': 200,
          'data': [
            {'id': 1, 'categoryName': 'Fantasy'},
            {'id': 2, 'categoryName': 'Business'},
          ],
        });
        adapter.on(ApiEndpoints.nearbyBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 1,
              'listingId': 10,
              'title': 'Close Old Fantasy',
              'author': 'A',
              'categoryId': 1,
              'price': 300.0,
              'rentPerDay': 20.0,
              'listingTypeName': 'SaleAndRent',
              'condition': 'old',
              'stockQuantity': 2,
              'latitude': 28.6140,
              'longitude': 77.2091,
              'distanceKm': null,
            },
            {
              'bookId': 2,
              'listingId': 11,
              'title': 'Far Fantasy',
              'author': 'B',
              'categoryId': 1,
              'price': 300.0,
              'rentPerDay': 20.0,
              'listingTypeName': 'Rent',
              'condition': 'old',
              'stockQuantity': 2,
              'distanceKm': 18.0,
            },
            {
              'bookId': 3,
              'listingId': 12,
              'title': 'Out of Stock Business',
              'author': 'C',
              'categoryId': 2,
              'price': 300.0,
              'rentPerDay': 20.0,
              'listingTypeName': 'Rent',
              'condition': 'New',
              'stockQuantity': 0,
              'distanceKm': 1.0,
            },
          ],
        });

        final repo = HttpExploreRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final fantasyFeed = await repo.getExploreFeed(
          category: 'Fantasy',
          filter: const ExploreFilter(
            serviceType: ExploreServiceType.rent,
            minPrice: 10,
            maxPrice: 30,
            maxDistance: 5,
            condition: ExploreBookCondition.old,
            availableNow: true,
          ),
        );

        expect(fantasyFeed.trendingBooks.length, 1);
        expect(fantasyFeed.trendingBooks.first.title, 'Close Old Fantasy');
        expect(fantasyFeed.searchBooks.first.hasKnownDistance, isTrue);

        final searchResults = await repo.getSearchBooks(
          query: 'Fantasy',
          filter: const ExploreFilter(
            serviceType: ExploreServiceType.buy,
            condition: ExploreBookCondition.all,
            availableNow: true,
          ),
        );
        expect(searchResults.length, 1);
        expect(searchResults.first.listingId, 10);
      },
    );

    test(
      'toggleSearchFavorite sends listingId on add and bookId on remove',
      () async {
        apiClient.setAuthToken('jwt_123');
        adapter.on(ApiEndpoints.nearbyBooks, body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 999,
              'listingId': 444,
              'title': 'Sapiens',
              'author': 'Yuval Noah Harari',
              'price': 499.0,
              'rentPerDay': 0.0,
              'listingTypeName': 'Sale',
              'stockQuantity': 5,
            },
          ],
        });
        adapter.on(ApiEndpoints.wishlistAdd, body: {'statusCode': 200, 'data': {}});
        adapter.on(ApiEndpoints.wishlistRemove, body: {'statusCode': 200, 'data': {}});

        final repo = HttpExploreRepository(
          apiClient,
          isGuestSession: () => false,
        );
        final items = await repo.getSearchBooks(query: 'Sapiens');
        expect(items.single.isFavorite, isFalse);

        final added = await repo.toggleSearchFavorite(items.single.id);
        expect(added.isFavorite, isTrue);
        final addReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.wishlistAdd));
        expect(addReq.method, 'POST');
        expect(addReq.queryParameters['listingId'], 444);

        final removed = await repo.toggleSearchFavorite(items.single.id);
        expect(removed.isFavorite, isFalse);
        final removeReq = adapter.requests
            .firstWhere((r) => r.path.contains(ApiEndpoints.wishlistRemove));
        expect(removeReq.method, 'DELETE');
        expect(removeReq.queryParameters['bookId'], 999);
      },
    );

    test(
      'propagates AppFailure when nearbyBooks fails without mock fallback',
      () async {
        adapter.onError(ApiEndpoints.nearbyBooks, statusCode: 500);

        final repo = HttpExploreRepository(
          apiClient,
          isGuestSession: () => true,
        );

        await expectLater(
          repo.getExploreFeed(),
          throwsA(isA<AppFailure>()),
        );
      },
    );
  });
}
