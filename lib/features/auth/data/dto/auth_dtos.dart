import '../../../../core/network/api_endpoints.dart';
import '../../domain/models/auth_role.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/referral_check_result.dart';
import '../../domain/models/verification_progress.dart';

/// Authentication Request and Response DTOs
/// Matches https://api.tknowage.in/api/Auth/* and /send/otp, /verify/otp
class UserLoginRequestDto {
  final String emailOrMobile;
  final String password;

  const UserLoginRequestDto({
    required this.emailOrMobile,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'emailOrMobile': emailOrMobile,
        'password': password,
      };
}

class UserRegisterRequestDto {
  final String name;
  final String mobile;
  final String email;
  final String password;
  final int roleId; // 1 = Reader, 2 = Lister, 4 = Vendor, 5 = Cafes
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? latitude;
  final String? longitude;
  final String? gender;
  final String? ageGroup;
  final String? referralCode;

  const UserRegisterRequestDto({
    required this.name,
    required this.mobile,
    required this.email,
    required this.password,
    required this.roleId,
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.latitude,
    this.longitude,
    this.gender,
    this.ageGroup,
    this.referralCode,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'mobile': mobile,
        'email': email,
        'password': password,
        'roleId': roleId,
        if (address != null && address!.trim().isNotEmpty)
          'address': address!.trim(),
        if (city != null && city!.trim().isNotEmpty) 'city': city!.trim(),
        if (state != null && state!.trim().isNotEmpty) 'state': state!.trim(),
        if (pincode != null && pincode!.trim().isNotEmpty)
          'pincode': pincode!.trim(),
        if (latitude != null && latitude!.trim().isNotEmpty)
          'latitude': latitude!.trim(),
        if (longitude != null && longitude!.trim().isNotEmpty)
          'longitude': longitude!.trim(),
        if (gender != null && gender!.trim().isNotEmpty) 'gender': gender,
        if (ageGroup != null && ageGroup!.trim().isNotEmpty)
          'ageGroup': ageGroup,
        if (referralCode != null && referralCode!.trim().isNotEmpty)
          'referralCode': referralCode!.trim(),
      };
}

class AuthResponseDto {
  final String? token;
  final String? userId;
  final String? name;
  final String? email;
  final String? mobile;
  final int? roleId;
  final String? roleName;
  final String? profileImageUrl;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isKycVerified;
  final bool isKycRejected;
  final ServerKycStatus serverKycStatus;
  final String? kycRemark;
  final bool? hasBankDetails;
  final String? referralCode;

  const AuthResponseDto({
    this.token,
    this.userId,
    this.name,
    this.email,
    this.mobile,
    this.roleId,
    this.roleName,
    this.profileImageUrl,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isKycVerified = false,
    this.isKycRejected = false,
    this.serverKycStatus = ServerKycStatus.notSubmitted,
    this.kycRemark,
    this.hasBankDetails,
    this.referralCode,
  });

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    final dynamic nestedUser = json['user'];
    final dynamic nestedProfile = json['profile'];
    final Map<String, dynamic> src = {
      if (nestedUser is Map<String, dynamic>) ...nestedUser,
      if (nestedProfile is Map<String, dynamic>) ...nestedProfile,
      ...json,
    };

    final dynamic rawKyc = json['kyc'] ?? src['kyc'];
    int? statusInt;
    String? kycRemark;
    bool? bankUpdated;
    if (rawKyc is Map<String, dynamic>) {
      final rawCode = rawKyc['Status'] ?? rawKyc['status'];
      if (rawCode is num) {
        statusInt = rawCode.toInt();
      } else if (rawCode != null) {
        statusInt = int.tryParse(rawCode.toString().trim());
      }
      final rawRemark = rawKyc['Remark'] ?? rawKyc['remark'];
      if (rawRemark != null && rawRemark.toString().trim().isNotEmpty) {
        kycRemark = rawRemark.toString().trim();
      }
      if (rawKyc['hasBankDetails'] is bool) {
        bankUpdated = rawKyc['hasBankDetails'] as bool;
      }
    }

    if (src['hasBankDetails'] is bool) {
      bankUpdated = src['hasBankDetails'] as bool;
    } else if (src['isBankDetailsUpdated'] is bool) {
      bankUpdated = src['isBankDetailsUpdated'] as bool;
    }

