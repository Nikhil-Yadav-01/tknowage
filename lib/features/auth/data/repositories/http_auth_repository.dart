import 'dart:convert';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/storage/auth_flow_stage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/utils/app_validators.dart';
import '../../domain/models/auth_role.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/referral_check_result.dart';
import '../../domain/models/signup_form_state.dart';
import '../../domain/models/verification_progress.dart';
import '../../domain/repositories/auth_repository.dart';
import '../dto/auth_dtos.dart';

/// Production HTTP implementation of [AuthRepository] connected live to
/// `https://api.tknowage.in`.
class HttpAuthRepository implements AuthRepository {
  final ApiClient _apiClient;

  const HttpAuthRepository(this._apiClient);

  @override
  Future<AuthUser> loginWithUsernameOrEmail({
    required String usernameOrEmail,
    required String password,
  }) async {
    final identifierError = AppValidators.emailOrMobile(usernameOrEmail);
    if (identifierError != null) {
      throw ValidationFailure.fields(
        identifierError,
        fieldErrors: {'emailormobile': identifierError},
      );
    }
    if (password.isEmpty) {
      throw const ValidationFailure.fields(
        'Please enter your password',
        fieldErrors: {'password': 'Please enter your password'},
      );
    }

    final normalizedIdentifier =
        AppValidators.normalizeEmailOrMobile(usernameOrEmail);
    final isPhoneLogin =
        AppValidators.indianMobile(normalizedIdentifier) == null;

    final request = UserLoginRequestDto(
      emailOrMobile: normalizedIdentifier,
      password: password,
    );

    final result = await _apiClient.post<AuthResponseDto>(
      endpoint: ApiEndpoints.login,
      data: request.toJson(),
      parser: (data) {
        if (data is! Map<String, dynamic>) {
          throw const FormatException(
            'Server did not return valid user authentication details.',
          );
        }
        return AuthResponseDto.fromJson(data);
      },
    );

    final dto = result.fold(
      onSuccess: (data) => data,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final token = dto.token?.trim() ?? '';
    if (token.isEmpty) {
      throw const ServerFailure(
        'Authentication response did not include an access token.',
      );
    }

    final jwtClaims = _decodeJwtUserClaims(token);
    var isKycRejected = dto.isKycRejected;
    var user = dto.toDomain(
      fallbackId: jwtClaims.userId ?? '',
      fallbackEmail: jwtClaims.email ?? (isPhoneLogin ? '' : normalizedIdentifier),
      fallbackPhone: isPhoneLogin ? normalizedIdentifier : '',
    );
    user = user.copyWith(
      roleName: user.roleName ?? jwtClaims.roleName,
      roleId: user.roleId ?? _fallbackRoleId(jwtClaims.roleName ?? ''),
    );

    // Best-effort profile enrichment using the fresh token so profile & KYC
    // status (`data.profile`, `data.kyc`) are hydrated immediately on login.
    try {
      final profileResult = await _apiClient.get<AuthResponseDto>(
        endpoint: ApiEndpoints.profile,
        headers: {'Authorization': 'Bearer $token'},
        parser: (data) {
          if (data is Map<String, dynamic>) {
            return AuthResponseDto.fromJson(data);
          }
          return const AuthResponseDto();
        },
      );
      if (profileResult.isSuccess && profileResult.dataOrNull != null) {
        final profileDto = profileResult.dataOrNull!;
        if (profileDto.isKycRejected) {
          isKycRejected = true;
        }
        final baseProgress = user.verificationProgress ?? const VerificationProgress();
        final mergedServerStatus =
            profileDto.serverKycStatus != ServerKycStatus.notSubmitted
                ? profileDto.serverKycStatus
                : baseProgress.serverKycStatus;
        final mergedPhoneVerified = profileDto.isPhoneVerified || user.isPhoneVerified;
        final mergedKycVerified =
            !isKycRejected && mergedServerStatus == ServerKycStatus.approved;
        final mergedRoleName = profileDto.roleName ?? user.roleName;

        user = user.copyWith(
          id: (profileDto.userId?.isNotEmpty ?? false)
              ? profileDto.userId
              : user.id,
          name: (profileDto.name?.isNotEmpty ?? false)
              ? profileDto.name
              : user.name,
          email: (profileDto.email?.isNotEmpty ?? false)
              ? profileDto.email
              : user.email,
          phoneNumber: (profileDto.mobile?.isNotEmpty ?? false)
              ? AppValidators.normalizeMobile10Digits(profileDto.mobile!)
              : user.phoneNumber,
          roleId: profileDto.roleId ??
              user.roleId ??
              _fallbackRoleId(mergedRoleName ?? ''),
          roleName: mergedRoleName,
          profileImageUrl: profileDto.profileImageUrl ?? user.profileImageUrl,
          isEmailVerified: profileDto.isEmailVerified || user.isEmailVerified,
          isPhoneVerified: mergedPhoneVerified,
          isKycVerified: mergedKycVerified,
          verificationProgress: VerificationProgress(
            isPhoneVerified: mergedPhoneVerified,
            isAadhaarCompleted:
                mergedServerStatus != ServerKycStatus.notSubmitted ||
                    baseProgress.isAadhaarCompleted,
            isPanCompleted:
                mergedServerStatus != ServerKycStatus.notSubmitted ||
                    baseProgress.isPanCompleted,
            isPanSkipped: baseProgress.isPanSkipped,
            isBankDetailsAdded: profileDto.hasBankDetails ??
                ((mergedServerStatus == ServerKycStatus.pending ||
                        mergedServerStatus == ServerKycStatus.approved)
                    ? true
                    : baseProgress.isBankDetailsAdded),
            isBankDetailsSkipped: baseProgress.isBankDetailsSkipped,
            serverKycStatus: mergedServerStatus,
            kycRemark: profileDto.kycRemark ?? baseProgress.kycRemark,
          ),
        );
      }
    } catch (_) {
      // Login succeeded; return primary authenticated user if profile lookup is partial.
    }

    if (isKycRejected) {
      await TokenStorage.instance.clearKycDraft();
      final rejectedProgress =
          (user.verificationProgress ?? const VerificationProgress()).copyWith(
        isPhoneVerified: true,
        isAadhaarCompleted: true,
        isBankDetailsAdded: false,
        serverKycStatus: ServerKycStatus.rejected,
      );
      return TokenStorage.instance.applyCachedVerification(
        user.copyWith(
          isPhoneVerified: true,
          isKycVerified: false,
          verificationProgress: rejectedProgress,
        ),
      );
    }

    return TokenStorage.instance.applyCachedVerification(user);
  }

  @override
  Future<AuthUser> registerUser({required SignupFormState data}) async {
    final missing = data.missingRegistrationFields;
    if (missing.isNotEmpty) {
      throw ValidationFailure(
        'Please complete missing details: ${missing.join(', ')}',
      );
    }

    final roleId = data.roleId ?? _fallbackRoleId(data.userType);
    if (roleId == null || roleId <= 0) {
      throw const ValidationFailure.fields(
        'Please select a valid user role',
        fieldErrors: {'roleid': 'Please select a valid user role'},
      );
    }

    final normalizedMobile = AppValidators.normalizeMobile10Digits(data.mobile);
    final request = UserRegisterRequestDto(
      name: data.fullName.trim(),
      mobile: normalizedMobile,
      email: data.email.trim(),
      password: data.password,
      roleId: roleId,
      address: data.address.trim().isNotEmpty ? data.address.trim() : null,
      city: data.city.trim(),
      state: data.stateName.trim(),
      pincode: data.pincode.trim(),
      latitude: data.latitude?.toString(),
      longitude: data.longitude?.toString(),
      gender: data.gender.trim().isNotEmpty ? data.gender.trim() : null,
      referralCode:
          data.referralCode.trim().isNotEmpty ? data.referralCode.trim() : null,
    );

    final registerResult = await _apiClient.post<AuthResponseDto?>(
      endpoint: ApiEndpoints.register,
      data: request.toJson(),
      parser: (payload) {
        if (payload is Map<String, dynamic> && payload.isNotEmpty) {
          return AuthResponseDto.fromJson(payload);
        }
        return null;
      },
    );

    final registeredDto = registerResult.fold(
      onSuccess: (dto) => dto,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final directToken = registeredDto?.token?.trim() ?? '';
    if (directToken.isNotEmpty) {
      final newUser = registeredDto!.toDomain(
        fallbackName: data.fullName.trim(),
        fallbackEmail: data.email.trim(),
        fallbackPhone: normalizedMobile,
      ).copyWith(
        roleId: roleId,
        roleName: data.userType,
        isPhoneVerified: false,
        isKycVerified: false,
      );
      await TokenStorage.instance.clearKycDraft();
      await TokenStorage.instance.setFlowStage(
        user: newUser,
        stage: AuthFlowStage.authenticatedPendingWelcome,
      );
      return newUser;
    }

    // Backend /register returned 200 without issuing a JWT directly;
    // authenticate immediately with the registered credentials so the user has an active session,
    // keeping OTP & KYC verification strictly pending for newly created accounts.
    final authenticatedUser = await loginWithUsernameOrEmail(
      usernameOrEmail: data.email.trim(),
      password: data.password,
    );

    final freshUser = authenticatedUser.copyWith(
      name: authenticatedUser.name.isNotEmpty
          ? authenticatedUser.name
          : data.fullName.trim(),
      phoneNumber: authenticatedUser.phoneNumber.isNotEmpty
          ? authenticatedUser.phoneNumber
          : normalizedMobile,
      roleId: authenticatedUser.roleId ?? roleId,
      roleName: authenticatedUser.roleName ?? data.userType,
      isPhoneVerified: false,
      isKycVerified: false,
      verificationProgress: const VerificationProgress(),
    );
    await TokenStorage.instance.clearKycDraft();
    await TokenStorage.instance.setFlowStage(
      user: freshUser,
      stage: AuthFlowStage.authenticatedPendingWelcome,
    );
    return freshUser;
  }

  @override
  Future<bool> sendOtp({required String phoneNumber}) async {
    final trimmed = phoneNumber.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure(
        'Mobile number or email is required to send verification code.',
      );
    }
    final cleanTarget = AppValidators.normalizeEmailOrMobile(trimmed);
    final validationError = AppValidators.emailOrMobile(cleanTarget);
    if (validationError != null) {
      throw ValidationFailure(validationError);
    }

    final result = await _apiClient.post<bool>(
      endpoint: ApiEndpoints.sendOtp,
      queryParameters: {'emailOrMobile': cleanTarget},
      unwrapData: false,
      parser: (_) => true,
    );

    return result.fold(
      onSuccess: (sent) => sent,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<AuthUser> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final cleanTarget = AppValidators.normalizeEmailOrMobile(phoneNumber);
    final targetError = AppValidators.emailOrMobile(cleanTarget);
    if (targetError != null) {
      throw ValidationFailure(targetError);
    }

    final cleanOtp = otp.replaceAll(RegExp(r'\D'), '');
    final otpError = AppValidators.otpCode(cleanOtp);
    if (otpError != null) {
      throw ValidationFailure(otpError);
    }

    final result = await _apiClient.post<AuthResponseDto>(
      endpoint: ApiEndpoints.verifyOtp,
      queryParameters: {
        'otp': cleanOtp,
        'emailOrMobile': cleanTarget,
      },
      unwrapData: false,
      parser: (raw) {
        if (raw is Map<String, dynamic>) {
          final dynamic data = raw['data'];
          if (data is Map<String, dynamic>) {
            return AuthResponseDto.fromJson(data);
          }
          return AuthResponseDto.fromJson(raw);
        }
        return const AuthResponseDto();
      },
    );

    final dto = result.fold(
      onSuccess: (data) => data,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final isPhone = AppValidators.indianMobile(cleanTarget) == null;
    return dto.toDomain(
      fallbackPhone: isPhone ? cleanTarget : '',
      fallbackEmail: isPhone ? '' : cleanTarget,
    ).copyWith(
      isPhoneVerified: isPhone ? true : dto.isPhoneVerified,
      isEmailVerified: !isPhone ? true : dto.isEmailVerified,
    );
  }

  @override
  Future<AuthUser> fetchProfile() async {
    final result = await _apiClient.get<AuthResponseDto>(
      endpoint: ApiEndpoints.profile,
      parser: (data) {
        if (data is! Map<String, dynamic>) {
          throw const FormatException(
            'User profile details were unavailable from server.',
          );
        }
        return AuthResponseDto.fromJson(data);
      },
    );

    final dto = result.fold(
      onSuccess: (d) => d,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    final jwtClaims = _decodeJwtUserClaims(_apiClient.authToken ?? '');
    var user = dto.toDomain(
      fallbackId: jwtClaims.userId ?? '',
      fallbackEmail: jwtClaims.email ?? '',
    );
    user = user.copyWith(
      token: _apiClient.authToken,
      roleName: user.roleName ?? jwtClaims.roleName,
      roleId: user.roleId ??
          _fallbackRoleId(user.roleName ?? jwtClaims.roleName ?? ''),
    );
    if (user.phoneNumber.isNotEmpty) {
      return user.copyWith(
        phoneNumber: AppValidators.normalizeMobile10Digits(user.phoneNumber),
      );
    }
    return user;
  }

  _JwtUserClaims _decodeJwtUserClaims(String token) {
    final parts = token.trim().split('.');
    if (parts.length < 2) return const _JwtUserClaims();
    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized)));
      if (decoded is! Map<String, dynamic>) return const _JwtUserClaims();
      final userId = (decoded['nameidentifier'] ??
              decoded['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier'] ??
              decoded['sub'] ??
              decoded['userId'])
          ?.toString()
          .trim();
      final email = (decoded['email'] ??
              decoded['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress'])
          ?.toString()
          .trim();
      final roleName = (decoded['role'] ??
              decoded['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'])
          ?.toString()
          .trim();
      return _JwtUserClaims(
        userId: (userId != null && userId.isNotEmpty) ? userId : null,
        email: (email != null && email.isNotEmpty) ? email : null,
        roleName: (roleName != null && roleName.isNotEmpty) ? roleName : null,
      );
    } catch (_) {
      return const _JwtUserClaims();
    }
  }

