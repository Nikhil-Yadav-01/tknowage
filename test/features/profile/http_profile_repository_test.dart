import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/core/storage/local_storage.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';
import 'package:tknowage/features/profile/data/repositories/http_profile_repository.dart';
import 'package:tknowage/features/profile/domain/models/profile_image_upload.dart';

class _CapturedProfileRequest {
  final String method;
  final String path;
  final dynamic body;
  final Map<String, dynamic> queryParameters;

  const _CapturedProfileRequest({
    required this.method,
    required this.path,
    this.body,
    this.queryParameters = const {},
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
        final raw = utf8.decode(bytes, allowMalformed: true);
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
        queryParameters: options.queryParameters,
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
            return _json({'statusCode': 200, 'data': {'TotalRevenue': 1250.0}});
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

    test('updateProfile uploads image, persists PUT profile, and deletes old server avatar',
        () async {
      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.uploadImages) {
          return _json({
            'statusCode': 200,
            'message': 'Images uploaded successfully',
            'data': ['/images/books/new-avatar.png'],
          });
        }
        return _json({'statusCode': 200});
      };

      final repo = HttpProfileRepository(
        apiClient,
        currentUser: () => const AuthUser(
          id: '2022',
          name: 'Nikhil',
          email: 'nikhil@example.com',
          phoneNumber: '9455366424',
          profileImageUrl: 'https://api.tknowage.in/images/books/old-avatar.png',
        ),
      );

      final resultUrl = await repo.updateProfile(
        name: 'Nikhil Yadav',
        email: 'nikhil@example.com',
        imageUpload: ProfileImageUpload(
          bytes: Uint8List.fromList([137, 80, 78, 71]),
          fileName: 'avatar.png',
        ),
      );

      expect(resultUrl, 'https://api.tknowage.in/images/books/new-avatar.png');
      expect(adapter.requests.length, 3);
      expect(adapter.requests[0].method, 'POST');
      expect(adapter.requests[0].path, ApiEndpoints.uploadImages);
      expect(adapter.requests[1].method, 'PUT');
      expect(adapter.requests[1].body['profileImage'], '/images/books/new-avatar.png');
      expect(adapter.requests[2].method, 'DELETE');
      expect(adapter.requests[2].path, ApiEndpoints.deleteUploadedImage);
      expect(
        adapter.requests[2].queryParameters['imageUrl'],
        '/images/books/old-avatar.png',
      );
    });

    test('updateProfile with removeProfileImage sends explicit null profileImage',
        () async {
      adapter.onRequest = (options) async => _json({'statusCode': 200});

      final repo = HttpProfileRepository(
        apiClient,
        currentUser: () => const AuthUser(
          id: '2022',
          name: 'Nikhil',
          email: 'nikhil@example.com',
          phoneNumber: '9455366424',
          profileImageUrl: 'https://api.tknowage.in/images/books/old-avatar.png',
        ),
      );

      final resultUrl = await repo.updateProfile(
        name: 'Nikhil',
        email: 'nikhil@example.com',
        removeProfileImage: true,
      );

      expect(resultUrl, '');
      final putReq = adapter.requests.firstWhere((r) => r.method == 'PUT');
      expect((putReq.body as Map).containsKey('profileImage'), isTrue);
      expect(putReq.body['profileImage'], isNull);
    });

