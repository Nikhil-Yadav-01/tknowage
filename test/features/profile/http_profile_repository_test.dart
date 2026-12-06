import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/profile/data/repositories/http_profile_repository.dart';

class _CapturedProfileRequest {
  final String method;
  final String path;
  final dynamic body;

  const _CapturedProfileRequest({
    required this.method,
    required this.path,
    this.body,
  });
}

class _MockProfileAdapter implements HttpClientAdapter {
  final List<_CapturedProfileRequest> requests = [];
  late Future<ResponseBody> Function(RequestOptions options) onRequest;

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
        final raw = utf8.decode(bytes);
        try {
          decodedBody = jsonDecode(raw);
        } catch (_) {
          decodedBody = raw;
        }
      }
    }
    requests.add(
      _CapturedProfileRequest(
        method: options.method,
        path: options.path,
        body: decodedBody,
      ),
    );
    return onRequest(options);
  }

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
  late _MockProfileAdapter adapter;
  late ApiClient apiClient;

  setUp(() {
    LocalStorage.reset();
    adapter = _MockProfileAdapter();
    dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio)..setAuthToken('jwt_live_token');
  });

  group('HttpProfileRepository Tests', () {
    test('getUserProfile parses live Profile, ReaderDashboard, and Free fallback when unsubscribed', () async {
      adapter.onRequest = (options) async {
        switch (options.path) {
          case ApiEndpoints.profile:
            return _json({
              'statusCode': 200,
              'message': 'User fetched successfully.',
              'data': {
                'profile': {
                  'Name': 'Nikhil',
                  'Email': 'nikhildevr.01@gmail.com',
                  'Role': 'Reader',
                  'Mobile': '9455366424',
                  'profileimg': null,
                  'ReferralCode': 'NIKE1E4399',
                },
                'kyc': {'Status': 0, 'Remark': 'Un-Approved'},
                'addresses': [],
                'walletBalance': 150.00,
              },
            });
          case ApiEndpoints.readerDashboard:
            return _json({
              'summary': {
                'purchasedBooks': 0,
                'rentedBooks': 0,
                'exchangedBooks': 0,
                'donatedBooks': 0,
                'returnedBooks': 0,
                'totalOrders': 0,
                'totalRentalAmount': 0.0,
                'totalPurchaseAmount': 0.0,
              },
              'previousOrders': [],
              'rentalHistory': [],
            });
          case ApiEndpoints.membershipBenefits:
            return _json({
              'statusCode': 200,
              'success': true,
              'message': 'No active membership found.',
              'data': [],
            });
          case ApiEndpoints.userListedBooks:
            return _json({'statusCode': 200, 'data': []});
          case ApiEndpoints.userOrders:
            return _json({'statusCode': 200, 'data': []});
          case ApiEndpoints.sellerRevenue:
            return _json({'statusCode': 403, 'message': 'Forbidden'}, statusCode: 403);
        }
        return _json({});
      };

      const sessionUser = AuthUser(
        id: '2022',
        name: 'Nikhil',
        email: 'nikhildevr.01@gmail.com',
        phoneNumber: '9455366424',
        isPhoneVerified: true,
        verificationProgress: VerificationProgress(
          isPhoneVerified: true,
          isAadhaarCompleted: true,
          isBankDetailsAdded: true,
          serverKycStatus: ServerKycStatus.pending,
          kycRemark: 'Un-Approved',
        ),
      );

      final repo = HttpProfileRepository(
        apiClient,
        currentUser: () => sessionUser,
        isGuestSession: () => false,
      );

      final profile = await repo.getUserProfile();
      expect(profile.name, 'Nikhil');
      expect(profile.email, 'nikhildevr.01@gmail.com');
      expect(profile.membershipStatus, 'Free');
      expect(profile.kycStatus, 'Pending Admin Approval');
      expect(profile.booksRented, 0);
      expect(profile.booksListed, 0);
      expect(profile.totalSaved, 150.0);
    });

    test('getUserProfile throws ServerFailure 401 when guest or unauthenticated', () async {
      final guestRepo = HttpProfileRepository(
        apiClient,
        isGuestSession: () => true,
      );

      await expectLater(
        guestRepo.getUserProfile,
        throwsA(
          isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('getUserProfile resolves active tier, seller revenue, and listed/rented counts', () async {
      adapter.onRequest = (options) async {
        switch (options.path) {
          case ApiEndpoints.profile:
            return _json({
              'statusCode': 200,
              'data': {
                'profile': {
                  'Name': 'Priya',
                  'Email': 'priya@example.com',
                  'Role': 'Lister',
                  'Mobile': '9876543210',
                  'profileimg': '/images/u/priya.jpg',
                },
                'kyc': {'Status': 1, 'Remark': 'Approved'},
                'walletBalance': 0.0,
              },
            });
          case ApiEndpoints.readerDashboard:
            return _json({
              'summary': {'totalBooksRead': 4},
              'currentTier': 'Gold',
            });
          case ApiEndpoints.membershipBenefits:
            return _json({'statusCode': 200, 'data': []});
          case ApiEndpoints.userListedBooks:
            return _json({
              'statusCode': 200,
              'data': [
                {'id': 1},
                {'id': 2},
                {'id': 3},
              ],
            });
          case ApiEndpoints.userOrders:
            return _json({
              'statusCode': 200,
              'data': [
                {'orderNo': 'O1'},
              ],
            });
          case ApiEndpoints.sellerRevenue:
            return _json({'statusCode': 200, 'data': {'totalAmount': 1250.0}});
        }
        return _json({});
      };

      final repo = HttpProfileRepository(
        apiClient,
        currentUser: () => const AuthUser(
          id: 'u_99',
          name: 'Priya',
          email: 'priya@example.com',
          phoneNumber: '9876543210',
          isPhoneVerified: true,
          isKycVerified: true,
        ),
      );

      final profile = await repo.getUserProfile();
      expect(profile.membershipStatus, 'Gold');
      expect(profile.profileImageUrl, 'https://api.tknowage.in/images/u/priya.jpg');
      expect(profile.booksListed, 3);
      expect(profile.booksRented, 4);
      expect(profile.totalSaved, 1250.0);
      expect(profile.kycStatus, 'Verified & Approved');
    });

    test('updateProfile sends PUT /api/Auth/Profile with required mobile and email', () async {
      adapter.onRequest = (options) async => _json({'statusCode': 200});

      final repo = HttpProfileRepository(
        apiClient,
        currentUser: () => const AuthUser(
          id: '2022',
          name: 'Nikhil',
          email: 'nikhil@example.com',
          phoneNumber: '9455366424',
          profileImageUrl: 'https://cdn.example.com/a.jpg',
        ),
      );

      await repo.updateProfile(
        name: 'Nikhil Yadav',
        email: 'nikhil.new@example.com',
      );

      final putReq = adapter.requests.single;
      expect(putReq.method, 'PUT');
      expect(putReq.path, ApiEndpoints.profile);
      expect(putReq.body['name'], 'Nikhil Yadav');
      expect(putReq.body['email'], 'nikhil.new@example.com');
      expect(putReq.body['mobile'], '9455366424');
      expect(putReq.body['profileImage'], 'https://cdn.example.com/a.jpg');
    });

    test('updateProfile throws ValidationFailure on empty name or invalid email', () async {
      final repo = HttpProfileRepository(
        apiClient,
        currentUser: () => const AuthUser(
          id: '2022',
          name: 'Nikhil',
          email: 'nikhil@example.com',
          phoneNumber: '9455366424',
        ),
      );

      await expectLater(
        () => repo.updateProfile(name: '   ', email: 'nikhil@example.com'),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        () => repo.updateProfile(name: 'Nikhil', email: 'invalid-email'),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