  @override
  Future<AuthUser> updateMobileNumber({
    required AuthUser currentUser,
    required String newMobile10Digits,
  }) async {
    final cleanMobile = AppValidators.normalizeMobile10Digits(newMobile10Digits);
    final mobileErr = AppValidators.indianMobile(cleanMobile);
    if (mobileErr != null) {
      throw ValidationFailure.fields(
        mobileErr,
        fieldErrors: {'mobile': mobileErr},
      );
    }
    if (currentUser.name.trim().isEmpty || currentUser.email.trim().isEmpty) {
      throw const ValidationFailure(
        'Cannot update mobile number because user name or email is missing.',
      );
    }

    final req = UpdateProfileRequestDto(
      name: currentUser.name.trim(),
      mobile: cleanMobile,
      email: currentUser.email.trim(),
      profileImage: currentUser.profileImageUrl,
    );

    final result = await _apiClient.put<bool>(
      endpoint: ApiEndpoints.profile,
      data: req.toJson(),
      unwrapData: false,
      parser: (_) => true,
    );

    result.fold(
      onSuccess: (ok) => ok,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    return currentUser.copyWith(
      phoneNumber: cleanMobile,
      isPhoneVerified: false,
    );
  }

  @override
  Future<List<AuthRole>> fetchRoles() async {
    final result = await _apiClient.get<List<AuthRole>>(
      endpoint: ApiEndpoints.roles,
      parser: (data) {
        if (data is! List) {
          throw const FormatException('Roles payload was not a list.');
        }
        return data
            .whereType<Map<String, dynamic>>()
            .map((item) => AuthRoleDto.fromJson(item).toDomain())
            .where((role) => role.id > 0 && role.name.isNotEmpty)
            .toList(growable: false);
      },
    );

    final roles = result.fold(
      onSuccess: (list) => list,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );

    if (roles.isEmpty) {
      throw const ServerFailure(
        'No registration roles are currently available from the server.',
      );
    }
    return roles;
  }

  @override
  Future<ReferralCheckResult> checkReferralCode(String referralCode) async {
    final trimmed = referralCode.trim();
    final err = AppValidators.referralCode(trimmed);
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Enter a referral code first');
    }
    if (err != null) {
      throw ValidationFailure(err);
    }

    final result = await _apiClient.get<ReferralCodeCheckDto>(
      endpoint: ApiEndpoints.checkReferralCode,
      queryParameters: {'referralCode': trimmed},
      unwrapData: false,
      parser: (raw) {
        if (raw is Map<String, dynamic>) {
          final data = raw['data'];
          if (data != null &&
              ((data is Map && data.isNotEmpty) ||
                  (data is List && data.isNotEmpty))) {
            final parsed = ReferralCodeCheckDto.fromJson(data);
            return ReferralCodeCheckDto(
              isValid: parsed.isValid,
              message: parsed.message ?? raw['message']?.toString(),
            );
          }
          return ReferralCodeCheckDto(
            isValid: raw['isValid'] == true || raw['isValid'] == 1,
            message: raw['message']?.toString(),
          );
        }
        return ReferralCodeCheckDto.fromJson(raw);
      },
    );

    return result.fold(
      onSuccess: (dto) => dto.toDomain(),
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<bool> resetPassword({
    required String emailOrMobile,
    required String newPassword,
  }) async {
    final idErr = AppValidators.emailOrMobile(emailOrMobile);
    if (idErr != null) {
      throw ValidationFailure.fields(idErr, fieldErrors: {'emailormobile': idErr});
    }
    final passErr = AppValidators.strongPassword(newPassword);
    if (passErr != null) {
      throw ValidationFailure.fields(passErr, fieldErrors: {'newpassword': passErr});
    }

    final req = ForgetPasswordRequestDto(
      emailOrMobile: AppValidators.normalizeEmailOrMobile(emailOrMobile),
      newPassword: newPassword,
    );

    final result = await _apiClient.post<bool>(
      endpoint: ApiEndpoints.forgetPassword,
      data: req.toJson(),
      unwrapData: false,
      parser: (_) => true,
    );

    return result.fold(
      onSuccess: (ok) => ok,
      onFailure: (message, ex) => throw AppFailure.fromResult(message, ex),
    );
  }

  @override
  Future<AuthUser> loginWithGoogle() async {
    throw const ServerFailure(
      'Google OAuth is not configured on the server yet.',
    );
  }

  @override
  Future<AuthUser> loginWithApple() async {
    throw const ServerFailure(
      'Apple Sign-In is not configured on the server yet.',
    );
  }

  @override
  Future<void> logout() async {
    // JWT is stateless on server; client clears TokenStorage & ApiClient token.
  }

  int? _fallbackRoleId(String roleName) {
    switch (roleName.trim().toLowerCase()) {
      case 'reader':
        return 1;
      case 'lister':
        return 2;
      case 'vendor':
        return 4;
      case 'cafes':
        return 5;
      default:
        return null;
    }
  }
}

class _JwtUserClaims {
  final String? userId;
  final String? email;
  final String? roleName;

  const _JwtUserClaims({
    this.userId,
    this.email,
    this.roleName,
  });
}
