import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/orders/data/repositories/http_orders_repository.dart';
import 'package:tknowage/features/orders/domain/models/user_order.dart';

typedef _Responder = ResponseBody Function(RequestOptions options);

class _FakeOrdersAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, _Responder> _responders = {};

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
          data: body ?? {'statusCode': statusCode, 'message': 'Error'},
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
  group('HttpOrdersRepository', () {
    late _FakeOrdersAdapter adapter;
    late ApiClient apiClient;
    late HttpOrdersRepository repo;

    setUp(() {
      adapter = _FakeOrdersAdapter();
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;
      apiClient = ApiClient(dio)..setAuthToken('jwt_orders');
      repo = HttpOrdersRepository(apiClient, isGuestSession: () => false);
    });

    test('rejects guest or missing token with 401 ServerFailure', () async {
      final guestRepo =
          HttpOrdersRepository(apiClient, isGuestSession: () => true);

      await expectLater(
        guestRepo.getMyOrders(),
        throwsA(isA<ServerFailure>().having((e) => e.statusCode, 'code', 401)),
      );
    });

    test(
        'combines purchases, rentals, mixed orders, cancelled orders, rent requests, and memberships sorted newest-first',
        () async {
      adapter.on(
        ApiEndpoints.userOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 11,
              'orderNo': 'ORD-MIXED-1',
              'status': 'Confirmed',
              'paymentModeId': 1,
              'orderDate': '2026-04-12T10:00:00Z',
              'totalAmount': 650,
              'items': [
                {
                  'listingId': 101,
                  'title': 'Clean Code',
                  'author': 'Robert Martin',
                  'transactionTypeId': 1,
                  'quantity': 1,
                  'price': 500,
                },
                {
                  'listingId': 102,
                  'title': 'Atomic Habits',
                  'author': 'James Clear',
                  'transactionTypeId': 2,
                  'rentDays': 10,
                  'price': 15,
                  'subtotal': 150,
                },
              ],
            },
            {
              'orderId': 12,
              'orderNo': 'ORD-CANCEL-2',
              'status': 'Cancelled',
              'paymentModeId': 2,
              'orderDate': '2026-04-10T10:00:00Z',
              'totalAmount': 350,
              'items': [
                {
                  'listingId': 103,
                  'title': 'Design Patterns',
                  'transactionTypeId': 1,
                  'price': 350,
                },
              ],
            },
          ],
        },
      );

      adapter.on(
        ApiEndpoints.rentRequestMyOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 11,
              'orderNo': 'ORD-MIXED-1',
              'title': 'Duplicate Ignored',
            },
            {
              'orderId': 13,
              'orderNo': 'RR-2026-99',
              'requestStatus': 'Pending Approval',
              'requestedAt': '2026-04-15T08:00:00Z',
              'title': 'Pragmatic Programmer',
              'rentDays': 7,
              'amount': 120,
            },
          ],
        },
      );

      adapter.on(
        ApiEndpoints.myMembershipPurchases,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 50,
              'purchaseNo': 'MEM-50',
              'planName': 'Scholar Gold',
              'durationDays': 30,
              'amount': 299,
              'status': 'Paid',
              'purchasedAt': '2026-04-13T12:00:00Z',
            },
          ],
        },
      );

      final feed = await repo.getMyOrders();

      expect(feed.orders.length, 4);
      // Sorted newest first: RR-2026-99 (Apr 15), MEM-50 (Apr 13), ORD-MIXED-1 (Apr 12), ORD-CANCEL-2 (Apr 10)
      expect(feed.orders[0].orderNo, 'RR-2026-99');
      expect(feed.orders[0].category, OrderCategory.rental);
      expect(feed.orders[0].lifecycleBucket, OrderLifecycleBucket.active);

      expect(feed.orders[1].orderNo, 'MEM-50');
      expect(feed.orders[1].category, OrderCategory.membership);
      expect(feed.orders[1].lifecycleBucket, OrderLifecycleBucket.completed);

      expect(feed.orders[2].orderNo, 'ORD-MIXED-1');
      expect(feed.orders[2].category, OrderCategory.mixed);

      expect(feed.orders[3].orderNo, 'ORD-CANCEL-2');
      expect(feed.orders[3].lifecycleBucket, OrderLifecycleBucket.cancelled);
    });

    test('treats 404 No orders found cleanly and parses order invoice',
        () async {
      adapter.onError(
        ApiEndpoints.userOrders,
        statusCode: 404,
        body: {'statusCode': 404, 'message': 'No orders found.'},
      );
      adapter.on(
        ApiEndpoints.orderInvoice(42),
        body: {
          'statusCode': 200,
          'data': {
            'invoiceNo': 'INV-2026-42',
            'subtotal': 400,
            'taxAmount': 48,
            'totalAmount': 448,
          },
        },
      );

      final feed = await repo.getMyOrders();
      expect(feed.orders, isEmpty);

      final invoice = await repo.getOrderInvoice(42);
      expect(invoice?.invoiceNo, 'INV-2026-42');
      expect(invoice?.taxAmount, 48);
    });

    test(
        'parses real server grandTotal/createdDate items without titles, enriches listing metadata, and parses RentRequest events',
        () async {
      adapter.on(
        ApiEndpoints.userOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1142,
              'orderNo': 'ORD-20261214-CFB1F9',
              'orderStatus': 'Confirmed',
              'paymentStatus': 'Pending',
              'paymentMode': 'Cash On Delivery',
              'subTotal': 499.0,
              'grandTotal': 589.0,
              'createdDate': '2026-12-14T23:54:38.133',
              'items': [
                {
                  'orderItemId': 1142,
                  'listingId': 17,
                  'bookId': 16,
                  'transactionTypeId': 1,
                  'quantity': 1,
                  'rentDays': 0,
                  'salePrice': 499.0,
                  'rentPerDay': 0.0,
                  'totalAmount': 499.0,
                },
              ],
            },
            {
              'orderId': 1141,
              'orderNo': 'ORD-20261214-5B3C41',
              'orderStatus': 'Cancelled',
              'paymentStatus': 'Failed',
              'paymentMode': 'Online',
              'grandTotal': 589.0,
              'createdDate': '2026-12-14T23:54:14.63',
              'items': [
                {
                  'listingId': 17,
                  'bookId': 16,
                  'transactionTypeId': 1,
                  'quantity': 1,
                  'salePrice': 499.0,
                  'totalAmount': 499.0,
                },
              ],
            },
          ],
        },
      );

      adapter.on(
        ApiEndpoints.rentRequestMyOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 1150,
              'orderNo': 'ORD-RENT-1150',
              'orderStatusId': 4,
              'modeCode': 'COURIER',
              'modeName': 'Courier',
              'requests': [
                {
                  'requestId': 1,
                  'listerName': 'Ankit kumar',
                  'status': 2,
                  'requestedAt': '2026-12-15T08:00:00',
                },
              ],
              'events': [
                {
                  'eventCode': 'READY',
                  'eventText': 'Out for delivery',
                  'createdDate': '2026-12-15T09:00:00',
                },
              ],
            },
          ],
        },
      );

      adapter.on(
        ApiEndpoints.bookDetails(17),
        body: {
          'statusCode': 200,
          'data': {
            'book': {
              'listingId': 17,
              'title': 'Rich Dad Poor Dad',
              'author': 'Robert Kiyosaki',
              'coverImage': '/images/books/rich.jpg',
            },
          },
        },
      );

      final feed = await repo.getMyOrders();
      expect(feed.orders.length, 3);

      // Newest first: ORD-RENT-1150 (Dec 15), ORD-20261214-CFB1F9 (Dec 14 23:54:38), ORD-20261214-5B3C41 (Dec 14 23:54:14)
      expect(feed.orders[0].orderNo, 'ORD-RENT-1150');
      expect(feed.orders[0].category, OrderCategory.rental);
      expect(feed.orders[0].statusLabel, 'Ready for Delivery');
      expect(feed.orders[0].items.first.title, 'Out for delivery');
      expect(feed.orders[0].items.first.subtitle, 'Ankit kumar • Courier');

      expect(feed.orders[1].orderNo, 'ORD-20261214-CFB1F9');
      expect(feed.orders[1].totalAmount, 589.0);
      expect(feed.orders[1].createdAt, DateTime.parse('2026-12-14T23:54:38.133'));
      expect(feed.orders[1].items.first.title, 'Rich Dad Poor Dad');
      expect(feed.orders[1].items.first.subtitle, 'Robert Kiyosaki');
      expect(feed.orders[1].items.first.unitPrice, 499.0);

      expect(feed.orders[2].orderNo, 'ORD-20261214-5B3C41');
      expect(feed.orders[2].lifecycleBucket, OrderLifecycleBucket.cancelled);
    });

    test(
        'parses exact live /api/MembershipPurchase/my fields (paidDate, taxInvoiceNo, durationInMonths, upcoming startDate)',
        () async {
      final futureStart = DateTime.now().add(const Duration(days: 60));
      final futureEnd = futureStart.add(const Duration(days: 30));
      final activeStart = DateTime.now().subtract(const Duration(hours: 1));
      final activeEnd = DateTime.now().add(const Duration(days: 90));

      adapter.on(
        ApiEndpoints.myMembershipPurchases,
        body: {
          'statusCode': 200,
          'data': [
            {
              'purchaseNo': 'MEM-20261215-7E904B',
              'planName': 'Platinum',
              'durationInMonths': 1,
              'totalAmount': 699.0,
              'startDate': futureStart.toIso8601String(),
              'endDate': futureEnd.toIso8601String(),
              'paidDate': '2026-12-15T23:09:32.783',
              'taxInvoiceNo': 'TK/26-27/000011',
              'razorpayPaymentId': 'pay_UCPLipKm3ek84n',
            },
            {
              'purchaseNo': 'MEM-20261215-F5085E',
              'planName': 'Silver',
              'durationInMonths': 3,
              'totalAmount': 399.0,
              'startDate': activeStart.toIso8601String(),
              'endDate': activeEnd.toIso8601String(),
              'paidDate': '2026-12-15T23:08:42.613',
              'taxInvoiceNo': 'TK/26-27/000010',
              'razorpayPaymentId': 'pay_UCPKgDsXtZGXJk',
            },
          ],
        },
      );

      final feed = await repo.getMyOrders();
      expect(feed.orders.length, 2);
      expect(feed.orders[0].orderNo, 'MEM-20261215-7E904B');
      expect(feed.orders[0].invoiceNo, 'TK/26-27/000011');
      expect(feed.orders[0].statusLabel, 'Upcoming');
      expect(feed.orders[0].items.first.subtitle, contains('1 month'));
      expect(feed.orders[0].createdAt, DateTime.parse('2026-12-15T23:09:32.783'));

      expect(feed.orders[1].orderNo, 'MEM-20261215-F5085E');
      expect(feed.orders[1].invoiceNo, 'TK/26-27/000010');
      expect(feed.orders[1].statusLabel, 'Active');
      expect(feed.orders[1].items.first.subtitle, contains('3 months'));
    });
  });
}
