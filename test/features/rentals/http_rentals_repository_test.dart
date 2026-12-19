import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/rentals/data/repositories/http_rentals_repository.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeRentalsHttpAdapter implements HttpClientAdapter {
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
  group('HttpRentalsRepository Tests', () {
    late _FakeRentalsHttpAdapter adapter;
    late ApiClient apiClient;
    late HttpRentalsRepository repository;
    final fixedNow = DateTime.utc(2026, 12, 10, 12, 0);

    const testUser = AuthUser(
      id: 'u-1',
      name: 'Riya Verma',
      email: 'riya@example.com',
      phoneNumber: '9876543210',
      token: 'jwt_test',
      isPhoneVerified: true,
      isKycVerified: true,
    );

    setUp(() {
      adapter = _FakeRentalsHttpAdapter();
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;
      apiClient = ApiClient(dio);
      apiClient.setAuthToken('jwt_test');
      repository = HttpRentalsRepository(
        apiClient,
        currentUser: () => testUser,
        isGuestSession: () => false,
        nowProvider: () => fixedNow,
      );
    });

    test('throws 401 ServerFailure when guest or missing token', () async {
      final guestRepo = HttpRentalsRepository(
        apiClient,
        isGuestSession: () => true,
      );
      await expectLater(
        guestRepo.getRentalHistory(),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );

      apiClient.clearAuthToken();
      await expectLater(
        repository.getRentalHistory(),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('getRentalHistory separates rentals from sales and classifies statuses',
        () async {
      adapter.on(
        ApiEndpoints.userOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderNo': 'ORD-ACT',
              'orderDate': '2026-12-06T10:00:00Z',
              'status': 'Active',
              'items': [
                {
                  'listingId': 101,
                  'bookId': 501,
                  'title': 'Atomic Habits',
                  'author': 'James Clear',
                  'transactionTypeId': 2,
                  'rentDays': 7,
                  'subtotal': 149.0,
                  'coverImage': '/images/atomic.jpg',
                },
              ],
            },
            {
              'orderNo': 'ORD-LATE',
              'orderDate': '2026-11-20T10:00:00Z',
              'status': 'Active',
              'items': [
                {
                  'listingId': 102,
                  'bookId': 502,
                  'title': 'Dune',
                  'author': 'Frank Herbert',
                  'transactionTypeId': 2,
                  'rentDays': 10,
                  'subtotal': 220.0,
                },
              ],
            },
            {
              'orderNo': 'ORD-PAST',
              'orderDate': '2026-10-01T10:00:00Z',
              'returnedDate': '2026-10-15T10:00:00Z',
              'status': 'Completed',
              'items': [
                {
                  'listingId': 103,
                  'bookId': 503,
                  'title': 'Deep Work',
                  'author': 'Cal Newport',
                  'transactionTypeId': 2,
                  'rentDays': 14,
                  'subtotal': 120.0,
                },
              ],
            },
            {
              'orderNo': 'ORD-BUY',
              'orderDate': '2026-12-01T10:00:00Z',
              'status': 'Completed',
              'items': [
                {
                  'listingId': 104,
                  'bookId': 504,
                  'title': 'Purchased Book',
                  'transactionTypeId': 1,
                  'subtotal': 499.0,
                },
              ],
            },
          ],
        },
      );

      final feed = await repository.getRentalHistory();

      expect(feed.rentals.length, 3);
      expect(feed.rentals.any((r) => r.title == 'Purchased Book'), false);

      final active = feed.rentals.firstWhere((r) => r.id == 'ORD-ACT');
      expect(active.status, 'Active');
      expect(active.description, contains('2 days left'));
      expect(active.image, 'https://api.tknowage.in/images/atomic.jpg');

      final late = feed.rentals.firstWhere((r) => r.id == 'ORD-LATE');
      expect(late.status, 'Late');
      expect(late.description, contains('Overdue'));

      final completed = feed.rentals.firstWhere((r) => r.id == 'ORD-PAST');
      expect(completed.status, 'Completed');
      expect(completed.description, contains('Returned on'));
    });

    test('getRentalHistory returns empty feed on 404 no orders found',
        () async {
      adapter.onError(
        ApiEndpoints.userOrders,
        statusCode: 404,
        body: {'statusCode': 404, 'message': 'No orders found.'},
      );

      final feed = await repository.getRentalHistory();
      expect(feed.rentals, isEmpty);
    });

    test(
        'getActiveRentalDetails enriches order with book details and custody tracking',
        () async {
      adapter.on(
        ApiEndpoints.userOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderNo': 'ORD-ACT',
              'orderDate': '2026-12-05T10:00:00Z',
              'dueDate': '2026-12-15T10:00:00Z',
              'status': 'In Progress',
              'items': [
                {
                  'listingId': 101,
                  'bookId': 501,
                  'title': 'Atomic Habits',
                  'transactionTypeId': 2,
                  'rentDays': 10,
                  'rentPerDay': 15.0,
                  'subtotal': 400.0,
                },
              ],
            },
          ],
        },
      );

      adapter.on(
        ApiEndpoints.bookDetails(101),
        body: {
          'statusCode': 200,
          'data': {
            'book': {
              'bookId': 501,
              'listingId': 101,
              'title': 'Atomic Habits',
              'author': 'James Clear',
              'categoryName': 'Self-Help',
              'vendor': 'Cafe Reader Hub',
              'securityMoney': 250.0,
              'rentPerDay': 15.0,
              'latitude': 28.4595,
              'longitude': 77.0266,
            },
            'images': [],
          },
        },
      );

      adapter.on(
        ApiEndpoints.getBookMovement(501),
        body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 501,
              'listingId': 101,
              'fromLocation': 'Owner Home',
              'toLocation': 'Cyber Hub Bookpoint',
              'movementType': 'PickedUp',
              'movedAt': '2026-12-05T14:00:00Z',
            },
          ],
        },
      );

      final details =
          await repository.getActiveRentalDetails(rentalId: 'ORD-ACT');

      expect(details.rentalId, 'ORD-ACT');
      expect(details.bookTitle, 'Atomic Habits');
      expect(details.author, 'James Clear');
      expect(details.categories, contains('Self-Help'));
      expect(details.cafeName, 'Cafe Reader Hub');
      expect(details.collectionPointName, 'Cyber Hub Bookpoint');
      expect(details.verifiedUserName, 'Riya Verma (Verified)');
      expect(details.securityDeposit, '₹250');
      expect(details.totalPaid, '₹400');
      expect(details.dueInText, 'Due in 4 days');
    });

    test('getPastRentalDetails builds timeline from tracking movements',
        () async {
      adapter.on(
        ApiEndpoints.userOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderNo': 'ORD-PAST',
              'orderDate': '2026-11-01T10:00:00Z',
              'returnedDate': '2026-11-15T17:00:00Z',
              'status': 'Completed',
              'items': [
                {
                  'listingId': 103,
                  'bookId': 503,
                  'title': 'Deep Work',
                  'author': 'Cal Newport',
                  'transactionTypeId': 2,
                  'securityDeposit': 200.0,
                  'subtotal': 120.0,
                  'cafeName': 'Blue Tokai Hub',
                },
              ],
            },
          ],
        },
      );

      adapter.on(
        ApiEndpoints.getBookMovement(503),
        body: {
          'statusCode': 200,
          'data': [
            {
              'bookId': 503,
              'movementType': 'Picked up by Reader',
              'toLocation': 'Blue Tokai Hub',
              'movedAt': '2026-11-02T12:00:00Z',
            },
          ],
        },
      );

      final past =
          await repository.getPastRentalDetails(bookTitle: 'Deep Work');

      expect(past.rentalId, 'ORD-PAST');
      expect(past.bookId, 503);
      expect(past.listingId, 103);
      expect(past.cafeName, 'Blue Tokai Hub');
      expect(past.refundedDeposit, '-₹200');
      expect(past.timeline.length, 3);
      expect(past.timeline.first.title, 'Order Placed');
      expect(past.timeline[1].title, 'Picked up by Reader');
      expect(past.timeline.last.finalStep, true);
    });

    test('submitRentalReview and rentAgain invoke review and cart APIs',
        () async {
      adapter.on(
        ApiEndpoints.userOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderNo': 'ORD-PAST',
              'status': 'Completed',
              'items': [
                {
                  'listingId': 103,
                  'bookId': 503,
                  'title': 'Deep Work',
                  'transactionTypeId': 2,
                },
              ],
            },
          ],
        },
      );
      adapter.on(ApiEndpoints.addReview, body: {'statusCode': 200, 'data': {}});
      adapter.on(ApiEndpoints.cartAdd, body: {'statusCode': 200, 'data': {}});

      await repository.submitRentalReview(
        rentalId: 'ORD-PAST',
        rating: 5,
        review: '',
      );

      final reviewReq = adapter.requests
          .firstWhere((r) => r.path.contains(ApiEndpoints.addReview));
      expect(reviewReq.queryParameters['bookId'], 503);
      expect(reviewReq.queryParameters['rating'], 5);
      expect(reviewReq.queryParameters['comment'], 'Rated 5/5 stars');

      await repository.rentAgain(
        rentalId: 'ORD-PAST',
        bookTitle: 'Deep Work',
      );

      final cartReq = adapter.requests
          .firstWhere((r) => r.path.contains(ApiEndpoints.cartAdd));
      expect(cartReq.queryParameters['listingId'], 103);
      expect(cartReq.queryParameters['transactionTypeId'], 2);
      expect(cartReq.queryParameters['rentDays'], 7);
    });

    test('rentAgain skips cartAdd when rental item already exists in cart',
        () async {
      adapter.on(
        ApiEndpoints.userOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderNo': 'ORD-PAST',
              'status': 'Completed',
              'items': [
                {
                  'listingId': 103,
                  'bookId': 503,
                  'title': 'Deep Work',
                  'transactionTypeId': 2,
                },
              ],
            },
          ],
        },
      );
      adapter.on(
        ApiEndpoints.bookDetails(103),
        body: {
          'statusCode': 200,
          'data': {
            'book': {'listingId': 103, 'title': 'Deep Work', 'stockQuantity': 3},
          },
        },
      );
      adapter.on(
        ApiEndpoints.cartGet,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 88,
              'listingId': 103,
              'title': 'Deep Work',
              'transactionTypeId': 2,
              'quantity': 1,
            },
          ],
        },
      );
      adapter.on(ApiEndpoints.cartAdd, body: {'statusCode': 200, 'data': {}});

      await repository.rentAgain(
        rentalId: 'ORD-PAST',
        bookTitle: 'Deep Work',
      );

      expect(
        adapter.requests.any((r) => r.path.contains(ApiEndpoints.cartAdd)),
        isFalse,
      );
    });

    test(
      'retains titleless rental items from userOrders, hydrates via bookDetails, excludes pending payments, and merges my-orders tracking',
      () async {
        adapter.on(ApiEndpoints.userOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1139,
              'orderNo': 'ORD-LIVE-1',
              'orderStatus': 'Confirmed',
              'paymentStatus': 'Pending',
              'paymentMode': 'Cash On Delivery',
              'createdDate': '2026-12-14T10:40:48.15',
              'items': [
                {
                  'orderItemId': 1139,
                  'listingId': 1090,
                  'bookId': 1087,
                  'transactionTypeId': 2,
                  'quantity': 1,
                  'rentDays': 15,
                  'rentPerDay': 10.0,
                  'totalAmount': 363.0,
                },
              ],
            },
            {
              'orderId': 1133,
              'orderNo': 'ORD-PENDING-1',
              'orderStatus': 'Pending Payment',
              'paymentStatus': 'Pending',
              'paymentMode': 'Online',
              'createdDate': '2026-12-12T08:12:35.447',
              'items': [
                {
                  'orderItemId': 1133,
                  'listingId': 1099,
                  'bookId': 1096,
                  'transactionTypeId': 2,
                  'quantity': 1,
                  'rentDays': 15,
                  'rentPerDay': 10.0,
                  'totalAmount': 363.0,
                },
              ],
            },
          ],
        });

        adapter.on(ApiEndpoints.rentRequestMyOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1139,
              'orderNo': 'ORD-LIVE-1',
              'orderStatusId': 4,
              'modeName': 'Courier',
              'deliveredDate': null,
              'returnedDate': null,
              'requests': [
                {
                  'listerName': 'Tea Know Age',
                  'status': 2,
                  'chosenModeName': 'Courier',
                },
              ],
            },
          ],
        });

        adapter.on(ApiEndpoints.bookDetails(1090), body: {
          'statusCode': 200,
          'data': {
            'book': {
              'listingId': 1090,
              'bookId': 1087,
              'title': 'System Design Interview',
              'author': 'Alex Xu',
              'coverImage': '/images/sdi.jpg',
            },
          },
        });

        final feed = await repository.getRentalHistory();

        expect(feed.rentals.length, 1);
        expect(feed.rentals.first.id, 'ORD-LIVE-1');
        expect(feed.rentals.first.title, 'System Design Interview');
        expect(feed.rentals.first.author, 'Alex Xu');

        final details = await repository.getActiveRentalDetails(
          rentalId: 'ORD-LIVE-1',
        );
        expect(details.progress, 0.0);
        expect(details.progressPercentage, '0%');
        expect(details.dueInText, 'Starts on delivery');
        expect(details.dueDate, 'Due Date TBD');
      },
    );
  });
}
