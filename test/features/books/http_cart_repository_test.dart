import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/books/data/repositories/http_cart_repository.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeCartHttpAdapter implements HttpClientAdapter {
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
  group('HttpCartRepository Tests', () {
    late _FakeCartHttpAdapter adapter;
    late ApiClient apiClient;
    late HttpCartRepository repository;

    setUp(() {
      adapter = _FakeCartHttpAdapter();
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;
      apiClient = ApiClient(dio);
      apiClient.setAuthToken('jwt_cart_token');
      repository = HttpCartRepository(
        apiClient,
        isGuestSession: () => false,
      );
    });

    test('throws 401 ServerFailure when guest or missing auth token', () async {
      final guestRepo = HttpCartRepository(
        apiClient,
        isGuestSession: () => true,
      );
      await expectLater(
        guestRepo.getCart(),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );

      apiClient.clearAuthToken();
      await expectLater(
        repository.getCart(),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('getCart parses live rental and purchase items and ignores initial seeding',
        () async {
      adapter.on(
        ApiEndpoints.cartGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 10,
              'bookId': 201,
              'listingId': 55,
              'title': 'Atomic Habits',
              'author': 'James Clear',
              'coverImage': '/images/atomic.jpg',
              'quantity': 1,
              'transactionTypeId': 2,
              'rentDays': 7,
              'price': 15.0,
              'subtotal': 105.0,
            },
            {
              'id': 11,
              'bookId': 202,
              'listingId': 56,
              'title': 'Clean Code',
              'author': 'Robert C. Martin',
              'quantity': 2,
              'transactionTypeId': 1,
              'price': 350.0,
              'subtotal': 700.0,
            },
          ],
        },
      );

      final cart = await repository.getCart(
        initialTitle: 'Mock Ignored Book',
        initialPrice: 999,
      );

      expect(cart.items.length, 2);
      expect(cart.items.any((i) => i.title == 'Mock Ignored Book'), false);

      final rental = cart.items.first;
      expect(rental.id, '10');
      expect(rental.listingId, 55);
      expect(rental.isRental, true);
      expect(rental.rentalDays, 7);
      expect(rental.unitPrice, 15.0);
      expect(rental.itemTotal, 105.0);
      expect(rental.coverImageUrl, 'https://api.tknowage.in/images/atomic.jpg');

      final buy = cart.items[1];
      expect(buy.isRental, false);
      expect(buy.quantity, 2);
      expect(buy.itemTotal, 700.0);
      expect(cart.subtotal, 805.0);
    });

    test('getCart returns empty CartFeedData on 404 cart is empty', () async {
      adapter.onError(
        ApiEndpoints.cartGet,
        statusCode: 404,
        body: {'statusCode': 404, 'message': 'Cart is empty.'},
      );

      final cart = await repository.getCart();
      expect(cart.items, isEmpty);
    });

    test('updateQuantity removes by listingId and re-adds exact quantity',
        () async {
      adapter.on(
        ApiEndpoints.cartGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 10,
              'listingId': 55,
              'title': 'Atomic Habits',
              'quantity': 1,
              'transactionTypeId': 2,
              'rentDays': 7,
              'price': 15.0,
            },
          ],
        },
      );
      adapter.on(ApiEndpoints.cartRemove, body: {'statusCode': 200, 'data': {}});
      adapter.on(ApiEndpoints.cartAdd, body: {'statusCode': 200, 'data': {}});

      await repository.getCart();
      await repository.updateQuantity('10', 3);

      final delReq = adapter.requests
          .firstWhere((r) => r.path.contains(ApiEndpoints.cartRemove));
      expect(delReq.queryParameters['listingId'], 55);

      final addReq = adapter.requests
          .firstWhere((r) => r.path.contains(ApiEndpoints.cartAdd));
      expect(addReq.queryParameters['listingId'], 55);
      expect(addReq.queryParameters['quantity'], 3);
      expect(addReq.queryParameters['transactionTypeId'], 2);
      expect(addReq.queryParameters['rentDays'], 7);
    });

    test('updateRentalDays removes and re-adds with updated rentDays', () async {
      adapter.on(
        ApiEndpoints.cartGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 10,
              'listingId': 55,
              'title': 'Atomic Habits',
              'quantity': 1,
              'transactionTypeId': 2,
              'rentDays': 7,
              'price': 15.0,
            },
          ],
        },
      );
      adapter.on(ApiEndpoints.cartRemove, body: {'statusCode': 200, 'data': {}});
      adapter.on(ApiEndpoints.cartAdd, body: {'statusCode': 200, 'data': {}});

      await repository.getCart();
      await repository.updateRentalDays('10', 21);

      final addReq = adapter.requests
          .firstWhere((r) => r.path.contains(ApiEndpoints.cartAdd));
      expect(addReq.queryParameters['listingId'], 55);
      expect(addReq.queryParameters['rentDays'], 21);
      expect(addReq.queryParameters['transactionTypeId'], 2);
    });

    test('removeItem and clearCart invoke DELETE /api/cart/cart/remove',
        () async {
      adapter.on(
        ApiEndpoints.cartGet,
        body: {
          'statusCode': 200,
          'data': [
            {'id': 10, 'listingId': 55, 'title': 'Book A', 'quantity': 1},
            {'id': 11, 'listingId': 56, 'title': 'Book B', 'quantity': 1},
          ],
        },
      );
      adapter.on(ApiEndpoints.cartRemove, body: {'statusCode': 200, 'data': {}});

      await repository.getCart();
      await repository.removeItem('10');

      expect(
        adapter.requests.any(
          (r) =>
              r.method == 'DELETE' &&
              r.path.contains(ApiEndpoints.cartRemove) &&
              r.queryParameters['listingId'] == 55,
        ),
        true,
      );

      adapter.requests.clear();
      final cleared = await repository.clearCart();
      expect(cleared.items, isEmpty);
      expect(
        adapter.requests.any(
          (r) => r.method == 'DELETE' && r.queryParameters['listingId'] == 56,
        ),
        true,
      );
    });

    test('getCart parses stockQuantity and isInStock flags for stock checks',
        () async {
      adapter.on(
        ApiEndpoints.cartGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 1,
              'listingId': 101,
              'title': 'Out Of Stock Book',
              'quantity': 1,
              'transactionTypeId': 1,
              'price': 250.0,
              'stockQuantity': 0,
            },
            {
              'id': 2,
              'listingId': 102,
              'title': 'Low Stock Book',
              'quantity': 3,
              'transactionTypeId': 1,
              'price': 300.0,
              'stockQuantity': 2,
            },
            {
              'id': 3,
              'listingId': 103,
              'title': 'Healthy Stock Book',
              'quantity': 1,
              'transactionTypeId': 1,
              'price': 400.0,
              'stockQuantity': 5,
            },
          ],
        },
      );

      final cart = await repository.getCart();

      expect(cart.items.length, 3);
      expect(cart.items[0].isOutOfStock, true);
      expect(cart.items[0].hasStockIssue, true);
      expect(cart.items[1].isOutOfStock, false);
      expect(cart.items[1].exceedsAvailableStock, true);
      expect(cart.items[1].hasStockIssue, true);
      expect(cart.items[2].hasStockIssue, false);
      expect(cart.hasOutOfStockItems, true);
      expect(cart.hasStockIssue, true);
      expect(cart.stockIssueItems.length, 2);
    });

    test(
        'updateQuantity checks server stock BEFORE calling cartRemove or cartAdd and rejects over-stock increases',
        () async {
      adapter.on(
        ApiEndpoints.cartGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 10,
              'listingId': 55,
              'title': 'Atomic Habits',
              'quantity': 1,
              'transactionTypeId': 1,
              'price': 300.0,
              'stockQuantity': 5,
            },
          ],
        },
      );
      // Server stock dropped to 1 before user tapped +.
      adapter.on(
        ApiEndpoints.bookDetails(55),
        body: {
          'statusCode': 200,
          'data': {
            'book': {'listingId': 55, 'title': 'Atomic Habits', 'stockQuantity': 1},
          },
        },
      );
      adapter.on(ApiEndpoints.cartRemove, body: {'statusCode': 200, 'data': {}});
      adapter.on(ApiEndpoints.cartAdd, body: {'statusCode': 200, 'data': {}});

      await repository.getCart();
      adapter.requests.clear();

      await expectLater(
        repository.updateQuantity('10', 2),
        throwsA(isA<ValidationFailure>()),
      );

      expect(
        adapter.requests.any(
          (r) =>
              r.path.contains(ApiEndpoints.cartRemove) ||
              r.path.contains(ApiEndpoints.cartAdd),
        ),
        isFalse,
      );
    });
  });
}