    final ServerKycStatus kycStatus = _resolveServerKycStatus(
      src,
      statusInt: statusInt,
      kycMapPresent: rawKyc is Map<String, dynamic>,
    );

    final bool phoneVerifiedFlag = src['isPhoneVerified'] == true ||
        src['phoneNumberConfirmed'] == true ||
        src['isMobileVerified'] == true ||
        src['mobileVerified'] == true ||
        src['isOtpVerified'] == true ||
        src['otpVerified'] == true ||
        // Isolated temporary rule: any existing server KYC record (`Status` 0/1/2)
        // means initial mobile OTP step was already cleared on onboarding.
        kycStatus != ServerKycStatus.notSubmitted;

    final bool kycApproved = kycStatus == ServerKycStatus.approved;

    final String? roleNameRaw =
        (src['Role'] ?? src['role'] ?? src['roleName'])?.toString();
    final int? parsedRoleId =
        (src['roleId'] as num?)?.toInt() ?? _roleIdFromName(roleNameRaw);

    return AuthResponseDto(
      token: src['token']?.toString(),
      userId: (src['userId'] ?? src['id'])?.toString(),
      name: (src['Name'] ?? src['name'] ?? src['fullName'])?.toString(),
      email: (src['Email'] ?? src['email'])?.toString(),
      mobile: (src['Mobile'] ?? src['mobile'] ?? src['phoneNumber'] ?? src['phone'])
          ?.toString(),
      roleId: parsedRoleId,
      roleName: roleNameRaw,
      profileImageUrl:
          (src['profileimg'] ?? src['profileImage'] ?? src['profileImageUrl'])
              ?.toString(),
      isEmailVerified:
          src['isEmailVerified'] == true || src['emailConfirmed'] == true,
      isPhoneVerified: phoneVerifiedFlag,
      isKycVerified: kycApproved,
      isKycRejected: kycStatus == ServerKycStatus.rejected,
      serverKycStatus: kycStatus,
      kycRemark: kycRemark,
      hasBankDetails: bankUpdated,
      referralCode: (src['ReferralCode'] ?? src['referralCode'])?.toString(),
    );
  }

  static int? _roleIdFromName(String? roleName) {
    switch (roleName?.trim().toLowerCase()) {
      case 'reader':
        return 1;
      case 'lister':
        return 2;
      case 'vendor':
        return 4;
      case 'cafes':
      case 'cafe':
        return 5;
      default:
        return null;
    }
  }

  static ServerKycStatus _resolveServerKycStatus(
    Map<String, dynamic> src, {
    required int? statusInt,
    required bool kycMapPresent,
  }) {
    if (kycMapPresent) {
      if (statusInt == 1) return ServerKycStatus.approved;
      if (statusInt == 2) return ServerKycStatus.rejected;
      return ServerKycStatus.pending;
    }
    if (_parseKycRejected(src)) return ServerKycStatus.rejected;
    if (_parseKycVerified(src)) return ServerKycStatus.approved;
    return ServerKycStatus.notSubmitted;
  }

  static bool _parseKycRejected(Map<String, dynamic> src) {
    final statusRaw =
        (src['kycStatus'] ?? src['verificationStatus'])
                ?.toString()
                .trim()
                .toLowerCase() ??
            '';
    return statusRaw == 'rejected' ||
        statusRaw == 'declined' ||
        statusRaw == 'failed';
  }

  static bool _parseKycVerified(Map<String, dynamic> src) {
    if (src['isKycVerified'] == true ||
        src['kycVerified'] == true ||
        src['isKycCompleted'] == true ||
        src['kycCompleted'] == true ||
        src['isKycSubmitted'] == true ||
        src['kycSubmitted'] == true ||
        src['isAadhaarVerified'] == true ||
        src['aadhaarVerified'] == true) {
      return true;
    }
    final statusRaw =
        (src['kycStatus'] ?? src['verificationStatus'])
                ?.toString()
                .trim()
                .toLowerCase() ??
            '';
    if (statusRaw == 'verified' ||
        statusRaw == 'approved' ||
        statusRaw == 'submitted' ||
        statusRaw == 'underreview' ||
        statusRaw == 'under_review' ||
        statusRaw == 'under review' ||
        statusRaw == 'completed') {
      return true;
    }
    final aadhaar = (src['aadhaarNumber'] ?? src['aadhaarNo'] ?? src['aadharNumber'])
            ?.toString()
            .trim() ??
        '';
    return aadhaar.isNotEmpty;
  }

