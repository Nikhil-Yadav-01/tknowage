import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/features/profile/data/repositories/http_membership_repository.dart';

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

    test('purchaseMembership rejects guests with 401 and throws honest 501 until backend subscribe endpoint exists', () async {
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

      final authRepo = HttpMembershipRepository(apiClient);
      await expectLater(
        () => authRepo.purchaseMembership(2),
        throwsA(
          isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 501),
        ),
      );
    });
  });
}