    test('updateProfile rejects oversized or unsupported image files cleanly', () async {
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
        () => repo.updateProfile(
          name: 'Nikhil',
          email: 'nikhil@example.com',
          imageUpload: ProfileImageUpload(
            bytes: Uint8List(5 * 1024 * 1024 + 1),
            fileName: 'huge.png',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
      await expectLater(
        () => repo.updateProfile(
          name: 'Nikhil',
          email: 'nikhil@example.com',
          imageUpload: ProfileImageUpload(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'doc.pdf',
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(adapter.requests, isEmpty);
    });

    test('changePassword validates and posts to /api/Auth/change-password', () async {
      adapter.onRequest = (options) async => _json({'statusCode': 200});

      final repo = HttpProfileRepository(apiClient);

      await expectLater(
        () => repo.changePassword(
          currentPassword: 'Old@123',
          newPassword: 'weak',
          confirmPassword: 'weak',
        ),
        throwsA(isA<ValidationFailure>()),
      );

      await repo.changePassword(
        currentPassword: 'Old@123',
        newPassword: 'NewStrong@123',
        confirmPassword: 'NewStrong@123',
      );

      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, ApiEndpoints.changePassword);
      expect(adapter.requests.single.body['currentPassword'], 'Old@123');
      expect(adapter.requests.single.body['newPassword'], 'NewStrong@123');
      expect(adapter.requests.single.body['confirmPassword'], 'NewStrong@123');
    });

    test('getMyReferrals and GST billing endpoints parse live schemas cleanly', () async {
      adapter.onRequest = (options) async {
        switch (options.path) {
          case ApiEndpoints.myReferrals:
            return _json({
              'status': 200,
              'data': {
                'referralCode': 'NIKE1E4399',
                'totalJoined': 1,
                'totalReward': 25.0,
                'rewardPerSignup': 25.0,
                'joined': [
                  {'name': 'Aman', 'joinedDate': '2026-12-10', 'rewardAmount': 25},
                ],
              },
            });
          case ApiEndpoints.gstBillingProfile:
            if (options.method == 'GET') {
              return _json({
                'businessName': 'T9A Books LLP',
                'gstin': '09ABCDE1234F1Z5',
                'stateCode': '09',
              });
            }
            return _json({'statusCode': 200});
          case ApiEndpoints.gstStates:
            return _json([
              {'stateCode': '09', 'stateName': 'Uttar Pradesh'},
            ]);
        }
        return _json({});
      };

      final repo = HttpProfileRepository(apiClient);
      final refSummary = await repo.getMyReferrals();
      expect(refSummary.referralCode, 'NIKE1E4399');
      expect(refSummary.totalJoined, 1);
      expect(refSummary.joined.single.name, 'Aman');

      final billing = await repo.getBillingProfile();
      expect(billing.businessName, 'T9A Books LLP');
      expect(billing.gstin, '09ABCDE1234F1Z5');

      final states = await repo.getGstStates();
      expect(states.single.code, '09');
      expect(states.single.name, 'Uttar Pradesh');

      await repo.updateBillingProfile(billing.copyWith(city: 'Agra'));
      final putBilling = adapter.requests.last;
      expect(putBilling.method, 'PUT');
      expect(putBilling.path, ApiEndpoints.gstBillingProfile);
      expect(putBilling.body['city'], 'Agra');
    });

    test('getBillingProfile returns empty BillingProfile on 404 and getGstStates degrades on non-401 error', () async {
      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.gstBillingProfile ||
            options.path == ApiEndpoints.gstStates) {
          return _json({'statusCode': 404, 'message': 'Not found'}, statusCode: 404);
        }
        return _json({});
      };

      final repo = HttpProfileRepository(apiClient);
      final billing = await repo.getBillingProfile();
      expect(billing.businessName, '');
      expect(billing.gstin, '');

      final states = await repo.getGstStates();
      expect(states, isEmpty);
    });

    test('getBillingProfile preserves real server 403 message and uses clear fallback when generic', () async {
      final repo = HttpProfileRepository(apiClient);

      adapter.onRequest = (options) async {
        return _json(
          {'statusCode': 403, 'message': 'GST billing requires Admin approval.'},
          statusCode: 403,
        );
      };
      await expectLater(
        repo.getBillingProfile(),
        throwsA(
          isA<ServerFailure>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having(
                (e) => e.message,
                'message',
                'GST billing requires Admin approval.',
              ),
        ),
      );

      adapter.onRequest = (options) async {
        return _json({'statusCode': 403, 'message': 'Forbidden'}, statusCode: 403);
      };
      await expectLater(
        repo.getBillingProfile(),
        throwsA(
          isA<ServerFailure>()
              .having((e) => e.statusCode, 'statusCode', 403)
              .having(
                (e) => e.message,
                'message',
                contains('Access denied by server (403)'),
              ),
        ),
      );
    });

    test('getUserProfile resolves paid tier from /api/MembershipPurchase/my when ReaderDashboard returns Free', () async {
      adapter.onRequest = (options) async {
        switch (options.path) {
          case ApiEndpoints.profile:
            return _json({
              'statusCode': 200,
              'data': {
                'profile': {
                  'Name': 'Nikhil',
                  'Email': 'nikhil@example.com',
                  'Mobile': '9917355708',
                },
                'kyc': {'Status': 1},
              },
            });
          case ApiEndpoints.readerDashboard:
            return _json({'currentTier': 'Free'});
          case ApiEndpoints.membershipBenefits:
            return _json({'statusCode': 200, 'data': []});
          case ApiEndpoints.myMembershipPurchases:
            return _json({
              'statusCode': 200,
              'data': [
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
        return _json({'statusCode': 200, 'data': []});
      };

      final repo = HttpProfileRepository(apiClient);
      final profile = await repo.getUserProfile();
      expect(profile.membershipStatus, 'Silver');
    });

    test(
      'counts only confirmed non-cancelled rental items for booksRented when readerDashboard returns 403',
      () async {
        const listerUser = AuthUser(
          id: '7',
          name: 'Lister User',
          email: 'lister@tknowage.in',
          phoneNumber: '9917355708',
          roleName: 'Lister',
          token: 'jwt_lister',
          roleId: 2,
        );

        adapter.onRequest = (options) async {
          if (options.path == ApiEndpoints.profile) {
            return _json({
              'statusCode': 200,
              'data': {'fullName': 'Lister User', 'mobileNo': '9917355708'},
            });
          }
          if (options.path == ApiEndpoints.readerDashboard) {
            return _json({'message': 'Forbidden'}, statusCode: 403);
          }
          if (options.path == ApiEndpoints.userListedBooks) {
            return _json({
              'statusCode': 200,
              'data': [
                {'listingId': 1},
                {'listingId': 2},
              ],
            });
          }
          if (options.path == ApiEndpoints.sellerRevenue) {
            return _json({
              'statusCode': 200,
              'data': {'TotalRevenue': 1200.0},
            });
          }
          if (options.path == ApiEndpoints.userOrders) {
            return _json({
              'statusCode': 200,
              'data': [
                {
                  'orderNo': 'ORD-CONFIRMED-RENT',
                  'orderStatus': 'Confirmed',
                  'paymentStatus': 'Pending',
                  'items': [
                    {'listingId': 101, 'transactionTypeId': 2},
                  ],
                },
                {
                  'orderNo': 'ORD-PENDING-RENT',
                  'orderStatus': 'Pending Payment',
                  'paymentStatus': 'Pending',
                  'items': [
                    {'listingId': 102, 'transactionTypeId': 2},
                  ],
                },
                {
                  'orderNo': 'ORD-BUY-ONLY',
                  'orderStatus': 'Confirmed',
                  'paymentStatus': 'Paid',
                  'items': [
                    {'listingId': 103, 'transactionTypeId': 1},
                  ],
                },
              ],
            });
          }
          return _json({'statusCode': 200, 'data': []});
        };

        final repo = HttpProfileRepository(
          apiClient,
          currentUser: () => listerUser,
          isGuestSession: () => false,
        );
        final profile = await repo.getUserProfile();
        expect(profile.booksRented, 1);
        expect(profile.booksListed, 2);
      },
    );
  });
}