  AuthUser toDomain({
    String fallbackId = '',
    String fallbackName = '',
    String fallbackEmail = '',
    String fallbackPhone = '',
  }) {
    final progress = VerificationProgress(
      isPhoneVerified: isPhoneVerified,
      isAadhaarCompleted: serverKycStatus != ServerKycStatus.notSubmitted,
      isPanCompleted: serverKycStatus != ServerKycStatus.notSubmitted,
      isBankDetailsAdded:
          hasBankDetails ?? (serverKycStatus != ServerKycStatus.notSubmitted),
      serverKycStatus: serverKycStatus,
      kycRemark: kycRemark,
    );

    final cleanProfileImg = profileImageUrl?.trim() ?? '';
    final resolvedProfileImage = cleanProfileImg.isNotEmpty
        ? ApiEndpoints.resolveMediaUrl(cleanProfileImg)
        : null;

    return AuthUser(
      id: (userId != null && userId!.isNotEmpty) ? userId! : fallbackId,
      name: (name != null && name!.isNotEmpty) ? name! : fallbackName,
      email: (email != null && email!.isNotEmpty) ? email! : fallbackEmail,
      phoneNumber:
          (mobile != null && mobile!.isNotEmpty) ? mobile! : fallbackPhone,
      token: token,
      roleId: roleId,
      roleName: roleName,
      profileImageUrl: resolvedProfileImage,
      isEmailVerified: isEmailVerified,
      isPhoneVerified: isPhoneVerified,
      isKycVerified: isKycVerified,
      verificationProgress: progress,
    );
  }
}

class AuthRoleDto {
  final int id;
  final String name;

  const AuthRoleDto({required this.id, required this.name});

  factory AuthRoleDto.fromJson(Map<String, dynamic> json) {
    return AuthRoleDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
    );
  }

  AuthRole toDomain() => AuthRole(
        id: id,
        name: name,
        description: AuthRole.defaultDescriptionFor(name),
      );
}

class ForgetPasswordRequestDto {
  final String emailOrMobile;
  final String newPassword;

  const ForgetPasswordRequestDto({
    required this.emailOrMobile,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() => {
        'emailOrMobile': emailOrMobile,
        'newPassword': newPassword,
      };
}

class ChangePasswordRequestDto {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  const ChangePasswordRequestDto({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      };
}

class UpdateProfileRequestDto {
  final String name;
  final String mobile;
  final String email;
  final String? profileImage;
  final bool clearProfileImage;

  const UpdateProfileRequestDto({
    required this.name,
    required this.mobile,
    required this.email,
    this.profileImage,
    this.clearProfileImage = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'mobile': mobile,
        'email': email,
        if (clearProfileImage)
          'profileImage': null
        else if (profileImage != null && profileImage!.isNotEmpty)
          'profileImage': profileImage,
      };
}

class ReferralCodeCheckDto {
  final bool isValid;
  final String? message;

  const ReferralCodeCheckDto({
    required this.isValid,
    this.message,
  });

  factory ReferralCodeCheckDto.fromJson(dynamic raw) {
    if (raw is List && raw.isNotEmpty && raw.first is Map) {
      final map = raw.first as Map<String, dynamic>;
      return ReferralCodeCheckDto(
        isValid: map['isValid'] == 1 || map['isValid'] == true,
        message: map['message']?.toString(),
      );
    } else if (raw is Map<String, dynamic>) {
      final bool validFlag = raw.containsKey('isValid')
          ? (raw['isValid'] == 1 || raw['isValid'] == true)
          : (raw['valid'] == true);
      return ReferralCodeCheckDto(
        isValid: validFlag,
        message: raw['message']?.toString(),
      );
    }
    return const ReferralCodeCheckDto(isValid: false);
  }

  ReferralCheckResult toDomain() => ReferralCheckResult(
        isValid: isValid,
        message: message ?? (isValid ? 'Referral code applied' : 'Invalid referral code'),
      );
}
