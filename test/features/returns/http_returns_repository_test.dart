import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/returns/data/repositories/http_returns_repository.dart';
import 'package:tknowage/features/returns/domain/models/return_method.dart';

class _CapturedRequest {
  final String method;
  final String path;
  final dynamic body;

  const _CapturedRequest({
    required this.method,
    required this.path,
    this.body,
  });
}

class _FakeReturnsHttpAdapter implements HttpClientAdapter {
  final List<_CapturedRequest> requests = [];
  final Map<String, ({int statusCode, dynamic body})> _routes = {};

  void on(String path, {int statusCode = 200, required dynamic body}) {
    _routes[path] = (statusCode: statusCode, body: body);
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    dynamic decodedBody = options.data;
    if (requestStream != null) {
      final chunks = await requestStream.toList();
      final bytes = chunks.expand((e) => e).toList();
      if (bytes.isNotEmpty) {
        final raw = utf8.decode(bytes, allowMalformed: true);
        try {
          decodedBody = jsonDecode(raw);
        } catch (_) {
          decodedBody = raw;
        }
      }
    }

    requests.add(
      _CapturedRequest(
        method: options.method,
        path: options.path,
        body: decodedBody,
      ),
    );

    final hit = _routes[options.path];
    if (hit != null) {
      return ResponseBody.fromString(
        jsonEncode(hit.body),
        hit.statusCode,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }

    return ResponseBody.fromString(
      jsonEncode({'statusCode': 404, 'message': 'Not Found'}),
      404,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late _FakeReturnsHttpAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    adapter = _FakeReturnsHttpAdapter();
    dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio);
  });

