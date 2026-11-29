import '../../domain/models/auth_role.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/models/referral_check_result.dart';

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
  });

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    final dynamic nestedUser = json['user'];
    final Map<String, dynamic> src = nestedUser is Map<String, dynamic>
        ? {...nestedUser, ...json}
        : json;

    return AuthResponseDto(
      token: src['token']?.toString(),
      userId: (src['userId'] ?? src['id'])?.toString(),
      name: (src['name'] ?? src['fullName'])?.toString(),
      email: src['email']?.toString(),
      mobile:
          (src['mobile'] ?? src['phoneNumber'] ?? src['phone'])?.toString(),
      roleId: (src['roleId'] as num?)?.toInt(),
      roleName: (src['role'] ?? src['roleName'])?.toString(),
      profileImageUrl:
          (src['profileImage'] ?? src['profileImageUrl'])?.toString(),
      isEmailVerified:
          src['isEmailVerified'] == true || src['emailConfirmed'] == true,
      isPhoneVerified: src['isPhoneVerified'] == true ||
          src['phoneNumberConfirmed'] == true ||
          src['isMobileVerified'] == true ||
          src['mobileVerified'] == true ||
          src['isOtpVerified'] == true ||
          src['otpVerified'] == true,
      isKycVerified: _parseKycVerified(src),
      isKycRejected: _parseKycRejected(src),
    );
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
        (src['kycStatus'] ?? src['verificationStatus'])?.toString().trim().toLowerCase() ?? '';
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
    return AuthUser(
      id: (userId != null && userId!.isNotEmpty) ? userId! : fallbackId,
      name: (name != null && name!.isNotEmpty) ? name! : fallbackName,
      email: (email != null && email!.isNotEmpty) ? email! : fallbackEmail,
      phoneNumber:
          (mobile != null && mobile!.isNotEmpty) ? mobile! : fallbackPhone,
      token: token,
      roleId: roleId,
      roleName: roleName,
      profileImageUrl: profileImageUrl,
      isEmailVerified: isEmailVerified,
      isPhoneVerified: isPhoneVerified,
      isKycVerified: isKycVerified,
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

  const UpdateProfileRequestDto({
    required this.name,
    required this.mobile,
    required this.email,
    this.profileImage,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'mobile': mobile,
        'email': email,
        if (profileImage != null && profileImage!.isNotEmpty)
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
