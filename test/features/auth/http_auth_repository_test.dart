import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/errors/app_failure.dart';
import 'package:tknowage/core/network/api_client.dart';
import 'package:tknowage/core/network/api_endpoints.dart';
import 'package:tknowage/core/storage/auth_flow_stage.dart';
import 'package:tknowage/core/storage/token_storage.dart';
import 'package:tknowage/features/auth/data/repositories/http_auth_repository.dart';
import 'package:tknowage/features/auth/domain/models/auth_user.dart';
import 'package:tknowage/features/auth/domain/models/signup_form_state.dart';
import 'package:tknowage/features/auth/domain/models/verification_progress.dart';

class CapturedRequest {
  final String method;
  final String path;
  final Map<String, dynamic> queryParameters;
  final Map<String, dynamic> headers;
  final dynamic body;

  const CapturedRequest({
    required this.method,
    required this.path,
    required this.queryParameters,
    required this.headers,
    this.body,
  });
}

class RecordingDioAdapter implements HttpClientAdapter {
  final List<CapturedRequest> requests = [];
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
        final rawText = utf8.decode(bytes);
        try {
          decodedBody = jsonDecode(rawText);
        } catch (_) {
          decodedBody = rawText;
        }
      }
    }

    requests.add(
      CapturedRequest(
        method: options.method,
        path: options.path,
        queryParameters: Map<String, dynamic>.from(options.queryParameters),
        headers: Map<String, dynamic>.from(options.headers),
        body: decodedBody,
      ),
    );

    return onRequest(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(dynamic body, {int statusCode = 200}) {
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
  late RecordingDioAdapter adapter;
  late ApiClient apiClient;
  late HttpAuthRepository repository;

  setUp(() {
    adapter = RecordingDioAdapter();
    dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
      ..httpClientAdapter = adapter;
    apiClient = ApiClient(dio);
    repository = HttpAuthRepository(apiClient);
  });

  group('HttpAuthRepository Tests', () {
    test('login normalizes phone to 10 digits, saves token, and hydrates profile', () async {
      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.login) {
          return jsonResponse({
            'statusCode': 200,
            'message': 'Login successful.',
            'data': {
              'token': 'jwt_live_token_abc',
              'userId': 'u-uuid-01',
              'name': 'Rohan Verma',
              'email': 'rohan@example.com',
              'role': 'Reader',
              'roleId': 1,
            },
          });
        }
        if (options.path == ApiEndpoints.profile) {
          return jsonResponse({
            'statusCode': 200,
            'data': {
              'userId': 'u-uuid-01',
              'name': 'Rohan Verma',
              'email': 'rohan@example.com',
              'mobile': '9876543210',
              'roleId': 1,
              'phoneNumberConfirmed': true,
            },
          });
        }
        throw StateError('Unexpected path ${options.path}');
      };

      final user = await repository.loginWithUsernameOrEmail(
        usernameOrEmail: '+91 9876543210',
        password: 'SecurePassword@123',
      );

      expect(user.id, 'u-uuid-01');
      expect(user.token, 'jwt_live_token_abc');
      expect(user.phoneNumber, '9876543210');
      expect(user.isPhoneVerified, true);

      expect(adapter.requests.first.path, ApiEndpoints.login);
      expect(adapter.requests.first.body['emailOrMobile'], '9876543210');
      expect(
        adapter.requests.last.headers['Authorization'],
        'Bearer jwt_live_token_abc',
      );
    });

    test('login maps ASP.NET ProblemDetails validation errors to ValidationFailure', () async {
      adapter.onRequest = (options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 400,
            data: {
              'title': 'One or more validation errors occurred.',
              'status': 400,
              'errors': {
                'emailOrMobile': ['Account is not registered'],
                'password': ['Incorrect password'],
              },
            },
          ),
        );
      };

      await expectLater(
        () => repository.loginWithUsernameOrEmail(
          usernameOrEmail: 'user@example.com',
          password: 'WrongPassword@1',
        ),
        throwsA(
          isA<ValidationFailure>()
              .having((f) => f.fieldErrors['emailormobile'], 'email error',
                  'Account is not registered')
              .having((f) => f.fieldErrors['password'], 'password error',
                  'Incorrect password'),
        ),
      );
    });

    test('registerUser sends 10-digit mobile, string lat/long, and auto-logs in', () async {
      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.register) {
          return jsonResponse({
            'statusCode': 200,
            'message': 'User registered successfully',
            'data': {},
          });
        }
        if (options.path == ApiEndpoints.login) {
          return jsonResponse({
            'statusCode': 200,
            'data': {
              'token': 'jwt_after_register',
              'userId': 'u-999',
              'name': 'Priya Sharma',
              'email': 'priya@example.com',
              'roleId': 2,
            },
          });
        }
        return jsonResponse({'statusCode': 200, 'data': {}});
      };

      final signupData = SignupFormState(
        fullName: 'Priya Sharma',
        mobile: '+91 9876543210',
        email: 'priya@example.com',
        dob: DateTime(1998, 5, 10),
        gender: 'Female',
        password: 'StrongPassword@1',
        confirmPassword: 'StrongPassword@1',
        roleId: 2,
        userType: 'Lister',
        address: '12 MG Road',
        city: 'Pune',
        stateName: 'Maharashtra',
        pincode: '411001',
        latitude: 18.5204,
        longitude: 73.8567,
        referralCode: 'SAVE20',
      );

      final user = await repository.registerUser(data: signupData);

      expect(user.token, 'jwt_after_register');
      expect(user.phoneNumber, '9876543210');
      expect(user.roleId, 2);

      final regReq = adapter.requests.firstWhere(
        (r) => r.path == ApiEndpoints.register,
      );
      expect(regReq.body['mobile'], '9876543210');
      expect(regReq.body['roleId'], 2);
      expect(regReq.body['latitude'], '18.5204');
      expect(regReq.body['longitude'], '73.8567');
      expect(regReq.body['gender'], 'Female');
      expect(regReq.body['referralCode'], 'SAVE20');
    });

    test('sendOtp and verifyOtp send normalized 10 digits as query parameters', () async {
      adapter.onRequest = (options) async {
        return jsonResponse({
          'statusCode': 200,
          'message': 'OTP Sent Successfully',
        });
      };

      final sent = await repository.sendOtp(phoneNumber: '+91 98765 43210');
      expect(sent, true);
      expect(adapter.requests.last.path, ApiEndpoints.sendOtp);
      expect(
        adapter.requests.last.queryParameters['emailOrMobile'],
        '9876543210',
      );

      final verified = await repository.verifyOtp(
        phoneNumber: '9876543210',
        otp: '654321',
      );
      expect(verified.phoneNumber, '9876543210');
      expect(verified.isPhoneVerified, true);
      expect(adapter.requests.last.path, ApiEndpoints.verifyOtp);
      expect(adapter.requests.last.queryParameters['otp'], '654321');
      expect(
        adapter.requests.last.queryParameters['emailOrMobile'],
        '9876543210',
      );
    });

    test('fetchRoles & checkReferralCode & updateMobileNumber work end-to-end', () async {
      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.roles) {
          return jsonResponse({
            'statusCode': 200,
            'data': [
              {'id': 1, 'name': 'Reader'},
              {'id': 2, 'name': 'Lister'},
              {'id': 4, 'name': 'Vendor'},
            ],
          });
        }
        if (options.path == ApiEndpoints.checkReferralCode) {
          return jsonResponse({
            'status': 200,
            'message': 'Valid referral code',
            'data': {'isValid': true, 'message': '20% discount eligible'},
          });
        }
        if (options.path == ApiEndpoints.profile) {
          return jsonResponse({'statusCode': 200, 'data': {}});
        }
        return jsonResponse({'statusCode': 200});
      };

      final roles = await repository.fetchRoles();
      expect(roles.length, 3);
      expect(roles[2].id, 4);

      final referral = await repository.checkReferralCode('SAVE20');
      expect(referral.isValid, true);
      expect(referral.message, '20% discount eligible');

      final updated = await repository.updateMobileNumber(
        currentUser: const AuthUser(
          id: 'u1',
          name: 'Aman',
          email: 'aman@example.com',
          phoneNumber: '9876543210',
        ),
        newMobile10Digits: '+91 91234 56789',
      );
      expect(updated.phoneNumber, '9123456789');
      expect(updated.isPhoneVerified, false);
    });

    test('login with rejected KYC status clears cached KYC and returns isKycVerified false', () async {
      TokenStorage.reset();
      addTearDown(TokenStorage.reset);

      await TokenStorage.instance.setFlowStage(
        user: const AuthUser(
          id: 'u-rej-1',
          name: 'Test User',
          email: 'rej@example.com',
          phoneNumber: '9876543210',
        ),
        stage: AuthFlowStage.fullyAuthorized,
      );

      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.login) {
          return jsonResponse({
            'statusCode': 200,
            'data': {
              'token': 'jwt_rej',
              'userId': 'u-rej-1',
              'name': 'Test User',
              'email': 'rej@example.com',
              'kycStatus': 'rejected',
            },
          });
        }
        return jsonResponse({'statusCode': 200, 'data': {}});
      };

      final user = await repository.loginWithUsernameOrEmail(
        usernameOrEmail: 'rej@example.com',
        password: 'StrongPassword@1',
      );

      expect(user.isPhoneVerified, true);
      expect(user.isKycVerified, false);
    });

    test('login parses JWT userId claim and live Profile nested profile & kyc.Status 0/1/2/null', () async {
      String makeFakeJwt(Map<String, dynamic> claims) {
        final header = base64Url.encode(utf8.encode(jsonEncode({'alg': 'HS256'})));
        final payload = base64Url.encode(utf8.encode(jsonEncode(claims)));
        return '$header.$payload.sig';
      }

      final jwt = makeFakeJwt({
        'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier':
            '2022',
        'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress':
            'live@example.com',
        'http://schemas.microsoft.com/ws/2008/06/identity/claims/role': 'Reader',
      });

      dynamic kycPayload = {'Status': 0, 'Remark': 'Un-Approved'};

      adapter.onRequest = (options) async {
        if (options.path == ApiEndpoints.login) {
          return jsonResponse({
            'status': 200,
            'data': {'token': jwt},
          });
        }
        if (options.path == ApiEndpoints.profile) {
          return jsonResponse({
            'status': 200,
            'data': {
              'profile': {
                'Name': 'Live Tester',
                'Email': 'live@example.com',
                'Role': 'Reader',
                'Mobile': '9455366424',
                'profileimg': 'https://cdn.example.com/a.jpg',
                'ReferralCode': 'REF2022',
              },
              'kyc': kycPayload,
              'walletBalance': 0,
            },
          });
        }
        throw StateError('Unexpected path ${options.path}');
      };

      // 1. Pending (Status: 0)
      final pendingUser = await repository.loginWithUsernameOrEmail(
        usernameOrEmail: '9455366424',
        password: 'Test@123',
      );
      expect(pendingUser.id, '2022');
      expect(pendingUser.name, 'Live Tester');
      expect(pendingUser.phoneNumber, '9455366424');
      expect(pendingUser.profileImageUrl, 'https://cdn.example.com/a.jpg');
      expect(pendingUser.isPhoneVerified, isTrue);
      expect(pendingUser.isKycVerified, isFalse);
      expect(
        pendingUser.verificationProgress?.serverKycStatus,
        ServerKycStatus.pending,
      );
      expect(pendingUser.verificationProgress?.kycRemark, 'Un-Approved');

      // 2. Fresh user (kyc: null)
      kycPayload = null;
      final freshProfile = await repository.fetchProfile();
      expect(
        freshProfile.verificationProgress?.serverKycStatus,
        ServerKycStatus.notSubmitted,
      );
      expect(freshProfile.isKycVerified, isFalse);

      // 3. Approved (Status: 1)
      kycPayload = {'Status': 1, 'Remark': 'Approved'};
      final approvedProfile = await repository.fetchProfile();
      expect(
        approvedProfile.verificationProgress?.serverKycStatus,
        ServerKycStatus.approved,
      );
      expect(approvedProfile.isKycVerified, isTrue);

      // 4. Rejected (Status: 2)
      kycPayload = {'Status': 2, 'Remark': 'Blurry Aadhaar'};
      final rejectedProfile = await repository.fetchProfile();
      expect(
        rejectedProfile.verificationProgress?.serverKycStatus,
        ServerKycStatus.rejected,
      );
      expect(rejectedProfile.verificationProgress?.kycRemark, 'Blurry Aadhaar');
      expect(rejectedProfile.isKycVerified, isFalse);
    });
  });
}
