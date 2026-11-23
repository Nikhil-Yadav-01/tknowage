// Authentication Request and Response DTOs
// Matches https://api.tknowage.in/api/Auth/* and /send/otp, /verify/otp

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
    if (address != null) 'address': address,
    if (city != null) 'city': city,
    if (state != null) 'state': state,
    if (pincode != null) 'pincode': pincode,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (gender != null) 'gender': gender,
    if (ageGroup != null) 'ageGroup': ageGroup,
    if (referralCode != null) 'referralCode': referralCode,
  };
}

class AuthResponseDto {
  final String? token;
  final String? userId;
  final String? name;
  final String? email;
  final String? mobile;
  final int? roleId;

  const AuthResponseDto({
    this.token,
    this.userId,
    this.name,
    this.email,
    this.mobile,
    this.roleId,
  });

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    return AuthResponseDto(
      token: json['token'] as String?,
      userId: json['userId'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      mobile: json['mobile'] as String?,
      roleId: json['roleId'] as int?,
    );
  }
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
    if (profileImage != null) 'profileImage': profileImage,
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
        message: map['message'] as String?,
      );
    } else if (raw is Map<String, dynamic>) {
      return ReferralCodeCheckDto(
        isValid: raw['isValid'] == 1 || raw['isValid'] == true,
        message: raw['message'] as String?,
      );
    }
    return const ReferralCodeCheckDto(isValid: false);
  }
}
