import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/wallet/data/repositories/http_razorpay_repository.dart';

typedef _RouteResponder = ResponseBody Function(RequestOptions options);

class _FakeRazorpayHttpAdapter implements HttpClientAdapter {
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
  group('HttpRazorpayRepository Tests', () {
    late _FakeRazorpayHttpAdapter adapter;
    late ApiClient apiClient;
    late HttpRazorpayRepository repo;

    setUp(() {
      adapter = _FakeRazorpayHttpAdapter();
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;
      apiClient = ApiClient(dio)..setAuthToken('jwt_rzp');
      repo = HttpRazorpayRepository(apiClient, isGuestSession: () => false);
    });

    test('createRazorpayOrderSession sends orderNo and parses keyId & paise',
        () async {
      adapter.on(
        ApiEndpoints.createRazorpayOrder,
        body: {
          'statusCode': 200,
          'message': 'Razorpay order created successfully.',
          'orderId': 1161,
          'orderNo': 'ORD-77',
          'razorpayOrderId': 'order_rzp_live_1',
          'razorpayKeyId': 'rzp_live_public',
          'amount': 299.00,
          'amountInPaise': 29900,
          'currency': 'INR',
        },
      );

      final session = await repo.createRazorpayOrderSession(
        orderNo: 'ORD-77',
        amount: 299.0,
      );

      expect(adapter.requests.single.data['orderNo'], 'ORD-77');
      expect(session.razorpayOrderId, 'order_rzp_live_1');
      expect(session.amountInSubunits, 29900);
      expect(session.keyId, 'rzp_live_public');
    });

    test('verifyRazorpayPayment & updatePaymentStatus hit live endpoints',
        () async {
      adapter.on(ApiEndpoints.verifyRazorpayPayment, body: {'statusCode': 200});
      adapter.on(ApiEndpoints.updatePaymentStatus, body: {'statusCode': 200});

      final verified = await repo.verifyRazorpayPayment(
        orderNo: 'ORD-77',
        razorpayOrderId: 'order_rzp_live_1',
        razorpayPaymentId: 'pay_rzp_1',
        razorpaySignature: 'sig_abc',
      );
      await repo.updatePaymentStatus(orderNo: 'ORD-77', isSuccess: false);

      expect(verified, isTrue);
      expect(adapter.requests[0].path, ApiEndpoints.verifyRazorpayPayment);
      expect(adapter.requests[1].path, ApiEndpoints.updatePaymentStatus);
      expect(adapter.requests[1].data['isSuccess'], isFalse);
    });

    test('verifyRazorpayPayment returns false when server payload reports unverified or pending/failed',
        () async {
      final falsePayloads = [
        {'statusCode': 200, 'data': {'verified': false}},
        {'statusCode': 200, 'data': {'isVerified': false}},
        {'statusCode': 200, 'data': {'paymentStatus': 'Pending'}},
        {'statusCode': 200, 'data': {'paymentStatus': 'Failed'}},
        {'statusCode': 200, 'verified': false},
      ];

      for (final payload in falsePayloads) {
        adapter.on(ApiEndpoints.verifyRazorpayPayment, body: payload);
        final ok = await repo.verifyRazorpayPayment(
          orderNo: 'ORD-77',
          razorpayOrderId: 'order_rzp_live_1',
          razorpayPaymentId: 'pay_rzp_1',
          razorpaySignature: 'sig_abc',
        );
        expect(ok, isFalse, reason: 'Expected false for payload $payload');
      }

      adapter.on(
        ApiEndpoints.verifyRazorpayPayment,
        body: {
          'statusCode': 200,
          'data': {'verified': true, 'paymentStatus': 'Paid'},
        },
      );
      final ok = await repo.verifyRazorpayPayment(
        orderNo: 'ORD-77',
        razorpayOrderId: 'order_rzp_live_1',
        razorpayPaymentId: 'pay_rzp_1',
        razorpaySignature: 'sig_abc',
      );
      expect(ok, isTrue);
    });

    test('rejects unauthenticated requests with 401', () async {
      final guestRepo =
          HttpRazorpayRepository(apiClient, isGuestSession: () => true);

      await expectLater(
        guestRepo.createRazorpayOrderSession(orderNo: 'ORD-1', amount: 100),
        throwsA(isA<ServerFailure>().having((e) => e.statusCode, 'code', 401)),
      );
    });
  });
}
