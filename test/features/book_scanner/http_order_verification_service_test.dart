import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/book_scanner/data/repositories/http_order_verification_service.dart';
import 'package:tknowage/features/book_scanner/domain/models/scanned_book_order.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeScannerHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, _RouteResponder> _responders = {};

  void on(
    String pathSubstring, {
    int statusCode = 200,
    dynamic body,
  }) {
    _responders[pathSubstring] = (_) => ResponseBody.fromString(
          jsonEncode(body ?? {'statusCode': statusCode, 'data': {}}),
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
          data: body ?? {'statusCode': statusCode, 'message': 'Error $statusCode'},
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
      jsonEncode({'statusCode': 200, 'data': {}}),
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
  group('HttpOrderVerificationService', () {
    late _FakeScannerHttpAdapter adapter;
    late ApiClient apiClient;
    late HttpOrderVerificationService service;
    final fixedNow = DateTime.utc(2026, 12, 8, 18, 0);

    const testUser = AuthUser(
      id: 'user-1',
      name: 'Riya Verma',
      email: 'riya@example.com',
      phoneNumber: '9876543210',
      token: 'jwt_token',
      isPhoneVerified: true,
      isKycVerified: true,
    );

    setUp(() {
      adapter = _FakeScannerHttpAdapter();
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;
      apiClient = ApiClient(dio)..setAuthToken('jwt_token');
      service = HttpOrderVerificationService(
        apiClient,
        currentUser: () => testUser,
        isGuestSession: () => false,
        nowProvider: () => fixedNow,
      );
    });

    test('rejects guest / unauthenticated callers with 401 ServerFailure', () async {
      final guestService = HttpOrderVerificationService(
        apiClient,
        isGuestSession: () => true,
      );

      await expectLater(
        guestService.verifyScannedCode('TK-000123'),
        throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'code', 401)),
      );
      expect(adapter.requests, isEmpty);
    });

    test('verifies printed QR copy via GET /api/ListerScan/scan/{code}', () async {
      adapter.on(
        '/api/ListerScan/scan/',
        body: {
          'statusCode': 200,
          'data': {
            'orderId': 20814,
            'orderItemId': 301,
            'bookId': 88,
            'listingId': 12,
            'copyCode': 'TK-000123',
            'bookTitle': 'Atomic Habits',
            'author': 'James Clear',
            'status': 'Dispatched',
            'price': 249,
          },
        },
      );

      final result = await service.verifyScannedCode('TKNW-ORD-20814-TK-000123');

      expect(adapter.requests.first.path, contains('/api/ListerScan/scan/TK-000123'));
      expect(result.orderId, 'ORD-20814');
      expect(result.numericOrderId, 20814);
      expect(result.orderItemId, 301);
      expect(result.bookId, 88);
      expect(result.status, OrderDeliveryStatus.dispatched);
      expect(result.bookTitle, 'Atomic Habits');
    });

    test('falls back to BookScan and user orders when ListerScan fails', () async {
      adapter.onError('/api/ListerScan/scan/', statusCode: 403);
      adapter.onError('/api/BookScan/scan/', statusCode: 404);
      adapter.on(
        ApiEndpoints.userOrders,
        body: {
          'statusCode': 200,
          'data': [
            {
              'orderId': 501,
              'orderNo': 'ORD-501',
              'status': 'Dispatched',
              'totalAmount': 180,
              'items': [
                {
                  'orderItemId': 77,
                  'bookId': 19,
                  'listingId': 5,
                  'title': 'Deep Work',
                  'author': 'Cal Newport',
                  'coverImage': '',
                  'price': 180,
                }
              ],
            }
          ],
        },
      );

      final result = await service.verifyScannedCode('TKNW-ORD-501-77');

      expect(result.numericOrderId, 501);
      expect(result.orderItemId, 77);
      expect(result.bookTitle, 'Deep Work');
    });

    test('throws ValidationFailure when scanned order does not match expectedOrderId',
        () async {
      adapter.on(
        '/api/ListerScan/scan/',
        body: {
          'statusCode': 200,
          'data': {
            'orderId': 999,
            'orderItemId': 12,
            'copyCode': 'TK-999',
            'bookTitle': 'Wrong Book',
            'status': 'Dispatched',
          },
        },
      );

      await expectLater(
        service.verifyScannedCode('TK-999', expectedOrderId: 'ORD-501'),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('confirmBookReceived calls scan-out, delivered, and tracking movement',
        () async {
      adapter.on(ApiEndpoints.listerScanOut, body: {'statusCode': 200});
      adapter.on('/delivered', body: {'statusCode': 200});
      adapter.on(ApiEndpoints.addMovement, body: {'statusCode': 200});

      final order = ScannedBookOrder(
        orderId: 'ORD-20814',
        numericOrderId: 20814,
        orderItemId: 301,
        bookId: 88,
        listingId: 12,
        copyId: 'TK-000123',
        bookTitle: 'Atomic Habits',
        author: 'James Clear',
        customerName: 'Riya',
        customerContact: '9876543210',
        deliveryLocation: 'Indiranagar Cafe',
        orderDate: fixedNow,
        status: OrderDeliveryStatus.dispatched,
        price: 249,
      );

      final updated = await service.confirmBookReceived(
        order,
        remarks: 'Received intact',
      );

      expect(updated.status, OrderDeliveryStatus.delivered);
      expect(updated.receivedDate, fixedNow);
      expect(
        adapter.requests.map((r) => r.path),
        containsAll([
          ApiEndpoints.listerScanOut,
          ApiEndpoints.listerOrderDelivered(20814),
          ApiEndpoints.addMovement,
        ]),
      );
    });

    test('confirmBookReturned calls scan-in, security deposit returned, and movement',
        () async {
      adapter.on(ApiEndpoints.listerScanIn, body: {'statusCode': 200});
      adapter.on('/returned', body: {'statusCode': 200});
      adapter.on(ApiEndpoints.addMovement, body: {'statusCode': 200});

      final order = ScannedBookOrder(
        orderId: 'ORD-20814',
        numericOrderId: 20814,
        orderItemId: 301,
        bookId: 88,
        listingId: 12,
        copyId: 'TK-000123',
        bookTitle: 'Atomic Habits',
        author: 'James Clear',
        customerName: 'Riya',
        customerContact: '9876543210',
        deliveryLocation: 'Indiranagar Cafe',
        orderDate: fixedNow,
        status: OrderDeliveryStatus.delivered,
        price: 249,
      );

      final updated = await service.confirmBookReturned(
        order,
        remarks: 'Returned cleanly',
      );

      expect(updated.status, OrderDeliveryStatus.returned);
      expect(updated.returnedDate, fixedNow);
      expect(
        adapter.requests.map((r) => r.path),
        containsAll([
          ApiEndpoints.listerScanIn,
          ApiEndpoints.securityDepositOrderReturned(20814),
          ApiEndpoints.addMovement,
        ]),
      );
    });
  });
}
