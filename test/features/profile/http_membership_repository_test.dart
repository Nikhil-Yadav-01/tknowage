import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/books/domain/models/razorpay_payment_result.dart';
import 'package:tknowage/features/profile/data/dto/membership_dtos.dart';
import 'package:tknowage/features/profile/data/repositories/http_membership_repository.dart';
import 'package:tknowage/features/wallet/domain/repositories/razorpay_gateway_service.dart';

class _FakeRazorpayGateway implements RazorpayGatewayService {
  RazorpayPaymentResult resultToReturn = const RazorpayPaymentResult(
    success: true,
    razorpayOrderId: 'order_rzp_mem_2',
    razorpayPaymentId: 'pay_rzp_mem_99',
    razorpaySignature: 'sig_mem_abc',
  );
  int openCalls = 0;
  String? lastKeyId;
  String? lastOrderId;
  int? lastAmount;

  @override
  Future<RazorpayPaymentResult> openCheckout({
    required String keyId,
    required String orderId,
    required int amountInSubunits,
    required String currency,
    required String businessName,
    required String description,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
  }) async {
    openCalls++;
    lastKeyId = keyId;
    lastOrderId = orderId;
    lastAmount = amountInSubunits;
    return resultToReturn;
  }
}

class _MockMembershipAdapter implements HttpClientAdapter {
  late Future<ResponseBody> Function(RequestOptions options) onRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      onRequest(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(dynamic body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  late Dio dio;
  late _MockMembershipAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    adapter = _MockMembershipAdapter();
    dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio)..setAuthToken('jwt_live_token');
  });

  group('HttpMembershipRepository Tests', () {
    test('getMembershipPlans parses live Silver/Platinum/Gold shapes, skips inactive, sorts by price', () async {
      adapter.onRequest = (options) async {
        expect(options.path, ApiEndpoints.getMemberships);
        return _json({
          'success': true,
          'data': [
            {
              'planId': 7,
              'planName': 'Silver',
              'tagLine': 'temporary',
              'price': 199.00,
              'billingCycle': 'MONTHLY',
              'durationInMonths': 1,
              'isActive': true,
              'features': '',
            },
            {
              'planId': 3,
              'planName': 'Platinum',
              'tagLine': 'Unlimited reading benefits',
              'price': 699.00,
              'billingCycle': 'MONTHLY',
              'durationInMonths': 1,
              'isActive': true,
              'features':
                  '[{"FeatureId":1035,"FeatureTitle":"Rent up to 10 books per month","IconName":"auto_stories"}]',
            },
            {
              'planId': 2,
              'planName': 'Gold',
              'tagLine': 'More books, more savings',
              'price': 399.00,
              'billingCycle': 'MONTHLY',
              'durationInMonths': 1,
              'isActive': true,
              'features':
                  '[{"FeatureId":6,"FeatureTitle":"Rent up to 5 books per month","IconName":"library_books"}]',
            },
            {
              'planId': 9,
              'planName': 'Archived',
              'price': 99.00,
              'isActive': false,
              'features': '',
            },
          ],
        });
      };

      final repo = HttpMembershipRepository(apiClient);
      final plans = await repo.getMembershipPlans();

      expect(plans.length, 3);
      expect(plans[0].planName, 'Silver');
      expect(plans[0].price, 199.0);
      expect(plans[0].features, isEmpty);
      expect(plans[1].planName, 'Gold');
      expect(plans[1].price, 399.0);
      expect(plans[1].features.first.featureTitle, 'Rent up to 5 books per month');
      expect(plans[2].planName, 'Platinum');
      expect(plans[2].price, 699.0);
    });

    test('getActiveMembershipTier returns Free for guest or when no active membership exists', () async {
      final guestRepo = HttpMembershipRepository(
        apiClient,
        isGuestSession: () => true,
      );
      expect(await guestRepo.getActiveMembershipTier(), 'Free');

      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.membershipBenefits) {
          return _json({
            'statusCode': 200,
            'success': true,
            'message': 'No active membership found.',
            'data': [],
          });
        }
        return _json({
          'summary': {'totalOrders': 0},
          'previousOrders': [],
        });
      };

      final authRepo = HttpMembershipRepository(apiClient);
      expect(await authRepo.getActiveMembershipTier(), 'Free');

      // When ReaderDashboard reports an active currentTier
      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.membershipBenefits) {
          return _json({'statusCode': 200, 'data': []});
        }
        return _json({'currentTier': 'Gold'});
      };
      expect(await authRepo.getActiveMembershipTier(), 'Gold');
    });

    test('purchaseMembership rejects guests with 401 and completes create -> Razorpay -> verify for paid plan', () async {
      final guestRepo = HttpMembershipRepository(
        apiClient,
        isGuestSession: () => true,
      );
      await expectLater(
        () => guestRepo.purchaseMembership(2),
        throwsA(
          isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 401),
        ),
      );

      final fakeGateway = _FakeRazorpayGateway();
      String? verifiedPath;
      Map<String, dynamic>? verifiedBody;

      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.membershipPurchaseCreate) {
          expect(options.data, {'planId': 2});
          return _json({
            'statusCode': 200,
            'data': {
              'purchaseNo': 'MEM-2026-002',
              'razorpayOrderId': 'order_rzp_mem_2',
              'amountInPaise': 39900,
              'currency': 'INR',
              'keyId': 'rzp_test_livekey',
              'planName': 'Gold',
            },
          });
        }
        if (options.path == ApiEndpoints.membershipPurchaseVerify) {
          verifiedPath = options.path;
          verifiedBody = Map<String, dynamic>.from(options.data as Map);
          return _json({'statusCode': 200, 'success': true});
        }
        return _json({'statusCode': 404}, statusCode: 404);
      };

      final authRepo = HttpMembershipRepository(
        apiClient,
        razorpayGateway: fakeGateway,
        customerDetails: () => (
          name: 'Nikhil',
          email: 'nikhil@example.com',
          phone: '9917355708',
        ),
      );
      await authRepo.purchaseMembership(2);

      expect(fakeGateway.openCalls, 1);
      expect(fakeGateway.lastKeyId, 'rzp_test_livekey');
      expect(fakeGateway.lastOrderId, 'order_rzp_mem_2');
      expect(fakeGateway.lastAmount, 39900);
      expect(verifiedPath, ApiEndpoints.membershipPurchaseVerify);
      expect(verifiedBody, {
        'purchaseNo': 'MEM-2026-002',
        'razorpayOrderId': 'order_rzp_mem_2',
        'razorpayPaymentId': 'pay_rzp_mem_99',
        'razorpaySignature': 'sig_mem_abc',
      });
    });

    test('purchaseMembership aborts before verify if Razorpay checkout is cancelled', () async {
      final fakeGateway = _FakeRazorpayGateway()
        ..resultToReturn = const RazorpayPaymentResult(
          success: false,
          errorMessage: 'Payment cancelled by user.',
        );
      bool verifyCalled = false;

      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.membershipPurchaseCreate) {
          return _json({
            'statusCode': 200,
            'data': {
              'purchaseNo': 'MEM-2026-003',
              'razorpayOrderId': 'order_rzp_mem_3',
              'payableAmount': 199.0,
              'keyId': 'rzp_test_livekey',
            },
          });
        }
        if (options.path == ApiEndpoints.membershipPurchaseVerify) {
          verifyCalled = true;
        }
        return _json({'statusCode': 200});
      };

      final authRepo = HttpMembershipRepository(
        apiClient,
        razorpayGateway: fakeGateway,
      );
      await expectLater(
        () => authRepo.purchaseMembership(1),
        throwsA(isA<ValidationFailure>()),
      );
      expect(verifyCalled, isFalse);
    });

    test('getActiveMembershipTier resolves active purchase from /api/MembershipPurchase/my and handles chained dates', () async {
      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.myMembershipPurchases) {
          return _json({
            'statusCode': 200,
            'data': [
              {
                'purchaseNo': 'MEM-20261215-7E904B',
                'planName': 'Platinum',
                'durationInMonths': 1,
                'planPrice': 699.0,
                'gstAmount': 0.0,
                'securityAmount': 0.0,
                'totalAmount': 699.0,
                'startDate': '2027-03-15T23:08:42.61',
                'endDate': '2027-04-15T23:08:42.61',
                'paidDate': '2026-12-15T23:09:32.783',
                'taxInvoiceNo': 'TK/26-27/000011',
                'razorpayPaymentId': 'pay_UCPLipKm3ek84n',
              },
              {
                'purchaseNo': 'MEM-20261215-F5085E',
                'planName': 'Silver',
                'durationInMonths': 3,
                'planPrice': 199.0,
                'gstAmount': 0.0,
                'securityAmount': 200.0,
                'totalAmount': 399.0,
                'startDate': '2026-12-15T23:08:42.61',
                'endDate': '2027-03-15T23:08:42.61',
                'paidDate': '2026-12-15T23:08:42.613',
                'taxInvoiceNo': 'TK/26-27/000010',
                'razorpayPaymentId': 'pay_UCPKgDsXtZGXJk',
              },
            ],
          });
        }
        if (options.path == ApiEndpoints.membershipBenefits) {
          return _json({'statusCode': 200, 'data': []});
        }
        return _json({'currentTier': 'Free'});
      };

      final repo = HttpMembershipRepository(apiClient);
      expect(await repo.getActiveMembershipTier(), 'Silver');

      // Direct window check after Silver expires on 2027-03-15 -> switches to Platinum
      final parsed = MembershipPurchaseItemDto.listFromResponse([
        {
          'purchaseNo': 'MEM-20261215-7E904B',
          'planName': 'Platinum',
          'durationInMonths': 1,
          'totalAmount': 699.0,
          'startDate': '2027-03-15T23:08:42.61',
          'endDate': '2027-04-15T23:08:42.61',
          'paidDate': '2026-12-15T23:09:32.783',
          'taxInvoiceNo': 'TK/26-27/000011',
          'razorpayPaymentId': 'pay_UCPLipKm3ek84n',
        },
        {
          'purchaseNo': 'MEM-20261215-F5085E',
          'planName': 'Silver',
          'durationInMonths': 3,
          'totalAmount': 399.0,
          'startDate': '2026-12-15T23:08:42.61',
          'endDate': '2027-03-15T23:08:42.61',
          'paidDate': '2026-12-15T23:08:42.613',
          'taxInvoiceNo': 'TK/26-27/000010',
          'razorpayPaymentId': 'pay_UCPKgDsXtZGXJk',
        },
      ]);
      expect(
        MembershipPurchaseItemDto.resolveActivePlanName(
          parsed,
          now: DateTime.parse('2027-03-20T12:00:00'),
        ),
        'Platinum',
      );
    });
  });
}