  group('HttpReturnsRepository Tests', () {
    test('rejects guest or missing token with 401 ServerFailure', () async {
      final guestRepo = HttpReturnsRepository(
        apiClient,
        isGuestSession: () => true,
      );

      await expectLater(
        guestRepo.getReturnOrderDetails(rentalId: 'ORD-1'),
        throwsA(
          isA<ServerFailure>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
      expect(adapter.requests, isEmpty);
    });

    test(
      'hydrates rental details, hub info, and denies Home Pickup without an active paid membership',
      () async {
        apiClient.setAuthToken('jwt_free_user');
        adapter.on(ApiEndpoints.userOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1139,
              'orderNo': 'ORD-20261214-37622C',
              'orderStatus': 'Confirmed',
              'paymentStatus': 'Pending',
              'items': [
                {
                  'orderItemId': 1139,
                  'listingId': 1090,
                  'bookId': 1087,
                  'transactionTypeId': 2,
                  'rentDays': 15,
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
              'orderNo': 'ORD-20261214-37622C',
              'hubName': null,
              'requests': [
                {'listerName': 'Tea Know Age', 'status': 2},
              ],
            },
          ],
        });
        adapter.on(ApiEndpoints.hubActive, body: {
          'statusCode': 200,
          'data': [
            {
              'hubName': 'Gomti Nagar Partner Café',
              'address': 'Vibhuti Khand',
              'city': 'Lucknow',
            },
          ],
        });
        adapter.on(ApiEndpoints.bookDetails(1090), body: {
          'statusCode': 200,
          'data': {
            'book': {
              'listingId': 1090,
              'bookId': 1087,
              'title': 'Clean Architecture',
              'author': 'Robert C. Martin',
              'coverImage': '/images/books/clean.jpg',
            },
          },
        });
        // Only an upcoming or expired membership -> NOT currently active!
        adapter.on(ApiEndpoints.myMembershipPurchases, body: {
          'statusCode': 200,
          'data': [
            {
              'purchaseNo': 'MEM-UPCOMING',
              'planName': 'Platinum',
              'startDate': '2099-01-01T00:00:00Z',
              'endDate': '2099-02-01T00:00:00Z',
              'paidDate': '2026-12-15T00:00:00Z',
              'razorpayPaymentId': 'pay_123',
            },
          ],
        });

        final repo = HttpReturnsRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final order = await repo.getReturnOrderDetails(
          rentalId: 'ORD-20261214-37622C',
        );

        expect(order.rentalId, 'ORD-20261214-37622C');
        expect(order.numericOrderId, 1139);
        expect(order.bookTitle, 'Clean Architecture');
        expect(order.author, 'Robert C. Martin');
        expect(order.partnerCafeName, 'Gomti Nagar Partner Café');
        expect(order.partnerCafeAddress, 'Vibhuti Khand, Lucknow');
        expect(order.hasActivePaidMembership, isFalse);
        expect(order.isHomePickupAllowed, isFalse);

        await expectLater(
          repo.confirmReturn(
            rentalId: 'ORD-20261214-37622C',
            method: ReturnMethod.homePickup,
          ),
          throwsA(isA<ValidationFailure>()),
        );
        expect(
          adapter.requests.any((r) => r.path == ApiEndpoints.rentReturnCreate),
          isFalse,
        );

        adapter.on(ApiEndpoints.rentReturnCreate, body: {
          'statusCode': 200,
          'message': 'Return scheduled',
        });
        await repo.confirmReturn(
          rentalId: 'ORD-20261214-37622C',
          method: ReturnMethod.cafeDrop,
        );

        final createReq = adapter.requests.firstWhere(
          (r) => r.path == ApiEndpoints.rentReturnCreate,
        );
        expect(createReq.method, 'POST');
        expect(createReq.body, {'orderId': 1139, 'mode': 'HUB_DROP'});
      },
    );

    test(
      'allows Home Pickup and sends HOME_PICKUP mode when user has active paid membership',
      () async {
        apiClient.setAuthToken('jwt_paid_member');
        adapter.on(ApiEndpoints.userOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1155,
              'orderNo': 'ORD-QUICK-1155',
              'orderStatus': 'Delivered',
              'items': [
                {
                  'listingId': 1090,
                  'transactionTypeId': 2,
                  'title': 'Atomic Habits',
                  'author': 'James Clear',
                  'rentDays': 14,
                },
              ],
            },
          ],
        });
        adapter.on(ApiEndpoints.rentRequestMyOrders, body: {
          'statusCode': 200,
          'data': [],
        });
        adapter.on(ApiEndpoints.hubActive, body: {
          'statusCode': 200,
          'data': [],
        });
        adapter.on(ApiEndpoints.myMembershipPurchases, body: {
          'statusCode': 200,
          'data': [
            {
              'purchaseNo': 'MEM-ACTIVE',
              'planName': 'Silver',
              'startDate': '2026-01-01T00:00:00Z',
              'endDate': '2099-12-31T00:00:00Z',
              'paidDate': '2026-01-01T00:00:00Z',
              'razorpayPaymentId': 'pay_active',
            },
          ],
        });
        adapter.on(ApiEndpoints.rentReturnQuote(1155), body: {
          'statusCode': 200,
          'data': {'fee': 0},
        });
        adapter.on(ApiEndpoints.rentReturnCreate, body: {
          'statusCode': 200,
          'data': {'returnNo': 'RET-1155'},
        });

        final repo = HttpReturnsRepository(
          apiClient,
          isGuestSession: () => false,
        );

        final order = await repo.getReturnOrderDetails(
          rentalId: 'ORD-QUICK-1155',
        );

        expect(order.hasActivePaidMembership, isTrue);
        expect(order.activeMembershipPlan, 'Silver');
        expect(order.isHomePickupAllowed, isTrue);

        await repo.confirmReturn(
          rentalId: 'ORD-QUICK-1155',
          method: ReturnMethod.homePickup,
        );

        final createReq = adapter.requests.firstWhere(
          (r) => r.path == ApiEndpoints.rentReturnCreate,
        );
        expect(createReq.body, {'orderId': 1155, 'mode': 'HOME_PICKUP'});
      },
    );

    test(
      'surfaces backend 409 message when RentReturn/create rejects non-Quick order',
      () async {
        apiClient.setAuthToken('jwt_user');
        adapter.on(ApiEndpoints.userOrders, body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1130,
              'orderNo': 'ORD-COURIER-1130',
              'orderStatus': 'Shipped',
              'items': [
                {
                  'listingId': 1113,
                  'transactionTypeId': 2,
                  'title': 'Dune',
                  'rentDays': 15,
                },
              ],
            },
          ],
        });
        adapter.on(ApiEndpoints.myMembershipPurchases, body: {
          'statusCode': 200,
          'data': [],
        });
        adapter.on(
          ApiEndpoints.rentReturnCreate,
          statusCode: 409,
          body: {
            'statusCode': 409,
            'message':
                'Return request is only for Quick delivery orders. Give this book back to the lister / cafe as before.',
          },
        );

        final repo = HttpReturnsRepository(
          apiClient,
          isGuestSession: () => false,
        );

        await expectLater(
          repo.confirmReturn(
            rentalId: 'ORD-COURIER-1130',
            method: ReturnMethod.cafeDrop,
          ),
          throwsA(
            isA<ValidationFailure>().having(
              (e) => e.message,
              'message',
              contains('only for Quick delivery orders'),
            ),
          ),
        );
      },
    );
  });
}
