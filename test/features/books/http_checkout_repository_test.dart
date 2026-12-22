import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/books/data/repositories/http_checkout_repository.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeCheckoutHttpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  final Map<String, _RouteResponder> _responders = {};

  void on(String pathSubstring, {int statusCode = 200, dynamic body}) {
    _responders[pathSubstring] = (_) => ResponseBody.fromString(
          jsonEncode(body ?? {'statusCode': statusCode, 'data': {}}),
          statusCode,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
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
  group('HttpCheckoutRepository Tests', () {
    late _FakeCheckoutHttpAdapter adapter;
    late ApiClient apiClient;
    late HttpCheckoutRepository repository;
    final fixedNow = DateTime.utc(2026, 12, 10, 12, 0);

    const testUser = AuthUser(
      id: 'u-1',
      name: 'Nikhil Yadav Test',
      email: 'nikhildevr.01@gmail.com',
      phoneNumber: '9455366424',
      token: 'jwt_checkout',
      isPhoneVerified: true,
      isKycVerified: true,
    );

    setUp(() {
      adapter = _FakeCheckoutHttpAdapter();
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;
      apiClient = ApiClient(dio)..setAuthToken('jwt_checkout');
      repository = HttpCheckoutRepository(
        apiClient,
        currentUser: () => testUser,
        isGuestSession: () => false,
        nowProvider: () => fixedNow,
      );
    });

    test('rejects guest / unauthenticated callers with 401 ServerFailure', () async {
      final guestRepo = HttpCheckoutRepository(
        apiClient,
        isGuestSession: () => true,
      );

      await expectLater(
        guestRepo.getAvailableCoupons(),
        throwsA(isA<ServerFailure>().having((e) => e.statusCode, 'code', 401)),
      );
      expect(adapter.requests, isEmpty);
    });

    test('getCheckoutPreview parses live Order/Checkout summary breakdown',
        () async {
      adapter.on(
        ApiEndpoints.orderCheckout,
        body: {
          'statusCode': 200,
          'isCheckoutValid': true,
          'message': 'Checkout preview generated successfully.',
          'summary': [
            {
              'subTotal': 700.00,
              'gstAmount': 0.00,
              'platformFee': 0.00,
              'deliveryCharge': 80.00,
              'discount': 0.00,
              'grandTotal': 780.00,
              'securityMoney': 0.00,
              'isFreeDelivery': false,
              'isDeliveryAvailable': true,
              'deliveryMessage': 'Courier Rs 80',
            },
          ],
        },
      );

      final preview = await repository.getCheckoutPreview(
        addressId: 'd6ea6517-4083-4eb4-a5df-28a557e413db',
      );

      final req = adapter.requests.single;
      expect(req.path, ApiEndpoints.orderCheckout);
      expect(
        req.queryParameters['addressId'],
        'd6ea6517-4083-4eb4-a5df-28a557e413db',
      );
      expect(preview.subTotal, 700.0);
      expect(preview.deliveryCharge, 80.0);
      expect(preview.grandTotal, 780.0);
      expect(preview.isFreeDelivery, isFalse);
      expect(preview.isDeliveryAvailable, isTrue);
      expect(preview.deliveryMessage, 'Courier Rs 80');
    });

    test('getAvailableCoupons filters expired promos and preserves valid ones',
        () async {
      adapter.on(
        ApiEndpoints.coupons,
        body: {
          'statusCode': 200,
          'data': [
            {
              'id': 8,
              'code': 'WELCOME20',
              'title': 'Welcome 20% Off',
              'discountType': 'PERCENTAGE',
              'discountValue': 20.0,
              'minOrderAmount': 500.0,
              'maxDiscount': 200.0,
              'expiryDate': '2026-12-31T23:59:59',
            },
            {
              'id': 2,
              'code': 'EXPIRED',
              'discountType': 'flat',
              'discountValue': 50.0,
              'expiryDate': '2025-01-01T00:00:00',
            },
          ],
        },
      );

      final coupons = await repository.getAvailableCoupons();

      expect(coupons.length, 1);
      expect(coupons.single.code, 'WELCOME20');
      expect(coupons.single.computeDiscount(1200), 200.0);
    });

    test('applyCoupon posts couponCode and computes discount safely', () async {
      adapter.on(
        ApiEndpoints.applyCoupon,
        body: {
          'statusCode': 200,
          'message': 'Coupon applied',
          'data': {'discountAmount': 100.0, 'finalAmount': 499.0},
        },
      );

      final result = await repository.applyCoupon(
        couponCode: 'karma100',
        orderTotal: 599.0,
      );

      final req = adapter.requests.single;
      expect(req.path, ApiEndpoints.applyCoupon);
      expect(req.data['couponCode'], 'KARMA100');
      expect(result.discountAmount, 100.0);
      expect(result.finalTotal, 499.0);
    });

    test('placeOrder requires valid UUID addressId and calls Order/Create',
        () async {
      await expectLater(
        repository.placeOrder(
          bookTitle: 'The Alchemist',
          total: 299,
          isRental: false,
          fullName: 'Nikhil',
          mobile: '9455366424',
          deliveryAddress: 'Delhi',
          addressId: 'not-a-uuid',
        ),
        throwsA(isA<ValidationFailure>()),
      );

      adapter.on(
        ApiEndpoints.orderCreate,
        body: {
          'statusCode': 200,
          'orderId': 881,
          'orderNo': 'ORD-2026-881',
          'payableAmount': 29900.0,
          'paymentMode': 2,
        },
      );

      final order = await repository.placeOrder(
        bookTitle: 'The Alchemist',
        total: 299.0,
        isRental: false,
        fullName: 'Nikhil Yadav Test',
        mobile: '9455366424',
        deliveryAddress: 'Delhi, Delhi, 110085',
        addressId: '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad',
        paymentModeId: 2,
        couponCode: 'KARMA100',
        remarks: 'Ring bell',
      );

      final req = adapter.requests.last;
      expect(req.path, ApiEndpoints.orderCreate);
      expect(req.data['addressId'], '75bb88bb-0a25-42bf-b0c5-6d4dcba3e1ad');
      expect(req.data['paymentModeId'], 2);
      expect(req.data['couponCode'], 'KARMA100');
      expect(req.data['remarks'], 'Ring bell');
      expect(order.orderId, 'ORD-2026-881');
      expect(order.numericOrderId, 881);
      expect(order.total, 299.0);
      expect(order.formattedTotal, '₹299');
      expect(order.paymentMethod, 'Cash on Delivery');
    });
  });
}
