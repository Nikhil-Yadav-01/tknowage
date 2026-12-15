import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/location/location_service.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/books/data/repositories/http_book_details_repository.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeBookDetailsHttpAdapter implements HttpClientAdapter {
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
  late _FakeBookDetailsHttpAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    adapter = _FakeBookDetailsHttpAdapter();
    final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio);
  });

  group('HttpBookDetailsRepository Tests', () {
    test(
      'parses live List-wrapped data.book, listingType key, vendor, relative/http covers, images[], reviews, and wishlist',
      () async {
        apiClient.setAuthToken('jwt_live_token');

        adapter.on(
          '/api/books/details/1111',
          body: {
            'statusCode': 200,
            'message': 'Book details fetched',
            'data': {
              'book': [
                {
                  'bookId': 1107,
                  'title': 'How to Win Friends and Influence People',
                  'author': 'Dale Carnegie',
                  'publisher': 'Vermilion',
                  'language': 'English',
                  'edition': '2nd',
                  'coverImage': '/images/books/main-cover.jpg',
                  'description': 'Classic interpersonal guide.',
                  'listingId': 1111,
                  'price': 500.0,
                  'rentPerDay': 10.0,
                  'listingType': 1,
                  'listingTypeName': 'Sale',
                  'condition': 'New',
                  'isOnlineAvailable': false,
                  'isPhysicalAvailable': true,
                  'latitude': 27.228160,
                  'longitude': 77.907671,
                  'stockQuantity': 18,
                  'securityMoney': 0.0,
                  'vendor': 'Sachin',
                  'categoryId': 9,
                },
              ],
              'images': [
                {
                  'id': 1,
                  'listingId': 1111,
                  'imageUrl': 'http://api.tknowage.in/images/books/back.webp',
                },
                {
                  'id': 2,
                  'listingId': 1111,
                  'imageUrl': '/images/books/inside.jpg',
                },
              ],
            },
          },
        );

        adapter.on(
          '/api/books/categorie',
          body: {
            'statusCode': 200,
            'data': [
              {'id': 9, 'categoryName': 'Self Help'},
            ],
          },
        );

        adapter.on(
          '/api/review/reviews/1107',
          body: {
            'statusCode': 200,
            'data': [
              {
                'id': 10,
                'bookId': 1107,
                'userName': 'Riya',
                'rating': 5,
                'comment': 'Great book!',
              },
              {
                'id': 11,
                'bookId': 1107,
                'userName': 'Kabir',
                'rating': 4,
                'comment': 'Useful examples.',
              },
            ],
          },
        );

        adapter.on(
          '/api/books/wishlist',
          body: {
            'statusCode': 200,
            'data': [
              {'listingId': 1111, 'bookId': 1107},
            ],
          },
        );

        final repo = HttpBookDetailsRepository(
          apiClient,
          isGuestSession: () => false,
          silentLocationReader: () async => const LocationFetchResult(
            status: LocationFetchStatus.success,
            latitude: 27.228160,
            longitude: 77.907671,
            city: 'Agra',
          ),
        );

        final details = await repo.getBookDetails('', listingId: 1111);

        expect(details.bookId, 1107);
        expect(details.listingId, 1111);
        expect(details.title, 'How to Win Friends and Influence People');
        expect(details.vendor, 'Sachin');
        expect(details.publisher, 'Vermilion');
        expect(details.edition, '2nd');
        expect(details.language, 'English');
        expect(details.condition, 'New');
        expect(details.category, 'Self Help');
        expect(details.stockQuantity, 18);
        expect(details.isOnlineAvailable, isFalse);
        expect(details.isPhysicalAvailable, isTrue);
        // Respects listingType=1 (Sale only) even if rentPerDay > 0
        expect(details.listingTypeId, 1);
        expect(details.isPurchasable, isTrue);
        expect(details.isRentable, isFalse);
        expect(
          details.coverImageUrl,
          'https://api.tknowage.in/images/books/main-cover.jpg',
        );
        expect(details.images, [
          'https://api.tknowage.in/images/books/back.webp',
          'https://api.tknowage.in/images/books/inside.jpg',
        ]);
        expect(details.galleryImages.length, 3);
        expect(details.isFavorite, isTrue);
        expect(details.reviewsRequireAuth, isFalse);
        expect(details.reviews.length, 2);
        expect(details.rating, 4.5);
        expect(details.availabilityLocations.length, 1);
        expect(details.availabilityLocations.first.name, 'Sachin (Seller Location)');
      },
    );

    test(
      'guest session skips authenticated reviews/wishlist calls without triggering 401',
      () async {
        adapter.on(
          '/api/books/details/15',
          body: {
            'statusCode': 200,
            'data': {
              'book': [
                {
                  'bookId': 15,
                  'title': 'Vishwaguru',
                  'author': 'Nilotpal Mradal',
                  'listingId': 15,
                  'price': 399.0,
                  'rentPerDay': 20.0,
                  'listingType': 3,
                  'listingTypeName': 'SaleAndRent',
                  'stockQuantity': 4,
                  'vendor': 'Amit',
                },
              ],
              'images': [],
            },
          },
        );

        final repo = HttpBookDetailsRepository(
          apiClient,
          isGuestSession: () => true,
        );

        final details = await repo.getBookDetails('Vishwaguru', listingId: 15);

        expect(details.title, 'Vishwaguru');
        expect(details.isPurchasable, isTrue);
        expect(details.isRentable, isTrue);
        expect(details.reviewsRequireAuth, isTrue);
        expect(details.isFavorite, isFalse);
        expect(
          adapter.requests.any((r) => r.path.contains('/api/review')),
          isFalse,
        );
        expect(
          adapter.requests.any((r) => r.path.contains('/api/books/wishlist')),
          isFalse,
        );
      },
    );

    test(
      'addToCart passes exact listingId, quantity, transactionTypeId, and rentDays as query parameters',
      () async {
        apiClient.setAuthToken('jwt_live_token');
        adapter.on(
          ApiEndpoints.bookDetails(15),
          body: {
            'statusCode': 200,
            'data': {
              'book': {'listingId': 15, 'title': 'Dune', 'stockQuantity': 5},
            },
          },
        );
        adapter.on(
          ApiEndpoints.cartGet,
          body: {'statusCode': 200, 'data': []},
        );
        adapter.on(
          '/api/cart/cart/add',
          body: {'statusCode': 200, 'message': 'Added to cart'},
        );

        final repo = HttpBookDetailsRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final wasAdded = await repo.addToCart(
          'listing-15',
          listingId: 15,
          isRental: true,
          quantity: 2,
          rentDays: 14,
        );

        expect(wasAdded, isTrue);
        final req = adapter.requests
            .firstWhere((r) => r.path == ApiEndpoints.cartAdd);
        expect(req.path, ApiEndpoints.cartAdd);
        expect(req.queryParameters['listingId'], 15);
        expect(req.queryParameters['quantity'], 2);
        expect(req.queryParameters['transactionTypeId'], 2);
        expect(req.queryParameters['rentDays'], 14);
      },
    );

    test(
      'addToCart returns false without posting cartAdd when matching mode already exists in cart, and blocks opposite mode over stock',
      () async {
        apiClient.setAuthToken('jwt_live_token');
        adapter.on(
          ApiEndpoints.bookDetails(15),
          body: {
            'statusCode': 200,
            'data': {
              'book': {'listingId': 15, 'title': 'Dune', 'stockQuantity': 2},
            },
          },
        );
        adapter.on(
          ApiEndpoints.cartGet,
          body: {
            'statusCode': 200,
            'data': [
              {
                'id': 9,
                'listingId': 15,
                'title': 'Dune',
                'quantity': 2,
                'transactionTypeId': 1,
                'price': 350,
              },
            ],
          },
        );
        adapter.on(ApiEndpoints.cartAdd, body: {'statusCode': 200});

        final repo = HttpBookDetailsRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final purchaseAdded = await repo.addToCart(
          'listing-15',
          listingId: 15,
          isRental: false,
          quantity: 1,
        );
        expect(purchaseAdded, isFalse);
        expect(
          adapter.requests.any((r) => r.path == ApiEndpoints.cartAdd),
          isFalse,
        );

        await expectLater(
          repo.addToCart(
            'listing-15',
            listingId: 15,
            isRental: true,
            quantity: 1,
          ),
          throwsA(isA<ValidationFailure>()),
        );
        expect(
          adapter.requests.any((r) => r.path == ApiEndpoints.cartAdd),
          isFalse,
        );
      },
    );

    test(
      'submitReview posts query parameters and reloads updated reviews list',
      () async {
        apiClient.setAuthToken('jwt_live_token');
        adapter.on(
          '/api/review/review/add',
          body: {'statusCode': 200, 'message': 'Review submitted'},
        );
        adapter.on(
          '/api/review/reviews/15',
          body: {
            'statusCode': 200,
            'data': [
              {
                'id': 99,
                'bookId': 15,
                'userName': 'Amit',
                'rating': 5,
                'comment': 'Loved reading it!',
              },
            ],
          },
        );

        final repo = HttpBookDetailsRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final reviews = await repo.submitReview(
          bookId: 15,
          rating: 5,
          comment: 'Loved reading it!',
        );

        final addReq = adapter.requests.first;
        expect(addReq.path, ApiEndpoints.addReview);
        expect(addReq.queryParameters['bookId'], 15);
        expect(addReq.queryParameters['rating'], 5);
        expect(addReq.queryParameters['comment'], 'Loved reading it!');
        expect(reviews.length, 1);
        expect(reviews.single.reviewText, 'Loved reading it!');
      },
    );

    test(
      'propagates ServerFailure when details endpoint fails without mock fallback',
      () async {
        adapter.onError(
          '/api/books/details/999',
          statusCode: 500,
          body: {'statusCode': 500, 'message': 'Backend unavailable'},
        );

        final repo = HttpBookDetailsRepository(
          apiClient,
          isGuestSession: () => true,
        );

        expect(
          () => repo.getBookDetails('', listingId: 999),
          throwsA(isA<ServerFailure>()),
        );
      },
    );
  });
}
